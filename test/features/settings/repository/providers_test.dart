import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:raven/features/settings/repository/providers.dart';

void main() {
  late Directory tempDirectory;
  late Box<String> items;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-blocked-words-test',
    );
    Hive.init(tempDirectory.path);
    items = await Hive.openBox<String>('items_box');
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await items.clear();
  });

  test('blocked words notifier adds, deletes, and clears items', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(blockedWordsProvider.notifier);

    await notifier.addItem('spam');
    await notifier.addItem('ads');
    expect(container.read(blockedWordsProvider), ['spam', 'ads']);

    await notifier.deleteItem(0);
    expect(container.read(blockedWordsProvider), ['ads']);

    await notifier.addItem('clickbait');
    await notifier.deleteMultipleItems([0, 1]);
    expect(container.read(blockedWordsProvider), isEmpty);

    await notifier.addItem('temporary');
    await notifier.clearAll();
    expect(container.read(blockedWordsProvider), isEmpty);
  });
}
