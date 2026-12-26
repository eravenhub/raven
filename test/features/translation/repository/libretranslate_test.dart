import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raven/features/translation/repository/libretranslate.dart';

void main() {
  test('LibreTranslate returns empty text without requesting the API',
      () async {
    final translator = LibreTranslate(
      'https://translate.example.org',
      dio: Dio()..httpClientAdapter = _FakeAdapter(),
    );

    expect(await translator.translate('', null, null, 'es'), '');
  });

  test('LibreTranslate maps detect, translate, languages, and health',
      () async {
    final translator = LibreTranslate(
      'https://translate.example.org',
      dio: Dio()..httpClientAdapter = _FakeAdapter(),
    );

    expect(await translator.detect('Hola'), 'es');
    expect(
      await translator.translate(
        'Hello',
        'key',
        'en',
        'es',
        isHtml: true,
      ),
      'Hola',
    );
    expect(await translator.languages(), ['en', 'es']);
    expect(await translator.healthy(), isTrue);
  });
}

class _FakeAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    late Object data;
    if (options.path.endsWith('/detect')) {
      data = 'es';
    } else if (options.path.endsWith('/translate')) {
      data = {'translatedText': 'Hola'};
    } else if (options.path.endsWith('/languages')) {
      data = [
        {'targets': ['en', 'es']},
      ];
    } else if (options.path.endsWith('/health')) {
      data = {'status': 'ok'};
    } else {
      data = {};
    }
    return ResponseBody.fromString(
      jsonEncode(data),
      options.path.endsWith('/health') ? 200 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
