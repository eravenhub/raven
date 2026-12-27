import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_selector/file_selector.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/design_tokens.dart';

import 'package:raven/features/common/ui/publisher.dart';
import 'package:raven/features/common/ui/widgets/empty_list.dart';
import 'package:raven/features/subscriptions/repository/providers.dart';
import 'package:raven/features/subscriptions/repository/local_source_file.dart';
import 'package:raven/features/subscriptions/repository/source_refresh.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/routing/routes.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionsPage extends ConsumerStatefulWidget {
  const SubscriptionsPage({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  ConsumerState<SubscriptionsPage> createState() => _SubscriptionsPageState();
}

class _SubscriptionsPageState extends ConsumerState<SubscriptionsPage> {
  final TextEditingController _feedController = TextEditingController();
  final TextEditingController _watchController = TextEditingController();
  final TextEditingController _trendController = TextEditingController();
  final List<String> _submittedFeedUrls = [];
  final List<String> _submittedWatchUrls = [];
  final List<String> _submittedTrendUrls = [];
  bool _importingFiles = false;
  bool _updatingSources = false;

  @override
  void dispose() {
    _feedController.dispose();
    _watchController.dispose();
    _trendController.dispose();
    super.dispose();
  }

  void _submitUrls({
    required TextEditingController controller,
    required List<String> submittedUrls,
    required void Function(String url) invalidateUrl,
    required VoidCallback refresh,
  }) {
    final urls = controller.text
        .split('\n')
        .map((url) => url.trim())
        .where((url) => url.isNotEmpty)
        .toList();
    if (urls.isEmpty) return;

    for (final url in urls) {
      invalidateUrl(url);
    }

    setState(() {
      submittedUrls.addAll(urls);
      controller.clear();
    });
    refresh();
  }

  Future<void> _pickSourceFiles(int tabIndex) async {
    if (_importingFiles) return;

    setState(() {
      _importingFiles = true;
    });
    final failures = <String>[];
    var importedCount = 0;
    try {
      final files = await openFiles();
      if (files.isEmpty) return;

      for (final file in files) {
        try {
          final sourceUrl = await persistSourceFile(
            fileName: file.name,
            bytes: await file.readAsBytes(),
          );
          switch (tabIndex) {
            case 0:
              final provider = savePublisherProvider(url: sourceUrl);
              ref.invalidate(provider);
              await ref.read(provider.future);
              break;
            case 1:
              final provider = downloadWatchProvider(url: sourceUrl);
              ref.invalidate(provider);
              await ref.read(provider.future);
              break;
            case 2:
              final provider = downloadTrendProvider(url: sourceUrl);
              ref.invalidate(provider);
              await ref.read(provider.future);
              break;
          }
          importedCount++;
        } catch (error) {
          failures.add('${file.name}: $error');
        }
      }
    } catch (error) {
      failures.add(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _importingFiles = false;
        });
      }
    }

    if (!mounted || (importedCount == 0 && failures.isEmpty)) return;
    final message = failures.isEmpty
        ? 'Imported $importedCount source file${importedCount == 1 ? '' : 's'}.'
        : importedCount == 0
        ? 'Could not import files: ${failures.first}'
        : 'Imported $importedCount file${importedCount == 1 ? '' : 's'}; '
              '${failures.length} failed: ${failures.first}';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _updateSources() async {
    setState(() {
      _updatingSources = true;
    });
    try {
      final result = await ref.refresh(sourceRefreshProvider.future);
      if (!mounted) return;
      final message = result.total == 0
          ? 'No saved source URLs to update.'
          : result.failed == 0
          ? 'Updated ${result.updated} source${result.updated == 1 ? '' : 's'}.'
          : '${result.updated} updated; ${result.failed} failed.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not manually refresh sources',
        source: 'sources',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update sources: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _updatingSources = false;
        });
      }
    }
  }

  Future<void> _deleteWatch(Watch watch) async {
    try {
      await ref.read(watchesNotifierProvider.notifier).delete(watch);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete watch: $error')),
        );
      }
    }
  }

  String _relativeTime(DateTime time) {
    final difference = DateTime.now().difference(time);
    if (difference.inSeconds < 60) return 'just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }

  String _sourceStatusText(String kind, String url, {String? existing}) {
    final status = readSourceRefreshStatus(kind, url);
    final refreshText = status == null
        ? 'Not refreshed yet'
        : switch (status.status) {
            'refreshing' =>
              'Refreshing now • started ${_relativeTime(status.checkedAt)}',
            'updated' => 'Updated • ${_relativeTime(status.checkedAt)}',
            'failed' => 'Failed • ${_relativeTime(status.checkedAt)}',
            _ => '${status.status} • ${_relativeTime(status.checkedAt)}',
          };
    if (existing == null || existing.isEmpty) return refreshText;
    return '$existing\n$refreshText';
  }

  Widget _aggregateRefreshBanner() {
    final status = readAggregateSourceRefreshStatus();
    if (status == null) {
      return const SizedBox.shrink();
    }
    final text = switch (status.status) {
      'refreshing' =>
        'Refreshing sources • started ${_relativeTime(status.checkedAt)}',
      'completed-with-errors' =>
        'Last refresh ${_relativeTime(status.checkedAt)} • '
            '${status.updated ?? 0} updated, ${status.failed ?? 0} failed',
      _ =>
        'Last refresh ${_relativeTime(status.checkedAt)} • '
            '${status.updated ?? 0} updated',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.medium,
        AppSpacing.small,
        AppSpacing.medium,
        0,
      ),
      child: Card(
        child: ListTile(
          dense: true,
          leading: Icon(
            status.status == 'completed-with-errors'
                ? Icons.warning_amber_rounded
                : status.status == 'refreshing'
                ? Icons.sync_rounded
                : Icons.check_circle_outline,
          ),
          title: Text(text),
        ),
      ),
    );
  }

  Future<void> _openExamples() async {
    final url = Uri.parse('https://github.com/eravenhub/sources');
    if (!await launchUrl(url)) {
      AppLogger.error('Could not launch examples URL', source: 'subscriptions');
      throw Exception('Could not launch $url');
    }
  }

  Widget _buildEmptyState({required String title, required String subtitle}) {
    return EmptyStateWidget(
      title: title,
      subtitle: subtitle,
      actionButtonText: "Examples",
      onAction: _openExamples,
    );
  }

  Widget _buildUrlInput({
    required TextEditingController controller,
    required List<String> submittedUrls,
    required bool Function(WidgetRef ref, String url) isUrlLoading,
    required VoidCallback onSubmit,
    required VoidCallback onPickFiles,
  }) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: AppInsets.urlEntry,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  hintText: "Enter source URLs, one per line, or choose files",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.large),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.fieldHorizontal,
                    vertical: AppSpacing.medium,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            IconButton(
              onPressed: _importingFiles ? null : onPickFiles,
              icon: const Icon(Icons.folder_open),
              tooltip: 'Choose source files',
            ),
            Consumer(
              builder: (context, ref, child) {
                final isLoading =
                    _importingFiles ||
                    submittedUrls.any((url) => isUrlLoading(ref, url));
                return IconButton.filled(
                  onPressed: isLoading ? null : onSubmit,
                  icon: isLoading
                      ? const SizedBox(
                          width: AppSizes.smallProgressIndicator,
                          height: AppSizes.smallProgressIndicator,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.progressStroke,
                          ),
                        )
                      : const Icon(Icons.add),
                  tooltip: "Fetch source",
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionTab({
    required Widget content,
    required TextEditingController controller,
    required List<String> submittedUrls,
    required bool Function(WidgetRef ref, String url) isUrlLoading,
    required VoidCallback onSubmit,
    required VoidCallback onPickFiles,
  }) {
    return Column(
      children: [
        Expanded(child: content),
        _buildUrlInput(
          controller: controller,
          submittedUrls: submittedUrls,
          isUrlLoading: isUrlLoading,
          onSubmit: onSubmit,
          onPickFiles: onPickFiles,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final publishers = ref.watch(publisherNotifierProvider);
    final watches = ref.watch(watchesNotifierProvider);
    final watchBox = Hive.box<Watch>(MyBox.watches);
    final trendBox = Hive.box<Trends>(MyBox.trends);
    final trendSources = Hive.box<dynamic>(MyBox.trendSources);
    final trends = ref.watch(trendsNotifierProvider);
    return DefaultTabController(
      initialIndex: widget.initialTabIndex,
      length: 3,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: const Text("Sources"),
          actions: [
            IconButton(
              tooltip: 'Update sources now',
              onPressed: _updatingSources ? null : _updateSources,
              icon: _updatingSources
                  ? const SizedBox(
                      width: AppSizes.smallProgressIndicator,
                      height: AppSizes.smallProgressIndicator,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSizes.progressStroke,
                      ),
                    )
                  : const Icon(Icons.refresh_rounded),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(icon: Icon(Icons.feed), child: Text("Feeds")),
              Tab(icon: Icon(Icons.remove_red_eye), child: Text("Watches")),
              Tab(icon: Icon(Icons.trending_up), child: Text("Trends")),
            ],
          ),
        ),
        body: ValueListenableBuilder<Box<dynamic>>(
          valueListenable: Hive.box<dynamic>(
            MyBox.sourceRefreshes,
          ).listenable(),
          builder: (context, refreshBox, _) {
            return Column(
              children: [
                _aggregateRefreshBanner(),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildSubscriptionTab(
                        content: publishers.isEmpty
                            ? _buildEmptyState(
                                title: "No feed added",
                                subtitle:
                                    "Add either RSS feed URLs or one of the URLs from the examples below to get started.",
                              )
                            : ListView(
                                children: [
                                  ...publishers.map((publisher) {
                                    final sourceUrl = Hive.box<String>(
                                      MyBox.publisherSources,
                                    ).get(publisher.id);
                                    final existing =
                                        publisher.siteCategories.isNotEmpty
                                        ? publisher.siteCategories.join(", ")
                                        : null;
                                    return ListTile(
                                      title: Text(publisher.name),
                                      subtitle: Text(
                                        sourceUrl == null
                                            ? existing ?? 'Not refreshed yet'
                                            : _sourceStatusText(
                                                'publisher',
                                                sourceUrl,
                                                existing: existing,
                                              ),
                                      ),
                                      leading: PublisherIcon(publisher),
                                      trailing: IconButton(
                                        onPressed: () {
                                          ref
                                              .read(
                                                publisherNotifierProvider
                                                    .notifier,
                                              )
                                              .delete(publisher.id);
                                        },
                                        icon: Icon(Icons.delete),
                                      ),
                                      onTap: () {
                                        context.pushNamed(
                                          Routes.publisher,
                                          queryParameters: {'id': publisher.id},
                                        );
                                      },
                                    );
                                  }),
                                ],
                              ),
                        controller: _feedController,
                        submittedUrls: _submittedFeedUrls,
                        isUrlLoading: (ref, url) {
                          return ref
                              .watch(savePublisherProvider(url: url))
                              .isLoading;
                        },
                        onSubmit: () => _submitUrls(
                          controller: _feedController,
                          submittedUrls: _submittedFeedUrls,
                          invalidateUrl: (url) {
                            ref.invalidate(savePublisherProvider(url: url));
                          },
                          refresh: () => ref
                              .read(publisherNotifierProvider.notifier)
                              .refresh(),
                        ),
                        onPickFiles: () => _pickSourceFiles(0),
                      ),
                      _buildSubscriptionTab(
                        content: watches.isEmpty
                            ? _buildEmptyState(
                                title: "No watches added",
                                subtitle:
                                    "Watches let you monitor specific content from the internet."
                                    "\nExamples: Prices, Scores, Weather, etc.",
                              )
                            : ListView(
                                children: [
                                  ...watches.map((watch) {
                                    final watchKey = watchBox.keys.firstWhere(
                                      (key) =>
                                          identical(watchBox.get(key), watch),
                                      orElse: () => null,
                                    );
                                    final sourceUrl = watchKey == null
                                        ? null
                                        : watchBox.keys.contains(watchKey)
                                        ? Hive.box<String>(
                                            MyBox.watchSources,
                                          ).get(watchKey)
                                        : null;
                                    return ListTile(
                                      leading: CachedNetworkImage(
                                        imageUrl: watch.favicon,
                                        height: AppSizes.thumbnailIcon,
                                        width: AppSizes.thumbnailIcon,
                                      ),
                                      title: Text(watch.name),
                                      subtitle: Text(
                                        sourceUrl == null
                                            ? watch.description
                                            : _sourceStatusText(
                                                'watch',
                                                sourceUrl,
                                                existing: watch.description,
                                              ),
                                      ),
                                      onTap: () {
                                        final watchKey = watchBox.keys
                                            .firstWhere(
                                              (key) => identical(
                                                watchBox.get(key),
                                                watch,
                                              ),
                                            );
                                        context.pushNamed(
                                          Routes.watch,
                                          queryParameters: {
                                            'id': watchKey.toString(),
                                          },
                                        );
                                      },
                                      trailing: IconButton(
                                        onPressed: () => _deleteWatch(watch),
                                        icon: Icon(Icons.delete),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                        controller: _watchController,
                        submittedUrls: _submittedWatchUrls,
                        isUrlLoading: (ref, url) => ref
                            .watch(downloadWatchProvider(url: url))
                            .isLoading,
                        onSubmit: () => _submitUrls(
                          controller: _watchController,
                          submittedUrls: _submittedWatchUrls,
                          invalidateUrl: (url) =>
                              ref.invalidate(downloadWatchProvider(url: url)),
                          refresh: () => ref
                              .read(watchesNotifierProvider.notifier)
                              .refresh(),
                        ),
                        onPickFiles: () => _pickSourceFiles(1),
                      ),
                      _buildSubscriptionTab(
                        content: trends.isEmpty
                            ? _buildEmptyState(
                                title: "No trends added",
                                subtitle:
                                    "Trends show up when using the search feature",
                              )
                            : ListView(
                                children: [
                                  ...trends.map((trend) {
                                    final trendKey = trendBox.keys.firstWhere(
                                      (key) =>
                                          identical(trendBox.get(key), trend),
                                      orElse: () => null,
                                    );
                                    final sourceUrl = trendSources.keys
                                        .cast<dynamic>()
                                        .whereType<String>()
                                        .firstWhere(
                                          (url) =>
                                              trendSources.get(url) == trendKey,
                                          orElse: () => '',
                                        );
                                    return ListTile(
                                      leading: CachedNetworkImage(
                                        imageUrl: trend.favicon,
                                        height: AppSizes.thumbnailIcon,
                                        width: AppSizes.thumbnailIcon,
                                      ),
                                      title: Text(trend.name),
                                      subtitle: sourceUrl.isEmpty
                                          ? const Text('Not refreshed yet')
                                          : Text(
                                              _sourceStatusText(
                                                'trend',
                                                sourceUrl,
                                              ),
                                            ),
                                      trailing: IconButton(
                                        onPressed: () {
                                          ref
                                              .read(
                                                trendsNotifierProvider.notifier,
                                              )
                                              .delete(trend);
                                        },
                                        icon: Icon(Icons.delete),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                        controller: _trendController,
                        submittedUrls: _submittedTrendUrls,
                        isUrlLoading: (ref, url) => ref
                            .watch(downloadTrendProvider(url: url))
                            .isLoading,
                        onSubmit: () => _submitUrls(
                          controller: _trendController,
                          submittedUrls: _submittedTrendUrls,
                          invalidateUrl: (url) =>
                              ref.invalidate(downloadTrendProvider(url: url)),
                          refresh: () => ref
                              .read(trendsNotifierProvider.notifier)
                              .refresh(),
                        ),
                        onPickFiles: () => _pickSourceFiles(2),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
