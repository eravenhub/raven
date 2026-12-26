import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/settings/model/options.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/subscriptions/repository/providers.dart';
import 'package:raven/features/subscriptions/repository/source_refresh.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/hive/hive_adapters.dart';

void main() {
  late Directory tempDirectory;
  late Box<Publisher> publishers;
  late Box<String> publisherSources;
  late Box<Watch> watches;
  late Box<String> watchSources;
  late Box<Trends> trends;
  late Box<dynamic> trendSources;
  late Box<dynamic> sourceRefreshes;
  late Box settings;
  late Box<UserSubscription> subscriptions;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-source-refresh-test',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(UserSubscriptionAdapter());
    publishers = await Hive.openBox<Publisher>(MyBox.publishers);
    publisherSources = await Hive.openBox<String>(MyBox.publisherSources);
    watches = await Hive.openBox<Watch>(MyBox.watches);
    watchSources = await Hive.openBox<String>(MyBox.watchSources);
    trends = await Hive.openBox<Trends>(MyBox.trends);
    trendSources = await Hive.openBox<dynamic>(MyBox.trendSources);
    sourceRefreshes = await Hive.openBox<dynamic>(MyBox.sourceRefreshes);
    settings = await Hive.openBox(MyBox.settings);
    subscriptions = await Hive.openBox<UserSubscription>(
      MyBox.userSubscriptions,
    );
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await publishers.clear();
    await publisherSources.clear();
    await watches.clear();
    await watchSources.clear();
    await trends.clear();
    await trendSources.clear();
    await sourceRefreshes.clear();
    await settings.clear();
    await subscriptions.clear();
  });

  test(
    'publisher, watch, and trend source URLs are refreshed from saved URLs',
    () async {
      final sourceFile = File('${tempDirectory.path}/publisher.json');
      await sourceFile.writeAsString(
        jsonEncode(_publisherDefinition('Before')),
      );
      final sourceUrl = sourceFile.uri.toString();
      final watchFile = File('${tempDirectory.path}/watch.json');
      await watchFile.writeAsString(
        jsonEncode(_watchDefinition('Watch Before')),
      );
      final watchUrl = watchFile.uri.toString();
      final trendFile = File('${tempDirectory.path}/trend.json');
      await trendFile.writeAsString(
        jsonEncode(_trendDefinition('Trend Before')),
      );
      final trendUrl = trendFile.uri.toString();
      final notifications = _FakeSourceRefreshNotifications();
      final container = ProviderContainer(
        overrides: [
          sourceRefreshNotificationsProvider.overrideWithValue(notifications),
        ],
      );
      addTearDown(container.dispose);

      await container.read(savePublisherProvider(url: sourceUrl).future);
      expect(publisherSources.values, [sourceUrl]);
      await container.read(downloadWatchProvider(url: watchUrl).future);
      expect(watchSources.values, [watchUrl]);
      await container.read(downloadTrendProvider(url: trendUrl).future);
      expect(trendSources.keys, [trendUrl]);

      await sourceFile.writeAsString(jsonEncode(_publisherDefinition('After')));
      await watchFile.writeAsString(
        jsonEncode(_watchDefinition('Watch After')),
      );
      await trendFile.writeAsString(
        jsonEncode(_trendDefinition('Trend After')),
      );
      final result = await container.refresh(sourceRefreshProvider.future);

      expect(result.total, 3);
      expect(result.updated, 3);
      expect(result.failed, 0);
      expect(publishers.values.single.name, 'After');
      expect(watches.values.single.name, 'Watch After');
      expect(trends.values.single.name, 'Trend After');
      expect(notifications.progress, [0, 1, 2, 3]);
      expect(notifications.completionResults, hasLength(1));
      expect(
        sourceRefreshes.get(sourceRefreshStatusKey('publisher', sourceUrl)),
        isA<Map>(),
      );
      expect(
        sourceRefreshes.get(sourceRefreshStatusKey('watch', watchUrl)),
        isA<Map>(),
      );
      expect(
        sourceRefreshes.get(sourceRefreshStatusKey('trend', trendUrl)),
        isA<Map>(),
      );
      final aggregate = readAggregateSourceRefreshStatus();
      expect(aggregate?.status, 'completed');
      expect(aggregate?.updated, 3);
    },
  );

  test('publisher update mode defaults to on app launch', () {
    expect(
      Settings().get(Settings.publisherUpdateMode),
      PublisherUpdateMode.onLaunch.name,
    );
  });

  test('refresh returns zero when no saved sources exist', () async {
    final notifications = _FakeSourceRefreshNotifications();
    final container = ProviderContainer(
      overrides: [
        sourceRefreshNotificationsProvider.overrideWithValue(notifications),
      ],
    );
    addTearDown(container.dispose);

    final result = await container.read(sourceRefreshProvider.future);

    expect(result.total, 0);
    expect(result.updated, 0);
    expect(result.failed, 0);
    expect(notifications.progress, isEmpty);
  });

  test('refresh reports failed sources and completion', () async {
    final publisherFile = File('${tempDirectory.path}/broken-publisher.json');
    await publisherFile.writeAsString('{');
    final sourceUrl = publisherFile.uri.toString();
    await publishers.put(
      'broken',
      Publisher(
        id: 'broken',
        name: 'Broken',
        homePage: '',
        hasSearchSupport: false,
        hasCustomSupport: false,
        iconUrl: '',
        siteCategories: const [],
      ),
    );
    await publisherSources.put('broken', sourceUrl);
    final notifications = _FakeSourceRefreshNotifications();
    final container = ProviderContainer(
      overrides: [
        sourceRefreshNotificationsProvider.overrideWithValue(notifications),
      ],
    );
    addTearDown(container.dispose);

    final result = await container.read(sourceRefreshProvider.future);

    expect(result.total, 1);
    expect(result.updated, 0);
    expect(result.failed, 1);
    expect(notifications.progress, [0, 1]);
    expect(notifications.completionResults, [result]);
    final status = readSourceRefreshStatus('publisher', sourceUrl);
    expect(status?.status, 'failed');
    expect(status?.error, isNotEmpty);
  });

  test(
    'savePublisher detects local RSS XML and persists subscription',
    () async {
      final rssFile = File('${tempDirectory.path}/local-rss.xml');
      await rssFile.writeAsString(
        '<?xml version="1.0"?>'
        '<rss version="2.0"><channel><title>Local RSS</title>'
        '<link>https://example.test</link><description>Feed</description>'
        '</channel></rss>',
      );
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final publisher = await container.read(
        savePublisherProvider(url: rssFile.uri.toString()).future,
      );

      expect(publisher.name, 'Local RSS');
      expect(publishers.values, contains(publisher));
    },
  );

  test(
    'saveRavenPublisher imports local JSON and replaces stale publisher',
    () async {
      final sourceFile = File('${tempDirectory.path}/local-raven.json');
      await sourceFile.writeAsString(jsonEncode(_publisherDefinition('Local')));
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final publisher = await container.read(
        saveRavenPublisherProvider(url: sourceFile.uri.toString()).future,
      );

      expect(publisher.name, 'Local');
      expect(publisherSources.get(publisher.id), sourceFile.uri.toString());
    },
  );
}

Map<String, dynamic> _watchDefinition(String name) => {
  'id': 'watch-id',
  'name': name,
  'description': 'Example watch',
  'homepage': 'https://example.test',
  'category': 'test',
  'url': 'https://example.test/watch',
  'thumbnail': '',
  'options': <Map<String, dynamic>>[],
};

Map<String, dynamic> _trendDefinition(String name) => {
  'name': name,
  'url': 'https://example.test/trends',
  'extractor': 'html',
  'favicon': '',
  'locator': '.trend',
  'headers': null,
};

Map<String, dynamic> _publisherDefinition(String name) {
  final sourceArticle = {
    'extractor': '',
    'locators': {
      'container': '',
      'title': '',
      'excerpt': '',
      'author': '',
      'thumbnail': '',
      'url': '',
      'time': '',
      'tags': <String>[],
      'category': '',
      'content': <String>[],
    },
    'timezone': '',
    'date-format': '',
    'modifications': <Map<String, dynamic>>[],
  };
  return {
    'name': name,
    'home-page': 'https://example.test',
    'icon-url': '',
    'category': <String>[],
    'categories': {
      'url': '',
      'extractor': '',
      'locator': <String>[],
      'include': <String, String>{},
      'exclude': <String>[],
    },
    'category-url': '',
    'supports-custom-category': false,
    'category-articles': sourceArticle,
    'search-url': '',
    'search-articles': sourceArticle,
    'article': sourceArticle,
    'headers': <String, dynamic>{},
    'ads': <String>[],
  };
}

class _FakeSourceRefreshNotifications implements SourceRefreshNotifications {
  final progress = <int>[];
  final completionResults = <SourceRefreshResult>[];

  @override
  Future<void> showProgress({
    required int completed,
    required int total,
  }) async {
    progress.add(completed);
  }

  @override
  Future<void> showCompleted(SourceRefreshResult result) async {
    completionResults.add(result);
  }
}
