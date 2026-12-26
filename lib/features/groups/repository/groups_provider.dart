import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/groups/repository/group_interactions.dart'
    as interactions;
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/hive/boxes.dart';

final groupsNotifierProvider = NotifierProvider<GroupsNotifier, List<Group>>(
  GroupsNotifier.new,
);

final activeGroupProvider = NotifierProvider<ActiveGroupNotifier, Group?>(
  ActiveGroupNotifier.new,
);

final defaultGroupNameProvider =
    NotifierProvider<DefaultGroupNameNotifier, String?>(
      DefaultGroupNameNotifier.new,
    );

class ActiveGroupNotifier extends Notifier<Group?> {
  @override
  Group? build() {
    final selectedGroupName = Hive.box(
      MyBox.settings,
    ).get(Settings.selectedGroup);
    if (selectedGroupName is! String) return null;
    return Hive.box<Group>(MyBox.groups).get(selectedGroupName);
  }

  void select(Group group) {
    state = group;
  }
}

class DefaultGroupNameNotifier extends Notifier<String?> {
  @override
  String? build() => Settings().get(Settings.defaultGroup) as String?;

  Future<void> set(String groupName) async {
    await Hive.box(MyBox.settings).put(Settings.defaultGroup, groupName);
    state = groupName;
  }

  Future<void> clear() async {
    await Hive.box(MyBox.settings).delete(Settings.defaultGroup);
    state = null;
  }
}

class GroupsNotifier extends Notifier<List<Group>> {
  @override
  List<Group> build() {
    return Hive.box<Group>(MyBox.groups).values.toList();
  }

  void refresh() {
    state = Hive.box<Group>(MyBox.groups).values.toList();
  }

  Future<void> saveGroup(Group group) async {
    await interactions.saveGroup(group);
    refresh();
  }

  Future<void> deleteGroup(String name) async {
    final wasDefault = ref.read(defaultGroupNameProvider) == name;
    await interactions.deleteGroup(name);
    refresh();
    if (wasDefault) {
      final fallbackGroup = state.firstOrNull;
      if (fallbackGroup == null) {
        await ref.read(defaultGroupNameProvider.notifier).clear();
      } else {
        await setDefaultGroup(fallbackGroup);
      }
    }
  }

  Future<void> renameGroup(String currentName, Group group) async {
    final wasDefault = ref.read(defaultGroupNameProvider) == currentName;
    final wasActive = ref.read(activeGroupProvider)?.id == group.id;
    await interactions.renameGroup(currentName, group);
    refresh();
    if (wasActive) {
      ref.read(activeGroupProvider.notifier).select(group);
    }
    if (wasDefault) {
      await setDefaultGroup(group);
    }
  }

  Future<void> loadGroup(Group group) async {
    await interactions.loadGroupData(group);
    refresh();
    final loadedGroup = state.firstWhere(
      (savedGroup) => savedGroup.id == group.id,
      orElse: () => group,
    );
    ref.read(activeGroupProvider.notifier).select(loadedGroup);
  }

  Future<void> setDefaultGroup(Group group) async {
    if (!state.any((savedGroup) => savedGroup.name == group.name)) {
      throw StateError('Group "${group.name}" does not exist.');
    }
    await ref.read(defaultGroupNameProvider.notifier).set(group.name);
  }

  Future<void> addSubscription(
    String groupName,
    UserSubscription subscription,
  ) async {
    await interactions.addSubscriptionToGroup(groupName, subscription);
    refresh();
  }

  Future<void> removeSubscription(
    String groupName,
    UserSubscription subscription,
  ) async {
    await interactions.removeSubscriptionFromGroup(groupName, subscription);
    refresh();
  }

  Future<void> addWatch(String groupName, UserWatch watch) async {
    await interactions.addWatchToGroup(groupName, watch);
    refresh();
  }

  Future<void> removeWatch(String groupName, UserWatch watch) async {
    await interactions.removeWatchFromGroup(groupName, watch);
    refresh();
  }

  Future<void> addTrend(String groupName, Trends trend) async {
    await interactions.addTrendToGroup(groupName, trend);
    refresh();
  }

  Future<void> removeTrend(String groupName, Trends trend) async {
    await interactions.removeTrendFromGroup(groupName, trend);
    refresh();
  }
}
