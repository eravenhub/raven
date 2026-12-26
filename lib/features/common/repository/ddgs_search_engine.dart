import 'package:ddgs/ddgs.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:raven/features/common/repository/favicon_provider.dart';
import 'package:raven/features/common/repository/search_engine.dart';

class DdgsClient {
  DDGS _createClient() => DDGS(maxRequestsPerSecond: 5);

  Future<List<SearchSuggestion>> suggestions(String query) =>
      _createClient().suggestions(query);

  Future<List<NewsSearchResult>> newsTyped(
    String query, {
    required SearchOptions options,
  }) => _createClient().newsTyped(query, options: options);

  Future<List<ImageSearchResult>> imagesTyped(
    String query, {
    required SearchOptions options,
  }) => _createClient().imagesTyped(query, options: options);
}

class DdgsSearchEngine implements SearchEngine {
  DdgsSearchEngine({DdgsClient? client}) : _client = client ?? DdgsClient();

  final DdgsClient _client;

  @override
  Future<List<String>> suggestions(String query) async {
    final suggestions = await _client.suggestions(query);
    return suggestions.map((suggestion) => suggestion.suggestion).toList();
  }

  @override
  Future<List<Article>> searchNews(
    String query, {
    required int maxResults,
  }) async {
    final results = await _client.newsTyped(
      query,
      options: SearchOptions(maxResults: maxResults),
    );
    return results
        .map(
          (result) => Article(
            publisher: Publisher.unknown(
              name: result.source ?? "",
              iconUrl: faviconUrl(result.url),
            ),
            name: result.source ?? "",
            title: result.title,
            content: result.body,
            excerpt: result.body,
            author: result.author ?? "",
            url: result.url,
            thumbnail: result.imageUrl ?? "",
            category: result.category ?? "",
            tags: [],
            publishedAt: result.publishedDate,
            publishedAtString: result.publishedDate.toString(),
          ),
        )
        .toList();
  }

  @override
  Future<List<SearchImageResult>> searchImages(
    String query, {
    required int maxResults,
  }) async {
    final results = await _client.imagesTyped(
      query,
      options: SearchOptions(maxResults: maxResults),
    );
    return results
        .map(
          (result) => SearchImageResult(
            title: result.title,
            imageUrl: result.imageUrl,
            thumbnailUrl: result.thumbnailUrl,
            sourceUrl: result.sourceUrl,
            source: result.source,
          ),
        )
        .toList();
  }
}
