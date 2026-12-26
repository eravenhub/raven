import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/hive/boxes.dart';

void main() {
  late Directory tempDirectory;
  late Box<String> logs;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp('raven-log-test');
    Hive.init(tempDirectory.path);
    logs = await Hive.openBox<String>(MyBox.logs);
  });

  tearDownAll(() async {
    await logs.close();
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await AppLogger.clear();
    await AppLogger.flush();
  });

  test('redacts query values and sensitive header values', () async {
    AppLogger.info(
      'GET https://example.test/path?token=private&category=secret '
      'Authorization: Bearer private',
      source: 'test',
    );
    await AppLogger.flush();

    final entry = AppLogEntry.fromJson(logs.values.single);
    expect(entry.message, isNot(contains('private')));
    expect(entry.message, isNot(contains('secret')));
    expect(entry.message, contains('token=[REDACTED]'));
  });

  test('evicts oldest entries when stored data exceeds five MiB', () async {
    final message = List.filled(900 * 1024, 'x').join();
    for (var index = 0; index < 6; index++) {
      AppLogger.info('$index$message', source: 'size-test');
    }
    await AppLogger.flush();

    final storedBytes = logs.values.fold<int>(
      0,
      (total, value) => total + utf8.encode(value).length,
    );
    final entries = logs.values.map(AppLogEntry.fromJson).toList();
    expect(storedBytes, lessThanOrEqualTo(AppLogger.maxStoredBytes));
    expect(entries.any((entry) => entry.message.startsWith('0')), isFalse);
    expect(entries.last.message, startsWith('5'));
  });

  test('clear removes persisted entries', () async {
    AppLogger.info('temporary entry', source: 'test');
    await AppLogger.flush();

    await AppLogger.clear();

    expect(logs.isEmpty, isTrue);
  });

  test('filtered clear removes only entries from that source', () async {
    AppLogger.info('application entry', source: 'app');
    AppLogger.info('network entry', source: 'network');
    await AppLogger.flush();

    await AppLogger.clear(source: 'network');

    final entries = logs.values.map(AppLogEntry.fromJson).toList();
    expect(entries, hasLength(1));
    expect(entries.single.source, 'app');
  });
}
