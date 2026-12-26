import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/features/watch/repository/watch_interactions.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/hive/hive_adapters.dart';

void main() {
  late Directory tempDirectory;
  late Box<UserWatch> userWatches;
  late Box<UserWatch> builtWatches;
  late Box<Group> groups;
  late Publisher publisher;
  late UserWatch userWatch;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-watch-interactions-test',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(UserWatchAdapter());
    Hive.registerAdapter(GroupAdapter());
    userWatches = await Hive.openBox<UserWatch>(MyBox.watches);
    builtWatches = await Hive.openBox<UserWatch>(MyBox.userWatches);
    groups = await Hive.openBox<Group>(MyBox.groups);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await userWatches.clear();
    await builtWatches.clear();
    await groups.clear();
    publisher = Publisher(
      id: 'publisher-id',
      name: 'Publisher',
      homePage: 'https://example.org',
      hasSearchSupport: false,
      hasCustomSupport: true,
      iconUrl: '',
      siteCategories: const [],
    );
    userWatch = UserWatch(
      watch: Watch(id: 'watch-id', name: 'Breaking'),
      url: 'https://example.org/watch',
      lastChecked: DateTime.utc(2026),
    );
  });

  test('watch helpers add, detect, and remove watches', () async {
    expect(isUserWatching(publisher, userWatch), isFalse);
    upsertWatch(publisher, userWatch);
    expect(isUserWatching(publisher, userWatch), isTrue);
    expect(
      userWatches.get(userWatchKey(publisher, userWatch))!.sourceWatchKey,
      '',
    );

    upsertWatch(publisher, userWatch);
    expect(userWatches.length, 1);

    removeWatch(publisher, userWatch);
    expect(isUserWatching(publisher, userWatch), isFalse);
  });

  test('watch keys combine publisher, watch, and URL', () {
    expect(
      userWatchKey(publisher, userWatch),
      'publisher-idwatch-idhttps://example.org/watch',
    );
  });

  test('source watch keys distinguish watches with empty IDs', () async {
    final firstWatch = UserWatch(
      watch: Watch(name: 'First'),
      url: 'https://example.org/watch',
      lastChecked: DateTime.utc(2026),
      sourceWatchKey: 'first-source',
    );
    final secondWatch = UserWatch(
      watch: Watch(name: 'Second'),
      url: 'https://example.org/watch',
      lastChecked: DateTime.utc(2026),
      sourceWatchKey: 'second-source',
    );

    await userWatches.put(firstWatch.storageKey, firstWatch);
    await userWatches.put(secondWatch.storageKey, secondWatch);

    expect(userWatches.length, 2);
    expect(
      userWatches.get(firstWatch.storageKey)!.sourceWatchKey,
      'first-source',
    );
    expect(
      userWatches.get(secondWatch.storageKey)!.sourceWatchKey,
      'second-source',
    );
  });

  test('deleting a built watch removes it and group membership', () async {
    final source = Watch(
      id: 'watch-id',
      name: 'My watch',
      url: 'https://example.org/{id}',
    );
    final built = UserWatch(
      watch: source,
      url: 'https://example.org/one',
      lastChecked: DateTime.utc(2026),
      sourceWatchKey: 'watch-key',
    );
    await builtWatches.put(built.storageKey, built);
    await groups.put(
      'News',
      Group(
        id: 'news',
        iconId: 'rss_feed',
        name: 'News',
        subscriptions: const {},
        watches: {built},
        trends: const {},
        themeName: null,
      ),
    );

    await deleteBuiltWatch(built);

    expect(builtWatches.containsKey(built.storageKey), isFalse);
    expect(groups.get('News')!.watches, isEmpty);
  });
}
