import 'package:material_ui/material_ui.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:raven/features/common/ui/widgets/article_card.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/widgets/empty_list.dart';
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/features/watch/ui/group_watches_view.dart';
import 'package:raven/routing/routes.dart';

class FeedPage extends ConsumerStatefulWidget {
  const FeedPage({super.key});

  @override
  ConsumerState<FeedPage> createState() => _FeedPageState();
}

class ArticlesNotifier extends Notifier<List<Article>> {
  int _page = 0;
  int _generation = 0;
  bool isLoading = false;

  @override
  List<Article> build() {
    return [];
  }

  Future<void> nextPage() async {
    final generation = _generation;
    final page = ++_page;
    isLoading = true;
    try {
      final value = await ref.read(
        fetchFeedArticlesProvider(page: page).future,
      );
      if (generation == _generation) {
        state = deduplicateArticlesByUrl([...state, ...value]);
      }
    } finally {
      if (generation == _generation) isLoading = false;
    }
  }

  void reset() {
    _generation++;
    _page = 0;
    isLoading = false;
    state = [];
  }
}

class _FeedPageState extends ConsumerState<FeedPage> {
  late final ScrollController _controller;
  static const _scrollThreshold = 0.99;
  int _selectedView = 0;
  bool _isLoadingInitialFeed = true;
  final articlesNotifier = NotifierProvider<ArticlesNotifier, List<Article>>(
    ArticlesNotifier.new,
  );

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
    _controller.addListener(_loadMore);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialFeed();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_loadMore);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeGroupProvider, (previousGroup, group) {
      if (group != null && !_isLoadingInitialFeed) _handleRefresh();
    });
    var isLoading = ref.watch(articlesNotifier.notifier).isLoading;
    var articles = ref.watch(articlesNotifier);
    var length = articles.length;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: AppInsets.articleCard,
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment<int>(
                    value: 0,
                    label: Text('Feed'),
                    icon: Icon(Icons.feed_outlined),
                  ),
                  ButtonSegment<int>(
                    value: 1,
                    label: Text('Watches'),
                    icon: Icon(Icons.visibility_outlined),
                  ),
                ],
                selected: {_selectedView},
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  setState(() => _selectedView = selection.first);
                },
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedView,
              children: [
                RefreshIndicator.adaptive(
                  onRefresh: _handleRefresh,
                  // todo: add previously loaded articles here
                  child: ListView.builder(
                    controller: _controller,
                    itemCount: length + 1,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      if (length == 0 && !isLoading && !_isLoadingInitialFeed) {
                        return Center(
                          child: EmptyStateWidget(
                            title: 'Its quiet here',
                            subtitle: 'A moment of calm before the news',
                            icon: Icons.newspaper,
                            actionButtonText: "Get started",
                            onAction: () {
                              context.push(Routes.subscriptions);
                            },
                          ),
                        );
                      } else if (index == length) {
                        return LinearProgressIndicator();
                      }
                      return ArticleCard(
                        article: ref.watch(articlesNotifier)[index],
                      );
                    },
                  ),
                ),
                GroupWatchesView(isVisible: _selectedView == 1),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRefresh() async {
    ref.read(articlesNotifier.notifier).reset();
    await ref.read(articlesNotifier.notifier).nextPage();
  }

  Future<void> _loadInitialFeed() async {
    _isLoadingInitialFeed = true;
    try {
      final defaultGroupName = ref.read(defaultGroupNameProvider);
      final defaultGroup = ref
          .read(groupsNotifierProvider)
          .where((group) => group.name == defaultGroupName)
          .firstOrNull;
      if (defaultGroup != null) {
        await ref.read(groupsNotifierProvider.notifier).loadGroup(defaultGroup);
      }

      await _handleRefresh();
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not load the initial feed',
        source: 'feed',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load the feed: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingInitialFeed = false);
      } else {
        _isLoadingInitialFeed = false;
      }
    }
  }

  Future<void> _loadMore() async {
    if (_shouldLoadMore()) {
      await ref.read(articlesNotifier.notifier).nextPage();
      AppLogger.debug(
        'Loaded another page at ${_scrollThreshold * 100}% scroll position',
        source: 'feed',
      );
    }
  }

  bool _shouldLoadMore() {
    var isEndOfList =
        _controller.offset >=
            _controller.position.maxScrollExtent * _scrollThreshold &&
        !_controller.position.outOfRange;
    return isEndOfList;
  }
}
