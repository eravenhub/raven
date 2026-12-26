import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:klaws/model/watch/watch.dart';

import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/features/watch/repository/watch_interactions.dart';
import 'package:raven/features/watch/repository/watch_provider.dart';
import 'package:raven/routing/routes.dart';

import 'package:raven/hive/boxes.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/features/watch/ui/watch_result_tile.dart';

class WatchPage extends ConsumerStatefulWidget {
  final Watch watch;
  final String watchKey;

  const WatchPage({required this.watch, required this.watchKey, super.key});

  @override
  ConsumerState<WatchPage> createState() => _WatchPageState();
}

class _WatchPageState extends ConsumerState<WatchPage> {
  Future<void> _refreshWatches() async {
    final userWatches = _userWatchesForCurrentWatch();
    if (userWatches.isEmpty) return;

    final errors = <Object>[];
    final userWatchBox = Hive.box<UserWatch>(MyBox.userWatches);
    try {
      await Future.wait(
        userWatches.map((userWatch) async {
          try {
            final provider = userWatchProvider(userWatch);
            ref.invalidate(provider);
            await ref.read(provider.future);
            await userWatchBox.put(
              userWatch.storageKey,
              UserWatch(
                watch: userWatch.watch,
                url: userWatch.url,
                lastChecked: DateTime.now(),
                sourceWatchKey: userWatch.sourceWatchKey,
              ),
            );
          } catch (error) {
            errors.add(error);
          }
        }),
      );
    } finally {
      if (mounted) setState(() {});
    }

    if (errors.isNotEmpty && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${errors.length} watch${errors.length == 1 ? '' : 'es'} could not be refreshed: ${errors.first}",
          ),
        ),
      );
    }
  }

  Future<void> _deleteWatch(UserWatch userWatch) async {
    try {
      await deleteBuiltWatch(userWatch);
      ref.read(groupsNotifierProvider.notifier).refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not delete watch: $error")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _manageGroups(UserWatch userWatch) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Consumer(
          builder: (context, sheetRef, child) {
            final groups = sheetRef.watch(groupsNotifierProvider);
            if (groups.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.xxLarge),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Create a group to organize this watch.'),
                    const SizedBox(height: AppSpacing.medium),
                    FilledButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        this.context.push(Routes.groups);
                      },
                      child: const Text('Create a group'),
                    ),
                  ],
                ),
              );
            }

            return ListView(
              shrinkWrap: true,
              children: [
                const Padding(
                  padding: AppInsets.modalHeader,
                  child: Text('Add watch to groups'),
                ),
                for (final group in groups)
                  CheckboxListTile(
                    title: Text(group.name),
                    value: group.watches.any(
                      (watch) => _sameWatch(watch, userWatch),
                    ),
                    onChanged: (selected) async {
                      if (selected == null) return;
                      try {
                        final notifier = sheetRef.read(
                          groupsNotifierProvider.notifier,
                        );
                        if (selected) {
                          await notifier.addWatch(group.name, userWatch);
                        } else {
                          await notifier.removeWatch(group.name, userWatch);
                        }
                      } catch (error) {
                        if (sheetContext.mounted) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            SnackBar(
                              content: Text('Could not update group: $error'),
                            ),
                          );
                        }
                      }
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userWatches = _userWatchesForCurrentWatch();
    final groups = ref.watch(groupsNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: Text(widget.watch.name)),
      body: userWatches.isEmpty
          ? const SizedBox.shrink()
          : RefreshIndicator.adaptive(
              onRefresh: _refreshWatches,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: userWatches.map((userWatch) {
                  return ref
                      .watch(userWatchProvider(userWatch))
                      .when(
                        data: (data) {
                          return data != null
                              ? _dismissibleWatch(
                                  userWatch,
                                  _watchActions(
                                    userWatch,
                                    groups,
                                    WatchResultTile(
                                      items: data,
                                      userWatch: userWatch,
                                    ),
                                  ),
                                )
                              : SizedBox.shrink();
                        },
                        error: (error, stackTrace) {
                          AppLogger.error(
                            'Failed to load watch "${userWatch.watch.name}"',
                            source: 'watch',
                            error: error,
                            stackTrace: stackTrace,
                          );
                          return _dismissibleWatch(
                            userWatch,
                            _watchActions(
                              userWatch,
                              groups,
                              Card(
                                child: ListTile(
                                  title: Text("Error loading watch"),
                                  subtitle: Text(userWatch.url),
                                ),
                              ),
                            ),
                          );
                        },
                        loading: () {
                          return _dismissibleWatch(
                            userWatch,
                            _watchActions(
                              userWatch,
                              groups,
                              const Card(
                                child: ListTile(
                                  title: Text("Loading watch"),
                                  trailing: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                }).toList(),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.pushNamed(
            Routes.watchBuilder,
            queryParameters: {'id': widget.watchKey},
          );
        },
        label: Flex(
          direction: Axis.horizontal,
          children: [
            Icon(Icons.build),
            const SizedBox(width: AppSpacing.small),
            Text("Build Watch"),
          ],
        ),
      ),
    );
  }

  Widget _dismissibleWatch(UserWatch userWatch, Widget child) {
    return Dismissible(
      key: ValueKey(userWatch.storageKey),
      onDismissed: (_) => _deleteWatch(userWatch),
      background: _deleteBackground(Alignment.centerLeft),
      secondaryBackground: _deleteBackground(Alignment.centerRight),
      child: child,
    );
  }

  Widget _watchWithGroupAction(
    UserWatch userWatch,
    bool isInAnyGroup,
    Widget tile,
  ) {
    return Row(
      children: [
        Expanded(child: tile),
        IconButton(
          tooltip: isInAnyGroup ? 'Manage groups' : 'Add to group',
          onPressed: () => _manageGroups(userWatch),
          icon: Icon(
            isInAnyGroup
                ? Icons.folder_special
                : Icons.create_new_folder_outlined,
          ),
        ),
      ],
    );
  }

  Widget _watchActions(
    UserWatch userWatch,
    Iterable<Group> groups,
    Widget tile,
  ) {
    return Row(
      children: [
        Expanded(
          child: _watchWithGroupAction(
            userWatch,
            groups.any(
              (group) =>
                  group.watches.any((watch) => _sameWatch(watch, userWatch)),
            ),
            tile,
          ),
        ),
        IconButton(
          tooltip: 'Delete watch',
          onPressed: () => _deleteWatch(userWatch),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }

  bool _sameWatch(UserWatch left, UserWatch right) {
    if (left.watch.id != right.watch.id || left.url != right.url) {
      return false;
    }
    if (left.sourceWatchKey.isNotEmpty && right.sourceWatchKey.isNotEmpty) {
      return left.sourceWatchKey == right.sourceWatchKey;
    }
    return true;
  }

  List<UserWatch> _userWatchesForCurrentWatch() {
    final userWatchBox = Hive.box<UserWatch>(MyBox.userWatches);
    final watchBox = Hive.box<Watch>(MyBox.watches);
    return userWatchBox.values.where((userWatch) {
      if (userWatch.sourceWatchKey.isNotEmpty) {
        return userWatch.sourceWatchKey == widget.watchKey;
      }

      final matches = watchBox.keys.where((key) {
        final watch = watchBox.get(key);
        return watch != null &&
            watch.id == userWatch.watch.id &&
            watch.name == userWatch.watch.name &&
            watch.url == userWatch.watch.url &&
            watch.homepage == userWatch.watch.homepage;
      });
      return matches.length == 1 &&
          matches.single.toString() == widget.watchKey;
    }).toList();
  }

  Widget _deleteBackground(Alignment alignment) {
    return Container(
      color: Colors.red,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xLarge),
      child: const Icon(Icons.delete_outline, color: Colors.white),
    );
  }
}
