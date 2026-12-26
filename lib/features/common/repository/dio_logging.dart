import 'package:dio/dio.dart';
import 'package:raven/features/common/repository/app_logger.dart';

const _requestStopwatchKey = 'raven.networkRequestStopwatch';

Dio createLoggedDio([BaseOptions? options]) {
  final dio = Dio(options);
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_isHttpRequest(options.uri)) {
          options.extra[_requestStopwatchKey] = Stopwatch()..start();
          AppLogger.info(
            '${options.method} ${options.uri.host} request started',
            source: 'network',
          );
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        final options = response.requestOptions;
        if (_isHttpRequest(options.uri)) {
          final stopwatch = options.extra.remove(_requestStopwatchKey);
          if (stopwatch is Stopwatch) stopwatch.stop();
          final duration = stopwatch is Stopwatch
              ? '${stopwatch.elapsedMilliseconds}'
              : 'unknown';
          AppLogger.info(
            '${options.method} ${options.uri.host} response '
            'status=${response.statusCode} durationMs=$duration',
            source: 'network',
          );
        }
        handler.next(response);
      },
      onError: (error, handler) {
        final options = error.requestOptions;
        if (_isHttpRequest(options.uri)) {
          final stopwatch = options.extra.remove(_requestStopwatchKey);
          if (stopwatch is Stopwatch) stopwatch.stop();
          final duration = stopwatch is Stopwatch
              ? '${stopwatch.elapsedMilliseconds}'
              : 'unknown';
          AppLogger.warning(
            '${options.method} ${options.uri.host} request failed '
            'type=${error.type.name} '
            'status=${error.response?.statusCode ?? 'none'} '
            'durationMs=$duration',
            source: 'network',
          );
        }
        handler.next(error);
      },
    ),
  );
  return dio;
}

bool _isHttpRequest(Uri uri) => uri.scheme == 'http' || uri.scheme == 'https';
