import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:raven/features/settings/model/options.dart';
import 'package:raven/features/settings/model/settings.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-settings-test',
    );
    Hive.init(tempDirectory.path);
    await Hive.openBox('settings');
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await Hive.box('settings').clear();
  });

  test('settings defaults cover preferences and types', () {
    final settings = Settings();
    final defaults = settings.defaultOptions();

    expect(defaults[Settings.theme], 'Material You');
    expect(defaults[Settings.appearanceMode], AppearanceMode.system);
    expect(defaults[Settings.fontFamily], AppFont.system);
    expect(defaults[Settings.fontSize], FontSize.normal);
    expect(defaults[Settings.cacheExpiry], CacheExpiry.m5);
    expect(
      defaults[Settings.publisherUpdateMode],
      PublisherUpdateMode.onLaunch,
    );
    expect(defaults[Settings.keepSearchHistory], isTrue);
    expect(defaults[Settings.showImages], isTrue);
  });

  test('settings put and get preserve values', () {
    final settings = Settings();

    settings.put(Settings.theme, 'Sepia');
    settings.put(Settings.keepSearchHistory, false);

    expect(settings.get(Settings.theme), 'Sepia');
    expect(settings.get(Settings.keepSearchHistory), isFalse);
  });

  test('options expose all known setting types', () {
    final types = Settings().options();

    expect(types[Settings.theme], String);
    expect(types[Settings.appearanceMode], AppearanceMode);
    expect(types[Settings.fontSize], FontSize);
    expect(types[Settings.bannedWords], List<String>);
  });
}
