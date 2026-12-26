import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raven/features/common/ui/widgets/empty_list.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/features/watch/repository/watch_provider.dart';
import 'package:raven/features/watch/ui/watch_result_tile.dart';
import 'package:raven/routing/routes.dart';

class GroupWatchesView extends ConsumerStatefulWidget {
  final bool isVisible;

  const GroupWatchesView({this.isVisible = true, super.key});

  @override
  ConsumerState<GroupWatchesView> createState() => _GroupWatchesViewState();
}

class _GroupWatchesViewState extends ConsumerState<GroupWatchesView> {
  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    final activeGroup = ref.watch(activeGroupProvider);
    final groups = ref.watch(groupsNotifierProvider);
    final group = activeGroup == null
        ? null
        : groups
              .where((candidate) => candidate.id == activeGroup.id)
              .firstOrNull;
    if (group == null) {
      return Center(
        child: EmptyStateWidget(
          title: 'No group selected',
          subtitle: 'Select a group to see its watches.',
          icon: Icons.folder_open,
          actionButtonText: 'Browse groups',
          onAction: () => context.push(Routes.groups),
        ),
      );
    }

    if (group.watches.isEmpty) {
      return Center(
        child: EmptyStateWidget(
          title: 'No watches in ${group.name}',
          subtitle: 'Add watches to this group to see their latest results.',
          icon: Icons.visibility_off_outlined,
          actionButtonText: 'Manage groups',
          onAction: () => context.push(Routes.groups),
        ),
      );
    }

    return RefreshIndicator.adaptive(
      onRefresh: () => _refreshWatches(group),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          for (final userWatch in group.watches) _watchResult(userWatch),
        ],
      ),
    );
  }

  Widget _watchResult(UserWatch userWatch) {
    return ref
        .watch(userWatchProvider(userWatch))
        .when(
          data: (items) => items == null
              ? const SizedBox.shrink()
              : WatchResultTile(
                  items: items,
                  userWatch: userWatch,
                  showLastChecked: false,
                ),
          error: (error, stackTrace) => Card(
            child: ListTile(
              title: const Text('Error loading watch'),
              subtitle: Text(userWatch.url),
            ),
          ),
          loading: () => const Card(
            child: ListTile(
              leading: SizedBox(
                width: AppSizes.progressIndicator,
                height: AppSizes.progressIndicator,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.progressStroke,
                ),
              ),
              title: Text('Loading watch...'),
            ),
          ),
        );
  }

  Future<void> _refreshWatches(Group group) async {
    final errors = <Object>[];
    await Future.wait(
      group.watches.map((userWatch) async {
        final provider = userWatchProvider(userWatch);
        ref.invalidate(provider);
        try {
          await ref.read(provider.future);
        } catch (error) {
          errors.add(error);
        }
      }),
    );

    if (errors.isNotEmpty && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${errors.length} watch${errors.length == 1 ? '' : 'es'} could not be refreshed: ${errors.first}',
          ),
        ),
      );
    }
  }
}
