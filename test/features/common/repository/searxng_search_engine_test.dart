import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raven/features/common/repository/searxng_search_engine.dart';

void main() {
  group('SearXNGSearchEngine', () {
    test('requests suggestions from the configured instance', () async {
      RequestOptions? request;
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) {
          request = options;
          return ['raven', 'raven search'];
        });
      final engine = SearXNGSearchEngine(
        instanceUrl: 'https://search.example.org/searx/',
        dio: dio,
      );

      expect(await engine.suggestions('rav'), ['raven', 'raven search']);
      expect(request!.uri.path, '/searx/autocompleter');
      expect(request!.queryParameters, {'q': 'rav', 'format': 'json'});
    });

    test('maps SearXNG news and image responses', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) {
          if (options.queryParameters['categories'] == 'news') {
            return {
              'results': [
                {
                  'title': 'News title',
                  'url': 'https://news.example.org/story',
                  'content': 'News summary',
                  'engine': 'news-source',
                  'publishedDate': '2026-10-30T12:00:00+00:00',
                },
              ],
            };
          }
          return {
            'results': [
              {
                'title': 'Image title',
                'url': 'https://images.example.org/page',
                'img_src': 'https://images.example.org/image.jpg',
                'thumbnail_src': 'https://images.example.org/thumb.jpg',
                'engine': 'image-source',
              },
            ],
          };
        });
      final engine = SearXNGSearchEngine(
        instanceUrl: 'https://search.example.org',
        dio: dio,
      );

      final news = await engine.searchNews('raven', maxResults: 5);
      expect(news, hasLength(1));
      expect(news.single.title, 'News title');
      expect(news.single.content, 'News summary');
      expect(news.single.url, 'https://news.example.org/story');
      expect(
        news.single.publishedAt,
        DateTime.parse('2026-10-30T12:00:00+00:00'),
      );

      final images = await engine.searchImages('raven', maxResults: 5);
      expect(images, hasLength(1));
      expect(images.single.imageUrl, 'https://images.example.org/image.jpg');
      expect(
        images.single.thumbnailUrl,
        'https://images.example.org/thumb.jpg',
      );
      expect(images.single.sourceUrl, 'https://images.example.org/page');
    });

    test('rejects invalid instance URLs', () {
      expect(
        () => SearXNGSearchEngine(instanceUrl: 'not a URL', dio: Dio()),
        throwsArgumentError,
      );
    });

    test('rejects malformed suggestion and search payloads', () async {
      final malformedSuggestions = Dio()
        ..httpClientAdapter = _FakeAdapter((options) => {'phrase': 'wrong'});
      final malformedResults = Dio()
        ..httpClientAdapter = _FakeAdapter((options) => {'unexpected': []});

      await expectLater(
        SearXNGSearchEngine(
          instanceUrl: 'https://search.example.org',
          dio: malformedSuggestions,
        ).suggestions('rav'),
        throwsA(isA<FormatException>()),
      );
      await expectLater(
        SearXNGSearchEngine(
          instanceUrl: 'https://search.example.org',
          dio: malformedResults,
        ).searchNews('rav', maxResults: 5),
        throwsA(isA<FormatException>()),
      );
    });

    test('maps missing fields to empty values and caps result count', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) {
          return {
            'results': [
              {'title': 42, 'url': null},
              {
                'title': 'Second',
                'url': 'https://example.org/second',
                'content': 'Summary',
                'engine': 'source',
              },
            ],
          };
        });
      final engine = SearXNGSearchEngine(
        instanceUrl: 'https://search.example.org/',
        dio: dio,
      );

      final news = await engine.searchNews('rav', maxResults: 1);
      expect(news, hasLength(1));
      expect(news.single.title, isEmpty);
      expect(news.single.url, isEmpty);
    });
  });
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.responseForRequest);

  final Object? Function(RequestOptions options) responseForRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(responseForRequest(options)),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
