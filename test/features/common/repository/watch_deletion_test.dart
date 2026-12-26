import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/hive/hive_adapters.dart';

void main() {
  late Directory tempDirectory;
  late Box<Watch> watches;
  late Box<UserWatch> userWatches;
  late Box<Group> groups;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-watch-deletion-test',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(UserWatchAdapter());
    Hive.registerAdapter(GroupAdapter());
    watches = await Hive.openBox<Watch>(MyBox.watches);
    await Hive.openBox<String>(MyBox.watchSources);
    userWatches = await Hive.openBox<UserWatch>(MyBox.userWatches);
    groups = await Hive.openBox<Group>(MyBox.groups);
    await Hive.openBox(MyBox.settings);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await watches.clear();
    await Hive.box<String>(MyBox.watchSources).clear();
    await userWatches.clear();
    await groups.clear();
  });

  test(
    'deleting a source watch removes its built watches and group entries',
    () async {
      final sourceWatch = Watch(
        id: 'source-id',
        name: 'Source',
        url: 'https://example.org/{id}',
        homepage: 'https://example.org',
      );
      await watches.put('source-key', sourceWatch);
      await Hive.box<String>(
        MyBox.watchSources,
      ).put('source-key', 'https://example.org/watch.json');

      final associated = UserWatch(
        watch: sourceWatch,
        url: 'https://example.org/one',
        lastChecked: DateTime.utc(2026),
        sourceWatchKey: 'source-key',
      );
      final legacyAssociated = UserWatch(
        watch: sourceWatch,
        url: 'https://example.org/two',
        lastChecked: DateTime.utc(2026),
      );
      final unrelated = UserWatch(
        watch: Watch(id: 'other-id', name: 'Other'),
        url: 'https://other.example.org',
        lastChecked: DateTime.utc(2026),
        sourceWatchKey: 'other-source',
      );
      await userWatches.put('associated', associated);
      await userWatches.put('legacy', legacyAssociated);
      await userWatches.put('unrelated', unrelated);
      await groups.put(
        'News',
        Group(
          id: 'news',
          iconId: 'rss_feed',
          name: 'News',
          subscriptions: const {},
          watches: {associated, legacyAssociated, unrelated},
          trends: const {},
          themeName: null,
        ),
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container
          .read(watchesNotifierProvider.notifier)
          .delete(sourceWatch);

      expect(watches.containsKey('source-key'), isFalse);
      expect(
        Hive.box<String>(MyBox.watchSources).containsKey('source-key'),
        isFalse,
      );
      expect(userWatches.keys, ['unrelated']);
      expect(groups.get('News')!.watches, {unrelated});
    },
  );

  test(
    'deleting a source watch retains ambiguous legacy built watches',
    () async {
      final first = Watch(
        id: 'duplicate-id',
        name: 'Duplicate',
        url: 'https://example.org/{id}',
        homepage: 'https://example.org',
      );
      final second = Watch(
        id: 'duplicate-id',
        name: 'Duplicate',
        url: 'https://example.org/{id}',
        homepage: 'https://example.org',
      );
      await watches.put('first-source', first);
      await watches.put('second-source', second);
      final legacy = UserWatch(
        watch: first,
        url: 'https://example.org/one',
        lastChecked: DateTime.utc(2026),
      );
      await userWatches.put('legacy', legacy);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(watchesNotifierProvider.notifier).delete(first);

      expect(watches.containsKey('first-source'), isFalse);
      expect(userWatches.get('legacy'), same(legacy));
    },
  );
}
