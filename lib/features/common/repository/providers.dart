import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:http_cache_hive_store/http_cache_hive_store.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:klaws/provider/feed_extractor.dart';
import 'package:klaws/provider/trend_extractor.dart';
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/common/repository/ddgs_search_engine.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/common/repository/dio_logging.dart';
import 'package:raven/features/common/repository/favicon_provider.dart';
import 'package:raven/features/common/repository/search_engine.dart';
import 'package:raven/features/common/repository/searxng_search_engine.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/settings/repository/notifiers.dart';
import 'package:raven/features/subscriptions/model/rss_publisher.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/translation/repository/factory.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/hive/boxes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:rss_dart/dart_rss.dart';
import 'image.dart';

part 'providers.g.dart';

final publisherNotifierProvider =
    NotifierProvider<PublisherNotifier, Iterable<Publisher>>(
      () => PublisherNotifier(),
    );

final watchesNotifierProvider =
    NotifierProvider<WatchesNotifier, Iterable<Watch>>(() => WatchesNotifier());

final trendsNotifierProvider =
    NotifierProvider<TrendsNotifier, Iterable<Trends>>(() => TrendsNotifier());

class PublisherNotifier extends Notifier<Iterable<Publisher>> {
  @override
  Iterable<Publisher> build() {
    return Hive.box<Publisher>(MyBox.publishers).values.toList();
  }

  void refresh() {
    state = Hive.box<Publisher>(MyBox.publishers).values.toList();
  }

  void delete(String publisherId) async {
    final publishers = Hive.box<Publisher>(MyBox.publishers);
    await publishers.delete(publisherId);
    await Hive.box<String>(MyBox.publisherSources).delete(publisherId);
    state = publishers.values.toList();
  }
}

class WatchesNotifier extends Notifier<Iterable<Watch>> {
  @override
  Iterable<Watch> build() {
    return Hive.box<Watch>(MyBox.watches).values.toList();
  }

  void refresh() {
    state = Hive.box<Watch>(MyBox.watches).values.toList();
  }

  Future<void> delete(Watch watch) async {
    final watches = Hive.box<Watch>(MyBox.watches);
    Object? keyToDelete;
    Object? matchingIdKey;
    for (final key in watches.keys) {
      final storedWatch = watches.get(key);
      if (identical(storedWatch, watch)) {
        keyToDelete = key;
        break;
      }
      if (matchingIdKey == null && storedWatch?.id == watch.id) {
        matchingIdKey = key;
      }
    }
    keyToDelete ??= matchingIdKey;
    if (keyToDelete != null) {
      final watchKeys = watches.keys.toList();
      final userWatches = Hive.box<UserWatch>(MyBox.userWatches);
      final deletedUserWatchKeys = <Object>[];
      for (final userWatchKey in userWatches.keys) {
        final userWatch = userWatches.get(userWatchKey);
        if (userWatch != null &&
            _belongsToSourceWatch(userWatch, keyToDelete, watches, watchKeys)) {
          deletedUserWatchKeys.add(userWatchKey);
        }
      }
      await userWatches.deleteAll(deletedUserWatchKeys);

      final groups = Hive.box<Group>(MyBox.groups);
      var groupsChanged = false;
      for (final groupKey in groups.keys.toList()) {
        final group = groups.get(groupKey);
        if (group == null) continue;
        final remainingWatches = group.watches
            .where(
              (userWatch) => !_belongsToSourceWatch(
                userWatch,
                keyToDelete!,
                watches,
                watchKeys,
              ),
            )
            .toSet();
        if (remainingWatches.length != group.watches.length) {
          groupsChanged = true;
          await groups.put(
            groupKey,
            Group(
              id: group.id,
              iconId: group.iconId,
              name: group.name,
              subscriptions: group.subscriptions,
              watches: remainingWatches,
              trends: group.trends,
              themeName: group.themeName,
            ),
          );
        }
      }
      if (groupsChanged) {
        ref.read(groupsNotifierProvider.notifier).refresh();
      }

      await watches.delete(keyToDelete);
      await Hive.box<String>(MyBox.watchSources).delete(keyToDelete);
    }
    state = watches.values.toList();
  }

  bool _belongsToSourceWatch(
    UserWatch userWatch,
    Object sourceWatchKey,
    Box<Watch> watches,
    List<dynamic> watchKeys,
  ) {
    if (userWatch.sourceWatchKey.isNotEmpty) {
      return userWatch.sourceWatchKey == sourceWatchKey.toString();
    }

    final matchingKeys = watchKeys.where((key) {
      final candidate = watches.get(key);
      return candidate != null &&
          candidate.id == userWatch.watch.id &&
          candidate.name == userWatch.watch.name &&
          candidate.url == userWatch.watch.url &&
          candidate.homepage == userWatch.watch.homepage;
    }).toList();
    return matchingKeys.length == 1 && matchingKeys.single == sourceWatchKey;
  }
}

class TrendsNotifier extends Notifier<Iterable<Trends>> {
  @override
  Iterable<Trends> build() {
    return Hive.box<Trends>(MyBox.trends).values.toList();
  }

  void refresh() {
    state = Hive.box<Trends>(MyBox.trends).values.toList();
  }

  Future<void> addTrend(Trends trend, {String? sourceUrl}) async {
    final trends = Hive.box<Trends>(MyBox.trends);
    final trendSources = Hive.box<dynamic>(MyBox.trendSources);
    if (sourceUrl != null) {
      final sourceKey = trendSources.get(sourceUrl);
      if (sourceKey != null && trends.containsKey(sourceKey)) {
        await trends.put(sourceKey, trend);
        state = trends.values.toList();
        return;
      }
    }

    final matchingKeys = trends.keys
        .where((key) => trends.get(key) == trend)
        .toList();

    Object key;
    if (matchingKeys.isEmpty) {
      key = await trends.add(trend);
    } else {
      key = matchingKeys.first;
      await trends.put(key, trend);
      for (final key in matchingKeys.skip(1)) {
        await trends.delete(key);
        for (final source in trendSources.keys.toList()) {
          if (trendSources.get(source) == key) {
            await trendSources.put(source, matchingKeys.first);
          }
        }
      }
    }

    if (sourceUrl != null) {
      await trendSources.put(sourceUrl, key);
    }
    state = trends.values.toList();
  }

  Future<void> delete(Trends trend) async {
    final trends = Hive.box<Trends>(MyBox.trends);
    final matchingKeys = trends.keys
        .where((key) => trends.get(key) == trend)
        .toList();
    for (final key in matchingKeys) {
      await trends.delete(key);
    }
    final trendSources = Hive.box<dynamic>(MyBox.trendSources);
    for (final source in trendSources.keys.toList()) {
      if (matchingKeys.contains(trendSources.get(source))) {
        await trendSources.delete(source);
      }
    }
    state = trends.values.toList();
  }
}

final Provider<Dio> dioProvider = Provider(isAutoDispose: true, (ref) {
  var dio = createLoggedDio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (options.uri.scheme != 'file') {
          handler.next(options);
          return;
        }

        try {
          final contents = await File.fromUri(options.uri).readAsString();
          handler.resolve(
            Response<String>(requestOptions: options, data: contents),
          );
        } catch (error, stackTrace) {
          AppLogger.error(
            'Failed to read local file request',
            source: 'network',
            error: error,
            stackTrace: stackTrace,
          );
          handler.reject(
            DioException(
              requestOptions: options,
              error: error,
              stackTrace: stackTrace,
            ),
          );
        }
      },
    ),
  );

  if (Settings().get(Settings.cacheRequests)) {
    final cacheRoot = Hive.box(MyBox.settings).get('temp-dir');
    if (cacheRoot is! String || cacheRoot.isEmpty) {
      throw StateError('The temporary directory has not been initialized.');
    }
    final cachePath = '$cacheRoot/dio_cache';
    Directory(cachePath).createSync(recursive: true);
    var store = HiveCacheStore(cachePath);
    var options = CacheOptions(
      store: store,
      policy: CachePolicy.request,
      hitCacheOnErrorCodes: [401, 403],
      maxStale: const Duration(days: 7),
      priority: CachePriority.normal,
      keyBuilder: CacheOptions.defaultCacheKeyBuilder,
      allowPostMethod: false,
    );
    dio.interceptors.add(DioCacheInterceptor(options: options));
  }
  return dio;
});

final searchEngineProvider = Provider<SearchEngine>((ref) {
  ref.watch(settingsNotifier);
  final settings = Settings();
  return switch (settings.get(Settings.searchResultsProvider)) {
    'none' => _EmptySearchEngine(),
    'duckduckgo' => DdgsSearchEngine(),
    'searxng' => SearXNGSearchEngine(
      instanceUrl: settings.get(Settings.searxngInstance) as String,
      dio: ref.watch(dioProvider),
    ),
    final provider => throw StateError(
      'Unsupported search results provider: $provider',
    ),
  };
});

final Provider<DateTime> dateProvider = Provider(isAutoDispose: true, (_) {
  return DateTime.now();
});

@riverpod
Future<List<Article>> fetchFeedArticles(Ref ref, {required int page}) async {
  List<Article> articles = [];
  final dio = ref.read(dioProvider);
  final publishersById = {
    for (final publisher in Hive.box<Publisher>(MyBox.publishers).values)
      publisher.id: publisher,
  };
  List<UserSubscription> subscriptions = Hive.box<UserSubscription>(
    MyBox.userSubscriptions,
  ).values.toList();
  for (var subscription in subscriptions) {
    var publisher = publishersById[subscription.publisherId];
    if (publisher == null) {
      AppLogger.warning(
        'Skipping feed subscription for missing publisher '
        '${subscription.publisherId}',
        source: 'feed',
      );
      continue;
    }
    if (publisher.id.startsWith("RSS#")) {
      publisher = RssPublisher(
        id: publisher.id,
        name: publisher.name,
        homePage: publisher.homePage,
        hasSearchSupport: publisher.hasSearchSupport,
        hasCustomSupport: publisher.hasCustomSupport,
        iconUrl: publisher.iconUrl,
        siteCategories: publisher.siteCategories,
      );
    }
    try {
      var articles_ = await extractCategoryArticles(
        publisher,
        subscription.category.values.firstOrNull ?? "",
        page,
        dio,
      );

      await translateArticles(articles_);

      articles.addAll(articles_);
    } catch (err, stackTrace) {
      AppLogger.error(
        'Failed to fetch feed articles for ${publisher.name}',
        source: 'feed',
        error: err,
        stackTrace: stackTrace,
      );
    }
  }
  articles.sort((a, b) {
    if (a.publishedAt != null && b.publishedAt != null) {
      return b.publishedAt!.compareTo(a.publishedAt!);
    }
    return -1;
  });
  return deduplicateArticlesByUrl(articles);
}

List<Article> deduplicateArticlesByUrl(Iterable<Article> articles) {
  final seenUrls = <String>{};
  return articles
      .where((article) => article.url.isEmpty || seenUrls.add(article.url))
      .toList();
}

@riverpod
Future<List<String>> fetchTrends(Ref ref) async {
  try {
    List<String> trends = [];
    final selectedGroup = ref.watch(activeGroupProvider);
    final dio = ref.read(dioProvider);
    for (var trend in selectedGroup?.trends ?? <Trends>{}) {
      trends.addAll(await extractTrends(trend, dio));
    }
    return trends.toSet().toList();
  } catch (e, stackTrace) {
    AppLogger.error(
      'Failed to fetch trends',
      source: 'trends',
      error: e,
      stackTrace: stackTrace,
    );
    return [];
  }
}

@riverpod
Future<List<String>> fetchSearchEngineSuggestions(
  Ref ref, {
  required String query,
}) async {
  return ref.watch(searchEngineProvider).suggestions(query);
}

@riverpod
Future<List<Article>> fetchSearchEngineArticles(
  Ref ref, {
  required String query,
}) async {
  final articles = await ref
      .watch(searchEngineProvider)
      .searchNews(query, maxResults: 5);
  await translateArticles(articles);

  return articles;
}

@riverpod
Future<List<SearchImageResult>> fetchSearchEngineImages(
  Ref ref, {
  required String query,
}) async {
  return ref.watch(searchEngineProvider).searchImages(query, maxResults: 5);
}

class _EmptySearchEngine implements SearchEngine {
  @override
  Future<List<String>> suggestions(String query) async => [];

  @override
  Future<List<Article>> searchNews(
    String query, {
    required int maxResults,
  }) async => [];

  @override
  Future<List<SearchImageResult>> searchImages(
    String query, {
    required int maxResults,
  }) async => [];
}

Future<void> translateArticles(Iterable<Article> articles) async {
  if (Settings().get(Settings.libreTranslateEnabled)) {
    for (var article in articles) {
      var translatedArticle = await translateArticle(article);
      article.title = translatedArticle.title;
      article.excerpt = translatedArticle.excerpt;
      article.content = translatedArticle.content;
    }
  }
}

@riverpod
Future<List<Article>> fetchCategoryArticles(
  Ref ref, {
  required int page,
  required Publisher publisher,
  required String category,
}) async {
  List<Article> articles = [];
  try {
    var articles_ = await extractCategoryArticles(
      publisher,
      category,
      page,
      ref.read(dioProvider),
    );
    articles.addAll(articles_);
  } catch (err, stackTrace) {
    AppLogger.error(
      'Failed to fetch category articles for ${publisher.name}',
      source: 'feed',
      error: err,
      stackTrace: stackTrace,
    );
  }
  articles.sort((a, b) {
    if (a.publishedAt != null && b.publishedAt != null) {
      return b.publishedAt!.compareTo(a.publishedAt!);
    }
    return -1;
  });
  await translateArticles(articles);
  return articles;
}

@riverpod
Future<List<Article>> fetchSearchArticles(
  Ref ref, {
  required int page,
  required String query,
}) async {
  List<Article> articles = [];
  final dio = ref.read(dioProvider);
  final publishersById = {
    for (final publisher in Hive.box<Publisher>(MyBox.publishers).values)
      publisher.id: publisher,
  };
  var subscriptions = Hive.box<UserSubscription>(
    MyBox.userSubscriptions,
  ).values;
  for (var subscription in subscriptions) {
    final publisher = publishersById[subscription.publisherId];
    if (publisher == null) {
      AppLogger.warning(
        'Skipping search subscription for missing publisher '
        '${subscription.publisherId}',
        source: 'search',
      );
      continue;
    }
    try {
      var articles_ = await extractSearchArticles(publisher, query, page, dio);
      articles.addAll(articles_);
    } catch (err, stackTrace) {
      AppLogger.error(
        'Failed to search articles from ${publisher.name}',
        source: 'search',
        error: err,
        stackTrace: stackTrace,
      );
    }
  }
  articles.sort((a, b) {
    if (a.publishedAt != null && b.publishedAt != null) {
      return b.publishedAt!.compareTo(a.publishedAt!);
    }
    return -1;
  });
  await translateArticles(articles);
  return articles;
}

// @riverpod
Future<Article> translateArticle(Article article) async {
  var settings = Settings();
  if (!Settings().get(Settings.libreTranslateEnabled)) {
    return article;
  }
  var translator = getTranslator(settings);
  var apiKey = settings.get(Settings.libreTranslateKey);
  var dest = settings.get(Settings.libreTranslateLang);
  settings.get(Settings.libreTranslateKey);
  var title = await translator.translate(article.title, apiKey, "auto", dest);
  var excerpt = await translator.translate(
    article.excerpt,
    apiKey,
    "auto",
    dest,
  );
  var content = await translator.translate(
    article.content,
    apiKey,
    "auto",
    dest,
    isHtml: true,
  );
  article.title = title ?? article.title;
  article.excerpt = excerpt ?? article.excerpt;
  article.content = content ?? article.content;
  return article;
}

@riverpod
Future<List<Article>> articlesFromUrl(Ref ref, String rssFeedUrl) async {
  var response = await ref.read(dioProvider).get(rssFeedUrl);
  var xml = response.data;
  var rssFeed = WebFeed.fromXmlString(xml);
  List<Article> articles = [];

  var publisher = Publisher(
    id: md5.convert(utf8.encode(response.realUri.toString())).toString(),
    name: rssFeed.title,
    homePage: rssFeed.links.firstOrNull ?? "",
    hasSearchSupport: false,
    hasCustomSupport: false,
    iconUrl: faviconUrl(rssFeed.links.firstOrNull ?? ""),
    siteCategories: [],
  );

  for (var item in rssFeed.items) {
    articles.add(
      Article(
        publisher: publisher,
        name: publisher.name,
        title: item.title,
        content: item.body,
        excerpt: "",
        author: publisher.name,
        url: item.links.firstOrNull ?? "",
        thumbnail: "",
        category: "",
        tags: [],
        publishedAt: item.updated,
        publishedAtString: item.updated.toString(),
      ),
    );
  }
  return articles;
}

final articleProvider = FutureProvider.autoDispose.family<Article, Article>((
  ref,
  article,
) async {
  var article_ = await extractArticle(article, ref.read(dioProvider));
  return translateArticle(article_);
});

final imageMajorColorProvider = FutureProvider.autoDispose
    .family<List<Color>, Article>((ref, article) async {
      return getColorsFromImage(
        CachedNetworkImageProvider(article.publisher.iconUrl),
      );
    });

final categoryProvider = FutureProvider.autoDispose
    .family<Map<String, String>, Publisher>((ref, publisher) async {
      return extractCategories(publisher, ref.read(dioProvider));
    });

final shouldShowImages = Provider<bool>(isAutoDispose: true, (ref) {
  return Settings().get(Settings.showImages);
});
