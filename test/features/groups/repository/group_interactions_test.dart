import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/groups/repository/group_interactions.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/hive/hive_adapters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDirectory;
  late Box<Group> groups;
  late Box settings;
  late Box<UserSubscription> subscriptions;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-group-interactions-test',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(UserSubscriptionAdapter());
    Hive.registerAdapter(GroupAdapter());
    groups = await Hive.openBox<Group>(MyBox.groups);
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
    await groups.clear();
    await settings.clear();
    await subscriptions.clear();
  });

  test('saveGroup persists a named group and rejects blank names', () async {
    final group = _group('News');

    await saveGroup(group);

    expect(groups.get('News')?.id, group.id);
    await expectLater(saveGroup(_group('  ')), throwsArgumentError);
  });

  test('global theme defaults to Material You', () {
    expect(Settings().defaultOptions()[Settings.theme], 'Material You');
  });

  test('renaming a group moves it to the new key', () async {
    await saveGroup(_group('Old name'));

    await renameGroup('Old name', _group('New name'));

    expect(groups.containsKey('Old name'), isFalse);
    expect(groups.get('New name')?.name, 'New name');
  });

  test('renaming rejects missing and duplicate groups', () async {
    await saveGroup(_group('Existing'));
    await saveGroup(_group('Another'));

    await expectLater(
      renameGroup('Missing', _group('Renamed')),
      throwsStateError,
    );
    await expectLater(
      renameGroup('Existing', _group('Another')),
      throwsStateError,
    );
  });

  test(
    'subscription changes are idempotent and compare category contents',
    () async {
      await saveGroup(_group('News'));
      final subscription = UserSubscription(
        publisherId: 'publisher',
        category: {'category': 'world'},
      );
      final equivalentSubscription = UserSubscription(
        publisherId: 'publisher',
        category: {'category': 'world'},
      );

      await addSubscriptionToGroup('News', subscription);
      await addSubscriptionToGroup('News', equivalentSubscription);

      expect(groups.get('News')!.subscriptions, hasLength(1));
      await removeSubscriptionFromGroup('News', equivalentSubscription);
      expect(groups.get('News')!.subscriptions, isEmpty);
    },
  );

  test('deleting a group removes its persisted entry', () async {
    await saveGroup(_group('News'));

    await deleteGroup('News');

    expect(groups.containsKey('News'), isFalse);
  });

  test('loading a group migrates a removed theme to Raven', () async {
    final group = _group('News', themeName: 'Catppuccin Macchiato');
    await settings.put(Settings.theme, 'Nord');
    await saveGroup(group);

    await loadGroupData(group);

    expect(groups.get(group.name)?.themeName, 'Raven');
    expect(settings.get(Settings.theme), 'Nord');
  });

  test(
    'loading a group without an override preserves the global theme',
    () async {
      final group = _group('News', themeName: null);
      await settings.put(Settings.theme, 'Sepia');
      await saveGroup(group);

      await loadGroupData(group);

      expect(groups.get(group.name)?.themeName, isNull);
      expect(settings.get(Settings.theme), 'Sepia');
      expect(settings.get(Settings.selectedGroup), 'News');
    },
  );
}

Group _group(
  String name, {
  Set<UserSubscription> subscriptions = const {},
  String? themeName = 'Light',
}) {
  return Group(
    id: 'id-$name',
    iconId: 'rss_feed',
    name: name,
    subscriptions: subscriptions,
    watches: {},
    trends: {},
    themeName: themeName,
  );
}
