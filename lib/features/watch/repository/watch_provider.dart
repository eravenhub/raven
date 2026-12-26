import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/klaws.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/hive/boxes.dart';

final userWatchProvider = FutureProvider.autoDispose.family<Items?, UserWatch>((
  ref,
  userWatch,
) async {
  final watches = Hive.box<Watch>(MyBox.watches);
  final matches = userWatch.sourceWatchKey.isNotEmpty
      ? [watches.get(userWatch.sourceWatchKey)].whereType<Watch>().toList()
      : watches.values
            .where(
              (watch) =>
                  watch.id == userWatch.watch.id &&
                  watch.url == userWatch.watch.url,
            )
            .toList();
  if (matches.length != 1) {
    throw StateError(
      'Could not uniquely resolve source watch for "${userWatch.watch.name}"',
    );
  }
  return extractWatchContent(
    matches.single,
    userWatch.url,
    ref.read(dioProvider),
  );
});

final Provider<Iterable<Watch>> watchesProvider = Provider(
  isAutoDispose: true,
  (_) {
    return Hive.box<Watch>(MyBox.watches).values;
  },
);
