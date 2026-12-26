import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/translation/repository/factory.dart';
import 'package:raven/features/translation/repository/libretranslate.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-translator-factory-test',
    );
    Hive.init(tempDirectory.path);
    final settings = await Hive.openBox('settings');
    await settings.put('temp-dir', tempDirectory.path);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('translator factory creates LibreTranslate for configured instance', () {
    final translator = getTranslator(
      Settings(),
      instanceUrl: 'https://translate.example.org',
    );

    expect(translator, isA<LibreTranslate>());
  });
}
