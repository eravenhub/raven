import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:raven/hive/boxes.dart';

enum AppLogLevel {
  debug(500),
  info(800),
  warning(900),
  error(1000);

  const AppLogLevel(this.developerLevel);

  final int developerLevel;
}

@immutable
class AppLogEntry {
  const AppLogEntry({
    required this.timestamp,
    required this.level,
    required this.source,
    required this.message,
    this.error,
    this.stackTrace,
  });

  final DateTime timestamp;
  final AppLogLevel level;
  final String source;
  final String message;
  final String? error;
  final String? stackTrace;

  factory AppLogEntry.fromJson(String value) {
    final json = jsonDecode(value) as Map<String, dynamic>;
    return AppLogEntry(
      timestamp: DateTime.parse(json['timestamp'] as String),
      level: AppLogLevel.values.byName(json['level'] as String),
      source: json['source'] as String,
      message: json['message'] as String,
      error: json['error'] as String?,
      stackTrace: json['stackTrace'] as String?,
    );
  }

  String toJson() => jsonEncode({
    'timestamp': timestamp.toIso8601String(),
    'level': level.name,
    'source': source,
    'message': message,
    if (error != null) 'error': error,
    if (stackTrace != null) 'stackTrace': stackTrace,
  });
}

abstract final class AppLogger {
  static const maxStoredBytes = 5 * 1024 * 1024;
  static Future<void> _writeQueue = Future<void>.value();
  static int? _storedBytes;

  static void debug(String message, {String source = 'app'}) =>
      log(AppLogLevel.debug, message, source: source);

  static void info(String message, {String source = 'app'}) =>
      log(AppLogLevel.info, message, source: source);

  static void warning(
    String message, {
    String source = 'app',
    Object? error,
    StackTrace? stackTrace,
  }) => log(
    AppLogLevel.warning,
    message,
    source: source,
    error: error,
    stackTrace: stackTrace,
  );

  static void error(
    String message, {
    String source = 'app',
    Object? error,
    StackTrace? stackTrace,
  }) => log(
    AppLogLevel.error,
    message,
    source: source,
    error: error,
    stackTrace: stackTrace,
  );

  static void log(
    AppLogLevel level,
    String message, {
    String source = 'app',
    Object? error,
    StackTrace? stackTrace,
  }) {
    final safeMessage = _redact(message);
    final safeError = error == null ? null : _redact(error.toString());
    final safeStackTrace = stackTrace == null
        ? null
        : _redact(stackTrace.toString());
    final entry = AppLogEntry(
      timestamp: DateTime.now(),
      level: level,
      source: source,
      message: safeMessage,
      error: safeError,
      stackTrace: safeStackTrace,
    );

    developer.log(
      safeMessage,
      name: 'raven.$source',
      level: level.developerLevel,
      error: safeError,
      stackTrace: safeStackTrace == null
          ? null
          : StackTrace.fromString(safeStackTrace),
    );
    _enqueue(entry.toJson());
  }

  static Future<void> clear({String? source}) {
    final operation = _writeQueue.then((_) async {
      if (!Hive.isBoxOpen(MyBox.logs)) {
        throw StateError('App log box is not open.');
      }
      final box = Hive.box<String>(MyBox.logs);
      if (source == null) {
        await box.clear();
        _storedBytes = 0;
        return;
      }

      for (final key in box.keys.toList()) {
        final value = box.get(key);
        if (value != null && AppLogEntry.fromJson(value).source == source) {
          await box.delete(key);
        }
      }
      _storedBytes = box.values.fold<int>(
        0,
        (total, value) => total + utf8.encode(value).length,
      );
    });
    _writeQueue = operation.catchError((Object error, StackTrace stackTrace) {
      developer.log(
        'Could not clear stored app logs',
        name: 'raven.logging',
        level: AppLogLevel.error.developerLevel,
        error: error,
        stackTrace: stackTrace,
      );
    });
    return operation;
  }

  static Future<void> flush() => _writeQueue;

  static void _enqueue(String json) {
    final operation = _writeQueue.then((_) async {
      if (!Hive.isBoxOpen(MyBox.logs)) {
        throw StateError('App log box is not open.');
      }
      final box = Hive.box<String>(MyBox.logs);
      _storedBytes ??= box.values.fold<int>(
        0,
        (total, value) => total + utf8.encode(value).length,
      );

      final entryBytes = utf8.encode(json).length;
      await box.add(json);
      _storedBytes = _storedBytes! + entryBytes;

      while (_storedBytes! > maxStoredBytes && box.isNotEmpty) {
        final oldestValue = box.getAt(0);
        await box.deleteAt(0);
        _storedBytes = _storedBytes! - utf8.encode(oldestValue ?? '').length;
      }
    });
    _writeQueue = operation.catchError((Object error, StackTrace stackTrace) {
      developer.log(
        'Could not persist app log',
        name: 'raven.logging',
        level: AppLogLevel.error.developerLevel,
        error: error,
        stackTrace: stackTrace,
      );
    });
  }

  static String _redact(String value) {
    return value
        .replaceAllMapped(
          RegExp(r'([?&][^=\s&]+)=([^&#\s]*)'),
          (match) => '${match[1]}=[REDACTED]',
        )
        .replaceAllMapped(
          RegExp(
            r'\b(authorization|proxy-authorization|cookie|set-cookie)\s*[:=]\s*(?:(?:bearer|basic)\s+)?[^,\s;]+',
            caseSensitive: false,
          ),
          (match) => '${match[1]}: [REDACTED]',
        )
        .replaceAllMapped(
          RegExp(
            r'\b(api[_-]?key|access[_-]?token|token|password|secret)\s*[:=]\s*[^,\s;]+',
            caseSensitive: false,
          ),
          (match) => '${match[1]}=[REDACTED]',
        );
  }
}
