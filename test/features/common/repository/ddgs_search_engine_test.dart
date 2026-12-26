import 'package:ddgs/ddgs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raven/features/common/repository/ddgs_search_engine.dart';

void main() {
  test('DDGS maps typed news, image, and suggestion results', () async {
    final engine = DdgsSearchEngine(
      client: _FakeDdgsClient(),
    );

    final suggestions = await engine.suggestions('rav');
    expect(suggestions, ['raven', 'raven news']);

    final news = await engine.searchNews('raven', maxResults: 5);
    expect(news, hasLength(1));
    expect(news.single.title, 'News');
    expect(news.single.url, 'https://example.org/story');
    expect(news.single.author, 'Reporter');

    final images = await engine.searchImages('raven', maxResults: 5);
    expect(images, hasLength(1));
    expect(images.single.imageUrl, 'https://example.org/image.jpg');
  });
}

class _FakeDdgsClient extends DdgsClient {
  @override
  Future<List<SearchSuggestion>> suggestions(String query) async => [
    const SearchSuggestion(suggestion: 'raven'),
    const SearchSuggestion(suggestion: 'raven news'),
  ];

  @override
  Future<List<NewsSearchResult>> newsTyped(
    String query, {
    required SearchOptions options,
  }) async => [
    NewsSearchResult(
      title: 'News',
      body: 'Summary',
      url: 'https://example.org/story',
      imageUrl: 'https://example.org/thumb.jpg',
      source: 'Example',
      publishedDate: DateTime.utc(2026),
      author: 'Reporter',
      category: 'news',
    ),
  ];

  @override
  Future<List<ImageSearchResult>> imagesTyped(
    String query, {
    required SearchOptions options,
  }) async => [
    const ImageSearchResult(
      title: 'Image',
      imageUrl: 'https://example.org/image.jpg',
      thumbnailUrl: 'https://example.org/thumb.jpg',
      sourceUrl: 'https://example.org/page',
      source: 'Example',
    ),
  ];
}
