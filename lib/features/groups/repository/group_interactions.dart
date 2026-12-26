import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/settings/repository/themes/_list.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/hive/boxes.dart';

Box<Group> get _groups => Hive.box<Group>(MyBox.groups);

Future<void> saveGroup(Group group) async {
  if (group.name.trim().isEmpty) {
    throw ArgumentError.value(group.name, 'group.name', 'Must not be empty.');
  }
  await _groups.put(group.name, group);
}

Future<void> deleteGroup(String name) async {
  await _groups.delete(name);
}

Future<void> loadGroupData(Group group) async {
  final themeName = group.themeName == null
      ? null
      : canonicalThemeName(group.themeName!, fallback: 'Material You');
  final subscriptions = Hive.box<UserSubscription>(MyBox.userSubscriptions);
  final keyedSubscriptions = <String, UserSubscription>{
    for (final subscription in group.subscriptions)
      '${subscription.publisherId}${subscription.category.values.firstOrNull ?? ''}':
          subscription,
  };

  await subscriptions.putAll(keyedSubscriptions);
  final staleKeys = subscriptions.keys
      .where((key) => !keyedSubscriptions.containsKey(key))
      .toList();
  await subscriptions.deleteAll(staleKeys);
  if (themeName != group.themeName) {
    await _groups.put(
      group.name,
      Group(
        id: group.id,
        iconId: group.iconId,
        name: group.name,
        subscriptions: group.subscriptions,
        watches: group.watches,
        trends: group.trends,
        themeName: themeName,
      ),
    );
  }
  final settings = Hive.box(MyBox.settings);
  await settings.put(Settings.selectedGroup, group.name);
}

Future<void> renameGroup(String currentName, Group group) async {
  _requireGroup(currentName);
  if (currentName != group.name && _groups.containsKey(group.name)) {
    throw StateError('A group named "${group.name}" already exists.');
  }
  if (group.name.trim().isEmpty) {
    throw ArgumentError.value(group.name, 'group.name', 'Must not be empty.');
  }

  await _groups.put(group.name, group);
  if (currentName != group.name) {
    await _groups.delete(currentName);
  }
}

Future<void> addSubscriptionToGroup(
  String groupName,
  UserSubscription subscription,
) async {
  final group = _requireGroup(groupName);
  final subscriptions = {...group.subscriptions};
  if (!subscriptions.any((item) => _sameSubscription(item, subscription))) {
    subscriptions.add(subscription);
  }
  await _replaceGroup(group, subscriptions: subscriptions);
}

Future<void> removeSubscriptionFromGroup(
  String groupName,
  UserSubscription subscription,
) async {
  final group = _requireGroup(groupName);
  final subscriptions = group.subscriptions
      .where((item) => !_sameSubscription(item, subscription))
      .toSet();
  await _replaceGroup(group, subscriptions: subscriptions);
}

Future<void> addWatchToGroup(String groupName, UserWatch watch) async {
  final group = _requireGroup(groupName);
  final watches = {...group.watches};
  if (!watches.any((item) => _sameWatch(item, watch))) {
    watches.add(watch);
  }
  await _replaceGroup(group, watches: watches);
}

Future<void> removeWatchFromGroup(String groupName, UserWatch watch) async {
  final group = _requireGroup(groupName);
  final watches = group.watches
      .where((item) => !_sameWatch(item, watch))
      .toSet();
  await _replaceGroup(group, watches: watches);
}

Future<void> addTrendToGroup(String groupName, Trends trend) async {
  final group = _requireGroup(groupName);
  final trends = {...group.trends}..add(trend);
  await _replaceGroup(group, trends: trends);
}

Future<void> removeTrendFromGroup(String groupName, Trends trend) async {
  final group = _requireGroup(groupName);
  final trends = {...group.trends}..remove(trend);
  await _replaceGroup(group, trends: trends);
}

Group _requireGroup(String name) {
  final group = _groups.get(name);
  if (group == null) {
    throw StateError('Group "$name" does not exist.');
  }
  return group;
}

Future<void> _replaceGroup(
  Group group, {
  Set<UserSubscription>? subscriptions,
  Set<UserWatch>? watches,
  Set<Trends>? trends,
}) async {
  await _groups.put(
    group.name,
    Group(
      id: group.id,
      iconId: group.iconId,
      name: group.name,
      subscriptions: subscriptions ?? group.subscriptions,
      watches: watches ?? group.watches,
      trends: trends ?? group.trends,
      themeName: group.themeName,
    ),
  );
}

bool _sameSubscription(UserSubscription left, UserSubscription right) {
  if (left.publisherId != right.publisherId ||
      left.category.length != right.category.length) {
    return false;
  }
  return left.category.entries.every(
    (entry) => right.category[entry.key] == entry.value,
  );
}

bool _sameWatch(UserWatch left, UserWatch right) {
  return left.watch.id == right.watch.id && left.url == right.url;
}
