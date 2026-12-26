import 'package:dio/dio.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:raven/features/common/repository/favicon_provider.dart';
import 'package:raven/features/common/repository/search_engine.dart';

class SearXNGSearchEngine implements SearchEngine {
  SearXNGSearchEngine({required String instanceUrl, required Dio dio})
    : _instanceUri = _parseInstanceUrl(instanceUrl),
      _dio = dio;

  final Uri _instanceUri;
  final Dio _dio;

  static Uri _parseInstanceUrl(String instanceUrl) {
    final uri = Uri.tryParse(instanceUrl.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw ArgumentError.value(
        instanceUrl,
        'instanceUrl',
        'Must be an absolute HTTP or HTTPS URL.',
      );
    }
    return uri.replace(
      path: uri.path.replaceFirst(RegExp(r'/+$'), ''),
      query: null,
      fragment: null,
    );
  }

  Uri _endpoint(String path) => _instanceUri.replace(
    path: '${_instanceUri.path}/$path',
    query: null,
    fragment: null,
  );

  @override
  Future<List<String>> suggestions(String query) async {
    final response = await _dio.get<dynamic>(
      _endpoint('autocompleter').toString(),
      queryParameters: {'q': query, 'format': 'json'},
    );
    final data = response.data;
    if (data is! List) {
      throw FormatException('SearXNG suggestions response must be a list.');
    }
    return data.map((item) {
      if (item is String) return item;
      if (item is Map && item['phrase'] is String) {
        return item['phrase'] as String;
      }
      throw FormatException('SearXNG returned an invalid suggestion.');
    }).toList();
  }

  @override
  Future<List<Article>> searchNews(
    String query, {
    required int maxResults,
  }) async {
    final results = await _search(query, category: 'news');
    return results.take(maxResults).map(_toArticle).toList();
  }

  @override
  Future<List<SearchImageResult>> searchImages(
    String query, {
    required int maxResults,
  }) async {
    final results = await _search(query, category: 'images');
    return results.take(maxResults).map(_toImageResult).toList();
  }

  Future<List<Map<String, dynamic>>> _search(
    String query, {
    required String category,
  }) async {
    final response = await _dio.get<dynamic>(
      _endpoint('search').toString(),
      queryParameters: {'q': query, 'format': 'json', 'categories': category},
    );
    final data = response.data;
    if (data is! Map || data['results'] is! List) {
      throw FormatException('SearXNG search response has no results list.');
    }
    return (data['results'] as List).map((result) {
      if (result is! Map) {
        throw FormatException('SearXNG returned an invalid search result.');
      }
      return Map<String, dynamic>.from(result);
    }).toList();
  }

  Article _toArticle(Map<String, dynamic> result) {
    final url = _string(result['url']);
    final title = _string(result['title']);
    final content = _string(result['content']);
    final source = _string(result['engine']);
    final publishedAt = DateTime.tryParse(_string(result['publishedDate']));
    return Article(
      publisher: Publisher.unknown(name: source, iconUrl: faviconUrl(url)),
      name: source,
      title: title,
      content: content,
      excerpt: content,
      author: _string(result['author']),
      url: url,
      thumbnail: _string(result['img_src']),
      category: 'news',
      tags: [],
      publishedAt: publishedAt,
      publishedAtString: publishedAt?.toString() ?? '',
    );
  }

  SearchImageResult _toImageResult(Map<String, dynamic> result) {
    return SearchImageResult(
      title: _string(result['title']),
      imageUrl: _string(result['img_src']),
      thumbnailUrl: _string(result['thumbnail_src'] ?? result['thumbnail']),
      sourceUrl: _string(result['url']),
      source: _string(result['engine']),
    );
  }

  String _string(Object? value) => value is String ? value : '';
}
