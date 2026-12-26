import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/subscriptions/repository/providers.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/routing/router.dart';
import 'package:raven/routing/routes.dart';

const sourceRefreshAggregateKey = '__aggregate__';

class SourceRefreshStatus {
  const SourceRefreshStatus({
    required this.status,
    required this.checkedAt,
    this.error,
    this.total,
    this.updated,
    this.failed,
  });

  final String status;
  final DateTime checkedAt;
  final String? error;
  final int? total;
  final int? updated;
  final int? failed;

  Map<String, dynamic> toMap() => {
    'status': status,
    'checkedAt': checkedAt.toIso8601String(),
    if (error != null) 'error': error,
    if (total != null) 'total': total,
    if (updated != null) 'updated': updated,
    if (failed != null) 'failed': failed,
  };

  factory SourceRefreshStatus.fromMap(Map<dynamic, dynamic> value) {
    return SourceRefreshStatus(
      status: value['status'] as String? ?? 'unknown',
      checkedAt:
          DateTime.tryParse(value['checkedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      error: value['error'] as String?,
      total: value['total'] as int?,
      updated: value['updated'] as int?,
      failed: value['failed'] as int?,
    );
  }
}

String sourceRefreshStatusKey(String kind, String url) => '$kind:$url';

void recordSourceRefreshStatus(
  String kind,
  String url,
  String status, {
  String? error,
}) {
  final box = Hive.box<dynamic>(MyBox.sourceRefreshes);
  box.put(
    sourceRefreshStatusKey(kind, url),
    SourceRefreshStatus(
      status: status,
      checkedAt: DateTime.now(),
      error: error,
    ).toMap(),
  );
}

SourceRefreshStatus? readSourceRefreshStatus(String kind, String url) {
  final value = Hive.box<dynamic>(
    MyBox.sourceRefreshes,
  ).get(sourceRefreshStatusKey(kind, url));
  return value is Map ? SourceRefreshStatus.fromMap(value) : null;
}

SourceRefreshStatus? readAggregateSourceRefreshStatus() {
  final value = Hive.box<dynamic>(
    MyBox.sourceRefreshes,
  ).get(sourceRefreshAggregateKey);
  return value is Map ? SourceRefreshStatus.fromMap(value) : null;
}

class SourceRefreshResult {
  const SourceRefreshResult({
    required this.total,
    required this.updated,
    required this.failed,
  });

  final int total;
  final int updated;
  final int failed;
}

abstract interface class SourceRefreshNotifications {
  Future<void> showProgress({required int completed, required int total});

  Future<void> showCompleted(SourceRefreshResult result);
}

final sourceRefreshNotificationsProvider = Provider<SourceRefreshNotifications>(
  (ref) => SystemSourceRefreshNotifications(),
);

final sourceRefreshProvider = FutureProvider<SourceRefreshResult>((ref) {
  return refreshSavedSources(
    ref,
    notifications: ref.read(sourceRefreshNotificationsProvider),
  );
});

Future<SourceRefreshResult> refreshSavedSources(
  Ref ref, {
  required SourceRefreshNotifications notifications,
}) async {
  final publishers = Hive.box<Publisher>(MyBox.publishers);
  final publisherSources = Hive.box<String>(MyBox.publisherSources);
  final watches = Hive.box<Watch>(MyBox.watches);
  final watchSources = Hive.box<String>(MyBox.watchSources);
  final trends = Hive.box<Trends>(MyBox.trends);
  final trendSources = Hive.box<dynamic>(MyBox.trendSources);
  final sources = <({String kind, String name, String url})>[];

  for (final publisher in publishers.values) {
    final url = publisherSources.get(publisher.id);
    if (url != null && url.isNotEmpty) {
      sources.add((kind: 'publisher', name: publisher.name, url: url));
    }
  }
  for (final key in watches.keys) {
    final watch = watches.get(key);
    final url = watchSources.get(key);
    if (watch != null && url != null && url.isNotEmpty) {
      sources.add((kind: 'watch', name: watch.name, url: url));
    }
  }
  for (final sourceUrl in trendSources.keys) {
    final trend = trends.get(trendSources.get(sourceUrl));
    if (trend != null && sourceUrl is String && sourceUrl.isNotEmpty) {
      sources.add((kind: 'trend', name: trend.name, url: sourceUrl));
    }
  }

  if (sources.isEmpty) {
    const result = SourceRefreshResult(total: 0, updated: 0, failed: 0);
    Hive.box<dynamic>(MyBox.sourceRefreshes).put(
      sourceRefreshAggregateKey,
      SourceRefreshStatus(
        status: 'completed',
        checkedAt: DateTime.now(),
        total: 0,
        updated: 0,
        failed: 0,
      ).toMap(),
    );
    await _showNotification(() => notifications.showCompleted(result));
    return result;
  }

  Hive.box<dynamic>(MyBox.sourceRefreshes).put(
    sourceRefreshAggregateKey,
    SourceRefreshStatus(
      status: 'refreshing',
      checkedAt: DateTime.now(),
      total: sources.length,
      updated: 0,
      failed: 0,
    ).toMap(),
  );

  await _showNotification(
    () => notifications.showProgress(completed: 0, total: sources.length),
  );

  var updated = 0;
  var failed = 0;
  for (var index = 0; index < sources.length; index++) {
    final source = sources[index];
    recordSourceRefreshStatus(source.kind, source.url, 'refreshing');
    Hive.box<dynamic>(MyBox.sourceRefreshes).put(
      sourceRefreshAggregateKey,
      SourceRefreshStatus(
        status: 'refreshing',
        checkedAt: DateTime.now(),
        total: sources.length,
        updated: updated,
        failed: failed,
      ).toMap(),
    );
    try {
      if (source.kind == 'publisher') {
        final provider = savePublisherProvider(url: source.url);
        ref.invalidate(provider);
        await ref.read(provider.future);
      } else if (source.kind == 'watch') {
        final provider = downloadWatchProvider(url: source.url);
        ref.invalidate(provider);
        await ref.read(provider.future);
      } else {
        final provider = downloadTrendProvider(url: source.url);
        ref.invalidate(provider);
        await ref.read(provider.future);
      }
      updated++;
      recordSourceRefreshStatus(source.kind, source.url, 'updated');
    } catch (error, stackTrace) {
      failed++;
      recordSourceRefreshStatus(
        source.kind,
        source.url,
        'failed',
        error: error.toString(),
      );
      AppLogger.error(
        'Failed to update ${source.kind} "${source.name}"',
        source: source.kind == 'publisher' ? 'publishers' : source.kind,
        error: error,
        stackTrace: stackTrace,
      );
    }

    await _showNotification(
      () => notifications.showProgress(
        completed: index + 1,
        total: sources.length,
      ),
    );
  }

  final result = SourceRefreshResult(
    total: sources.length,
    updated: updated,
    failed: failed,
  );
  Hive.box<dynamic>(MyBox.sourceRefreshes).put(
    sourceRefreshAggregateKey,
    SourceRefreshStatus(
      status: failed == 0 ? 'completed' : 'completed-with-errors',
      checkedAt: DateTime.now(),
      total: result.total,
      updated: result.updated,
      failed: result.failed,
    ).toMap(),
  );
  await _showNotification(() => notifications.showCompleted(result));
  return result;
}

Future<void> _showNotification(Future<void> Function() show) async {
  try {
    await show();
  } catch (error, stackTrace) {
    AppLogger.error(
      'Could not show source update notification',
      source: 'sources',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

class SystemSourceRefreshNotifications implements SourceRefreshNotifications {
  static const _notificationId = 7021;
  static const _channelId = 'source_updates';
  static const _channelName = 'Source updates';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool? _notificationsAllowed;

  Future<bool> _prepare() async {
    final cachedPermission = _notificationsAllowed;
    if (cachedPermission != null) return cachedPermission;

    final initialized = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );
    if (initialized != true) {
      throw StateError('Could not initialize source update notifications.');
    }

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true &&
        launchDetails?.notificationResponse?.payload == 'sources') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        router.go(Routes.subscriptions);
      });
    }

    final permission = await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _notificationsAllowed = permission != false;
    if (!_notificationsAllowed!) {
      AppLogger.warning(
        'Source update notifications are disabled by the user',
        source: 'sources',
      );
    }
    return _notificationsAllowed!;
  }

  static void _onNotificationResponse(NotificationResponse response) {
    if (response.payload != 'sources') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      router.go(Routes.subscriptions);
    });
  }

  @override
  Future<void> showProgress({
    required int completed,
    required int total,
  }) async {
    if (!await _prepare()) return;

    await _plugin.show(
      id: _notificationId,
      title: 'Updating sources',
      body: 'Updated $completed of $total source definitions.',
      payload: 'sources',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Shows source refresh progress',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          onlyAlertOnce: true,
          showProgress: true,
          maxProgress: total,
          progress: completed,
        ),
      ),
    );
  }

  @override
  Future<void> showCompleted(SourceRefreshResult result) async {
    if (!await _prepare()) return;

    final message = result.failed == 0
        ? 'Updated ${result.updated} of ${result.total} source definitions.'
        : '${result.updated} updated; ${result.failed} failed out of '
              '${result.total} source definitions.';
    await _plugin.show(
      id: _notificationId,
      title: 'Source update complete',
      body: message,
      payload: 'sources',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Shows source refresh progress',
          importance: Importance.low,
          priority: Priority.low,
          autoCancel: true,
          onlyAlertOnce: true,
        ),
      ),
    );
  }
}
