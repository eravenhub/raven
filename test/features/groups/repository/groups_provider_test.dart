import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/hive/hive_adapters.dart';

void main() {
  late Directory tempDirectory;
  late Box<Group> groups;
  late Box settings;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-groups-provider-test',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(GroupAdapter());
    Hive.registerAdapter(UserSubscriptionAdapter());
    Hive.registerAdapter(UserWatchAdapter());
    groups = await Hive.openBox<Group>(MyBox.groups);
    settings = await Hive.openBox(MyBox.settings);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await groups.clear();
    await settings.clear();
  });

  test('groups notifier saves, refreshes, renames, and deletes', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(groupsNotifierProvider.notifier);

    await notifier.saveGroup(_group('News'));
    expect(container.read(groupsNotifierProvider).single.name, 'News');

    await notifier.renameGroup(
      'News',
      _group('World', id: 'id-News'),
    );
    expect(container.read(groupsNotifierProvider).single.name, 'World');
    expect(groups.containsKey('News'), isFalse);

    await notifier.deleteGroup('World');
    expect(container.read(groupsNotifierProvider), isEmpty);
  });

  test('active and default group notifiers track selection', () async {
    final news = _group('News');
    await groups.put(news.name, news);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final active = container.read(activeGroupProvider.notifier);
    active.select(news);
    expect(container.read(activeGroupProvider)?.name, 'News');

    await container.read(defaultGroupNameProvider.notifier).set('News');
    expect(container.read(defaultGroupNameProvider), 'News');
    await container.read(defaultGroupNameProvider.notifier).clear();
    expect(container.read(defaultGroupNameProvider), isNull);
  });

  test('deleting a default group clears or replaces the default', () async {
    await groups.putAll({'News': _group('News'), 'World': _group('World')});
    await settings.put(Settings.defaultGroup, 'News');
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(groupsNotifierProvider.notifier).deleteGroup('News');

    expect(container.read(defaultGroupNameProvider), 'World');
  });

  test('groups notifier adds and removes subscriptions, watches, and trends',
      () async {
    final news = _group('News');
    await groups.put(news.name, news);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(groupsNotifierProvider.notifier);

    final subscription = UserSubscription(
      publisherId: 'publisher',
      category: {'category': 'world'},
    );
    await notifier.addSubscription('News', subscription);
    expect(container.read(groupsNotifierProvider).single.subscriptions, {
      subscription,
    });
    await notifier.removeSubscription('News', subscription);
    expect(
      container.read(groupsNotifierProvider).single.subscriptions,
      isEmpty,
    );

    final watch = UserWatch(
      watch: Watch(id: 'watch', name: 'Watch'),
      url: 'https://example.org/watch',
      lastChecked: DateTime.utc(2026),
    );
    await notifier.addWatch('News', watch);
    await notifier.removeWatch('News', watch);

    final trend = Trends(
      extractor: 'html',
      locator: '.trend',
      name: 'Trend',
      favicon: '',
      url: 'https://example.org/trends',
    );
    await notifier.addTrend('News', trend);
    await notifier.removeTrend('News', trend);
  });
}

Group _group(String name, {String? id}) {
  return Group(
    id: id,
    iconId: 'rss_feed',
    name: name,
    subscriptions: const {},
    watches: const {},
    trends: const {},
    themeName: null,
  );
}
