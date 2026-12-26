import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/hive/boxes.dart';

String userWatchKey(Publisher publisher, UserWatch userWatch) {
  return publisher.id + userWatch.watch.id + userWatch.url;
}

void upsertWatch(Publisher publisher, UserWatch userWatch) {
  var key = userWatchKey(publisher, userWatch);
  if (Hive.box<UserWatch>(MyBox.watches).containsKey(key)) {
    return;
  }
  Hive.box<UserWatch>(MyBox.watches).put(key, userWatch);
}

bool isUserWatching(Publisher publisher, UserWatch userWatch) {
  var key = userWatchKey(publisher, userWatch);
  return Hive.box<UserWatch>(MyBox.watches).containsKey(key);
}

void removeWatch(Publisher publisher, UserWatch userWatch) {
  var key = userWatchKey(publisher, userWatch);
  if (Hive.box<UserWatch>(MyBox.watches).containsKey(key)) {
    Hive.box<UserWatch>(MyBox.watches).delete(key);
  }
}

Future<void> deleteBuiltWatch(UserWatch userWatch) async {
  await Hive.box<UserWatch>(MyBox.userWatches).delete(userWatch.storageKey);

  final groups = Hive.box<Group>(MyBox.groups);
  for (final groupKey in groups.keys.toList()) {
    final group = groups.get(groupKey);
    if (group == null) continue;
    final remainingWatches = group.watches
        .where((watch) => !_sameWatch(watch, userWatch))
        .toSet();
    if (remainingWatches.length != group.watches.length) {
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
}

bool _sameWatch(UserWatch left, UserWatch right) {
  if (left.watch.id != right.watch.id || left.url != right.url) {
    return false;
  }
  if (left.sourceWatchKey.isNotEmpty && right.sourceWatchKey.isNotEmpty) {
    return left.sourceWatchKey == right.sourceWatchKey;
  }
  return true;
}
