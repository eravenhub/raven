import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/features/watch/ui/watch_page.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/hive/hive_adapters.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-watch-page-test',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(GroupAdapter());
    Hive.registerAdapter(UserWatchAdapter());
    await Hive.openBox<Watch>(MyBox.watches);
    await Hive.openBox<UserWatch>(MyBox.userWatches);
    await Hive.openBox<Group>(MyBox.groups);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  testWidgets('hides the empty state and keeps the build button', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: WatchPage(
            watch: Watch(id: 'watch-id', name: 'My watch'),
            watchKey: 'watch-key',
          ),
        ),
      ),
    );

    expect(find.text('No watches added'), findsNothing);
    expect(find.text('Build Watch'), findsOneWidget);
  });
}
