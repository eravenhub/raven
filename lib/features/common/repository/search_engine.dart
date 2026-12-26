import 'package:klaws/model/publisher/article.dart';

abstract interface class SearchEngine {
  Future<List<String>> suggestions(String query);

  Future<List<Article>> searchNews(String query, {required int maxResults});

  Future<List<SearchImageResult>> searchImages(
    String query, {
    required int maxResults,
  });
}

class SearchImageResult {
  const SearchImageResult({
    required this.title,
    required this.imageUrl,
    required this.thumbnailUrl,
    required this.sourceUrl,
    this.source,
  });

  final String title;
  final String imageUrl;
  final String thumbnailUrl;
  final String sourceUrl;
  final String? source;
}
