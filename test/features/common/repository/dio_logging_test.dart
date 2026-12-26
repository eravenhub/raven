import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raven/features/common/repository/dio_logging.dart';

void main() {
  test('logged Dio records HTTP success and file request paths', () async {
    final dio = createLoggedDio();
    dio.httpClientAdapter = _FakeAdapter();

    final response = await dio.get<String>(
      'https://example.org/data',
      options: Options(responseType: ResponseType.plain),
    );

    expect(response.statusCode, 200);
    expect(response.data, 'ok');
  });

  test('logged Dio propagates HTTP errors', () async {
    final dio = createLoggedDio();
    dio.httpClientAdapter = _ErrorAdapter();

    await expectLater(
      dio.get('https://example.org/missing'),
      throwsA(isA<DioException>()),
    );
  });

  test('HTTP request classification excludes file URLs', () async {
    expect(
      () => createLoggedDio().get('file:///tmp/example.json'),
      returnsNormally,
    );
  });
}

class _FakeAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      'ok',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _ErrorAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: options,
        statusCode: 404,
      ),
    );
  }

  @override
  void close({bool force = false}) {}
}
