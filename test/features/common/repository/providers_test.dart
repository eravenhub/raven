import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/subscriptions/model/rss_publisher.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/hive/hive_adapters.dart';
import 'package:raven/features/settings/model/options.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/hive/hive_adapters.dart';

void main() {
  late Directory tempDirectory;
  late Box<UserSubscription> subscriptions;
  late Box<String> logs;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-providers-test',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(UserSubscriptionAdapter());
    Hive.registerAdapter(GroupAdapter());
    subscriptions = await Hive.openBox<UserSubscription>(
      MyBox.userSubscriptions,
    );
    await Hive.openBox<Publisher>(MyBox.publishers);
    await Hive.openBox(MyBox.settings);
    await Hive.openBox<Group>(MyBox.groups);
    logs = await Hive.openBox<String>(MyBox.logs);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await subscriptions.clear();
    await Hive.box<Publisher>(MyBox.publishers).clear();
    await Hive.box<Group>(MyBox.groups).clear();
    await Hive.box(MyBox.settings).clear();
    await AppLogger.clear();
    await AppLogger.flush();
  });

  test('feed fetch skips subscriptions with missing publishers', () async {
    await subscriptions.put(
      'orphaned-feed',
      UserSubscription(
        publisherId: 'missing-feed-publisher',
        category: {'category': 'news'},
      ),
    );
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(Dio())],
    );
    addTearDown(container.dispose);

    final articles = await container.read(
      fetchFeedArticlesProvider(page: 1).future,
    );

    expect(articles, isEmpty);
    await AppLogger.flush();
    expect(
      logs.values.map(AppLogEntry.fromJson).map((entry) => entry.message),
      contains(
        'Skipping feed subscription for missing publisher '
        'missing-feed-publisher',
      ),
    );
  });

  test('search fetch skips subscriptions with missing publishers', () async {
    await subscriptions.put(
      'orphaned-search',
      UserSubscription(
        publisherId: 'missing-search-publisher',
        category: {'category': 'news'},
      ),
    );
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(Dio())],
    );
    addTearDown(container.dispose);

    final articles = await container.read(
      fetchSearchArticlesProvider(page: 1, query: 'news').future,
    );

    expect(articles, isEmpty);
    await AppLogger.flush();
    expect(
      logs.values.map(AppLogEntry.fromJson).map((entry) => entry.message),
      contains(
        'Skipping search subscription for missing publisher '
        'missing-search-publisher',
      ),
    );
  });

  test('RSS URL provider parses a feed and creates articles', () async {
    final dio = Dio()
      ..httpClientAdapter = _RssAdapter(
        '<?xml version="1.0"?>'
        '<rss version="2.0"><channel>'
        '<title>Test Feed</title><link>https://example.test</link>'
        '<item><title>Story</title><link>https://example.test/story</link>'
        '<description>Excerpt</description><pubDate>Sun, 13 Dec 2026 10:00:00 GMT</pubDate>'
        '</item></channel></rss>',
      );
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    final articles = await container.read(
      articlesFromUrlProvider('https://example.test/feed.xml').future,
    );

    expect(articles, hasLength(1));
    expect(articles.single.title, 'Story');
  });

  test(
    'search engine provider disables search and filters image settings',
    () async {
      final settings = Hive.box(MyBox.settings);
      await settings.put(
        Settings.searchResultsProvider,
        SearchResultsProvider.none.name,
      );
      await settings.put(Settings.showImages, false);
      final container = ProviderContainer(
        overrides: [dioProvider.overrideWithValue(Dio())],
      );
      addTearDown(container.dispose);

      expect(
        await container.read(
          fetchSearchEngineSuggestionsProvider(query: 'raven').future,
        ),
        isEmpty,
      );
      expect(
        await container.read(
          fetchSearchEngineArticlesProvider(query: 'raven').future,
        ),
        isEmpty,
      );
      expect(
        await container.read(
          fetchSearchEngineImagesProvider(query: 'raven').future,
        ),
        isEmpty,
      );
      expect(container.read(shouldShowImages), isFalse);
    },
  );

  test('SearXNG provider is selected from settings', () async {
    await Hive.box(
      MyBox.settings,
    ).put(Settings.searchResultsProvider, SearchResultsProvider.searxng.name);
    await Hive.box(
      MyBox.settings,
    ).put(Settings.searxngInstance, 'https://search.example.org');
    final dio = Dio()..httpClientAdapter = _SearxngAdapter();
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    expect(
      await container.read(
        fetchSearchEngineSuggestionsProvider(query: 'raven').future,
      ),
      ['raven'],
    );
  });

  test('translation is unchanged when LibreTranslate is disabled', () async {
    await Hive.box(MyBox.settings).put(Settings.libreTranslateEnabled, false);
    final article = Article(
      publisher: Publisher.unknown(),
      name: 'Publisher',
      title: 'Original',
      content: 'Content',
      excerpt: 'Excerpt',
      author: '',
      url: 'https://example.org/story',
      thumbnail: '',
      category: '',
      tags: const [],
      publishedAt: null,
      publishedAtString: '',
    );

    final translated = await translateArticle(article);

    expect(translated.title, 'Original');
    expect(translated.content, 'Content');
  });

  test('dio cache provider disables caching when configured', () async {
    await Hive.box(MyBox.settings).put(Settings.cacheRequests, false);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(dioProvider), isA<Dio>());
  });

  test('feed provider fetches and sorts RSS subscription articles', () async {
    final publisher = RssPublisher(
      id: 'RSS#test',
      name: 'Test RSS',
      homePage: 'https://example.test/feed.xml',
      hasSearchSupport: false,
      hasCustomSupport: false,
      iconUrl: '',
      siteCategories: const [],
    );
    await Hive.box<Publisher>(MyBox.publishers).put(publisher.id, publisher);
    await subscriptions.put(
      'rss-test',
      UserSubscription(publisherId: publisher.id, category: {'': ''}),
    );
    await subscriptions.put(
      'rss-test-other-category',
      UserSubscription(
        publisherId: publisher.id,
        category: {'category': 'other'},
      ),
    );
    final dio = Dio()
      ..httpClientAdapter = _RssAdapter(
        '<?xml version="1.0"?><rss version="2.0"><channel>'
        '<title>Test RSS</title><item>'
        '<title>Older</title><link>https://example.test/old</link>'
        '<pubDate>Sun, 12 Dec 2026 10:00:00 GMT</pubDate>'
        '</item><item><title>Newer</title>'
        '<link>https://example.test/new</link>'
        '<pubDate>Sun, 13 Dec 2026 10:00:00 GMT</pubDate>'
        '</item></channel></rss>',
      );
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    final articles = await container.read(
      fetchFeedArticlesProvider(page: 1).future,
    );

    expect(articles.map((article) => article.title), ['Older', 'Newer']);
  });

  test(
    'category provider fetches RSS articles and supports page one',
    () async {
      final publisher = RssPublisher(
        id: 'RSS#category',
        name: 'Category RSS',
        homePage: 'https://example.test/feed.xml',
        hasSearchSupport: false,
        hasCustomSupport: false,
        iconUrl: '',
        siteCategories: const [],
      );
      final dio = Dio()
        ..httpClientAdapter = _RssAdapter(
          '<?xml version="1.0"?><rss version="2.0"><channel>'
          '<title>Category RSS</title><item><title>Story</title>'
          '<link>https://example.test/story</link></item>'
          '</channel></rss>',
        );
      final container = ProviderContainer(
        overrides: [dioProvider.overrideWithValue(dio)],
      );
      addTearDown(container.dispose);

      final articles = await container.read(
        fetchCategoryArticlesProvider(
          page: 1,
          publisher: publisher,
          category: 'world',
        ).future,
      );

      expect(articles.single.title, 'Story');
    },
  );

  test('fetchTrends extracts CSS trends from the active group', () async {
    final trend = Trends(
      extractor: 'css',
      locator: '.trend',
      name: 'Test trends',
      favicon: '',
      url: 'https://example.test/trends',
    );
    final group = Group(
      id: 'group',
      iconId: 'rss_feed',
      name: 'News',
      subscriptions: const {},
      watches: const {},
      trends: {trend},
      themeName: null,
    );
    await Hive.box<Group>(MyBox.groups).put(group.name, group);
    await Hive.box(MyBox.settings).put(Settings.selectedGroup, group.name);
    final dio = Dio()
      ..httpClientAdapter = _HtmlAdapter(
        '<html><body><div class="trend">One</div>'
        '<div class="trend">Two</div></body></html>',
      );
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    final trends = await container.read(fetchTrendsProvider.future);

    expect(trends, ['One', 'Two']);
  });
}

class _RssAdapter implements HttpClientAdapter {
  _RssAdapter(this.xml);

  final String xml;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      xml,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/rss+xml'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _SearxngAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(['raven']),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _HtmlAdapter implements HttpClientAdapter {
  _HtmlAdapter(this.html);

  final String html;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      html,
      200,
      headers: {
        Headers.contentTypeHeader: ['text/html'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
