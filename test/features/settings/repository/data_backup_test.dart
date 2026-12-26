import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/feed/model/saved_article.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/settings/repository/data_backup.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/hive/hive_adapters.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp('raven-backup-test');
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(HiveArticleAdapter());
    Hive.registerAdapter(UserSubscriptionAdapter());
    Hive.registerAdapter(UserWatchAdapter());
    Hive.registerAdapter(GroupAdapter());
    await Hive.openBox<Publisher>(MyBox.publishers);
    await Hive.openBox<String>(MyBox.publisherSources);
    await Hive.openBox<HiveArticle>(MyBox.savedArticles);
    await Hive.openBox<HiveArticle>(MyBox.bookmarkedArticles);
    await Hive.openBox<UserSubscription>(MyBox.userSubscriptions);
    await Hive.openBox<Group>(MyBox.groups);
    await Hive.openBox<Watch>(MyBox.watches);
    await Hive.openBox<String>(MyBox.watchSources);
    await Hive.openBox<UserWatch>(MyBox.userWatches);
    await Hive.openBox<Trends>(MyBox.trends);
    await Hive.openBox<dynamic>(MyBox.trendSources);
    await Hive.openBox<dynamic>(MyBox.settings);
    await Hive.openBox<String>(MyBox.searchHistory);
    await Hive.openBox<String>(MyBox.bannedWords);
    await Hive.openBox<String>(MyBox.blockedWords);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  Future<void> clearBoxes() async {
    await Hive.box<Publisher>(MyBox.publishers).clear();
    await Hive.box<String>(MyBox.publisherSources).clear();
    await Hive.box<HiveArticle>(MyBox.savedArticles).clear();
    await Hive.box<HiveArticle>(MyBox.bookmarkedArticles).clear();
    await Hive.box<UserSubscription>(MyBox.userSubscriptions).clear();
    await Hive.box<Group>(MyBox.groups).clear();
    await Hive.box<Watch>(MyBox.watches).clear();
    await Hive.box<String>(MyBox.watchSources).clear();
    await Hive.box<UserWatch>(MyBox.userWatches).clear();
    await Hive.box<Trends>(MyBox.trends).clear();
    await Hive.box<dynamic>(MyBox.trendSources).clear();
    await Hive.box<dynamic>(MyBox.settings).clear();
    await Hive.box<String>(MyBox.searchHistory).clear();
    await Hive.box<String>(MyBox.bannedWords).clear();
    await Hive.box<String>(MyBox.blockedWords).clear();
  }

  setUp(() async {
    await clearBoxes();
    await Hive.box<dynamic>(MyBox.settings).put('temp-dir', 'local-path');
  });

  test(
    'round-trips persistent data and omits the machine-specific path',
    () async {
      final publisher = Publisher(
        id: 'publisher',
        name: 'Publisher',
        homePage: 'https://example.com',
        hasSearchSupport: false,
        hasCustomSupport: false,
        iconUrl: '',
        siteCategories: const [],
      );
      final article = Article(
        publisher: publisher,
        name: 'article',
        title: 'Title',
        content: 'Content',
        excerpt: 'Excerpt',
        author: 'Author',
        url: 'https://example.com/article',
        thumbnail: '',
        category: 'news',
        tags: ['world'],
        publishedAt: null,
        publishedAtString: '',
      );
      final savedArticle = HiveArticle(
        article: article,
        time: DateTime.utc(2026, 1, 2),
        tags: {'favorite'},
        internalTags: {'read'},
        isFull: true,
      );
      final watch = Watch(
        id: 'watch',
        name: 'Watch',
        url: 'https://example.com',
      );
      final userWatch = UserWatch(
        watch: watch,
        url: 'https://example.com/item',
        lastChecked: DateTime.utc(2026, 1, 3),
        sourceWatchKey: 'source',
      );
      final trend = Trends(
        extractor: 'css',
        locator: '.trend',
        name: 'Trend',
        favicon: '',
        url: 'https://example.com/trends',
      );
      final subscription = UserSubscription(
        publisherId: publisher.id,
        category: {'category': 'world'},
      );

      await Hive.box<Publisher>(MyBox.publishers).put(publisher.id, publisher);
      await Hive.box<String>(
        MyBox.publisherSources,
      ).put(publisher.id, 'https://example.com/source.json');
      await Hive.box<HiveArticle>(
        MyBox.savedArticles,
      ).put(article.url, savedArticle);
      await Hive.box<HiveArticle>(
        MyBox.bookmarkedArticles,
      ).put(article.url, savedArticle);
      await Hive.box<UserSubscription>(
        MyBox.userSubscriptions,
      ).put('subscription', subscription);
      await Hive.box<Group>(MyBox.groups).put(
        'News',
        Group(
          id: 'group-id',
          name: 'News',
          iconId: 'rss_feed',
          subscriptions: {subscription},
          watches: {userWatch},
          trends: {trend},
          themeName: 'Raven',
        ),
      );
      await Hive.box<Watch>(MyBox.watches).put('watch-key', watch);
      await Hive.box<String>(
        MyBox.watchSources,
      ).put('watch-key', 'https://example.com/watch.json');
      await Hive.box<UserWatch>(
        MyBox.userWatches,
      ).put(userWatch.storageKey, userWatch);
      await Hive.box<Trends>(MyBox.trends).put('trend-key', trend);
      await Hive.box<dynamic>(MyBox.trendSources).put('trend-source', 7);
      await Hive.box<dynamic>(MyBox.settings).put(Settings.theme, 'Sepia');
      await Hive.box<dynamic>(
        MyBox.settings,
      ).put(Settings.trendProviders, [trend]);
      await Hive.box<String>(MyBox.searchHistory).put('0', 'search');
      await Hive.box<String>(MyBox.bannedWords).put('0', 'blocked');
      await Hive.box<String>(MyBox.blockedWords).put('0', 'spam');

      final encoded = await DataBackup.create();
      final json = jsonDecode(encoded) as Map<String, dynamic>;
      expect(
        (json['boxes'] as Map<String, dynamic>)[MyBox.settings],
        isNot(contains(containsPair('key', 'temp-dir'))),
      );

      final decoded = DataBackup.parse(encoded);
      await clearBoxes();
      await Hive.box<dynamic>(MyBox.settings).put('temp-dir', 'local-path');
      await DataBackup.restore(decoded);

      expect(
        Hive.box<Publisher>(MyBox.publishers).get('publisher')?.name,
        'Publisher',
      );
      expect(
        Hive.box<HiveArticle>(
          MyBox.savedArticles,
        ).get(article.url)?.article.title,
        'Title',
      );
      expect(
        Hive.box<Group>(MyBox.groups).get('News')?.watches.first.storageKey,
        userWatch.storageKey,
      );
      expect(Hive.box<Trends>(MyBox.trends).get('trend-key')?.name, 'Trend');
      expect(
        (Hive.box<dynamic>(MyBox.settings).get(Settings.trendProviders)
                as List<Trends>)
            .single
            .name,
        'Trend',
      );
      expect(Hive.box<dynamic>(MyBox.settings).get('temp-dir'), 'local-path');
      expect(Hive.box<dynamic>(MyBox.settings).get(Settings.theme), 'Sepia');
      expect(Hive.box<String>(MyBox.searchHistory).get('0'), 'search');
      expect(Hive.box<String>(MyBox.bannedWords).get('0'), 'blocked');
      expect(Hive.box<String>(MyBox.blockedWords).get('0'), 'spam');
    },
  );

  test(
    'rejects an unsupported backup version without changing app data',
    () async {
      await Hive.box<String>(MyBox.searchHistory).put('0', 'keep me');
      final backup =
          jsonDecode(await DataBackup.create()) as Map<String, dynamic>;
      backup['version'] = 2;

      expect(
        () => DataBackup.parse(jsonEncode(backup)),
        throwsA(isA<FormatException>()),
      );
      expect(Hive.box<String>(MyBox.searchHistory).get('0'), 'keep me');
    },
  );

  test(
    'includes local source files and rejects backups missing their content',
    () async {
      final source = File('${tempDirectory.path}/publisher.json');
      await source.writeAsString('{"name":"Publisher"}');
      final uri = source.uri.toString();
      await Hive.box<Group>(MyBox.groups).put(
        'Default',
        Group(
          name: 'Default',
          iconId: 'rss_feed',
          subscriptions: const {},
          watches: const {},
          trends: const {},
          themeName: null,
        ),
      );
      await Hive.box<String>(MyBox.publisherSources).put('publisher', uri);

      final backup =
          jsonDecode(await DataBackup.create()) as Map<String, dynamic>;
      final parsed = DataBackup.parse(jsonEncode(backup));

      expect(parsed.localFiles[uri]?.bytes, source.readAsBytesSync());
      expect(parsed.boxes[MyBox.publisherSources]!['publisher'], uri);

      backup['localFiles'] = <String, Object?>{};
      expect(
        () => DataBackup.parse(jsonEncode(backup)),
        throwsA(isA<FormatException>()),
      );
    },
  );
}
