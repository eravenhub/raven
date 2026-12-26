import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:raven/features/settings/repository/notifiers.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-settings-notifier-test',
    );
    Hive.init(tempDirectory.path);
    await Hive.openBox('settings');
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('settings notifier exposes and replaces the settings model', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(settingsNotifier), isNotNull);
    container.read(settingsNotifier.notifier).selectOption(
      container.read(settingsNotifier),
    );
    expect(container.read(settingsNotifier), isNotNull);
  });
}
