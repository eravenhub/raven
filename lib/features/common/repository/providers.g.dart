// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(fetchFeedArticles)
final fetchFeedArticlesProvider = FetchFeedArticlesFamily._();

final class FetchFeedArticlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Article>>,
          List<Article>,
          FutureOr<List<Article>>
        >
    with $FutureModifier<List<Article>>, $FutureProvider<List<Article>> {
  FetchFeedArticlesProvider._({
    required FetchFeedArticlesFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'fetchFeedArticlesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fetchFeedArticlesHash();

  @override
  String toString() {
    return r'fetchFeedArticlesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Article>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Article>> create(Ref ref) {
    final argument = this.argument as int;
    return fetchFeedArticles(ref, page: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FetchFeedArticlesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fetchFeedArticlesHash() => r'528f602a00620de9aff38e93f504c84fa0c0886c';

final class FetchFeedArticlesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Article>>, int> {
  FetchFeedArticlesFamily._()
    : super(
        retry: null,
        name: r'fetchFeedArticlesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FetchFeedArticlesProvider call({required int page}) =>
      FetchFeedArticlesProvider._(argument: page, from: this);

  @override
  String toString() => r'fetchFeedArticlesProvider';
}

@ProviderFor(fetchTrends)
final fetchTrendsProvider = FetchTrendsProvider._();

final class FetchTrendsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  FetchTrendsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fetchTrendsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fetchTrendsHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return fetchTrends(ref);
  }
}

String _$fetchTrendsHash() => r'd57971efdb9fb7d1a522aee97e16a589d3733b48';

@ProviderFor(fetchSearchEngineSuggestions)
final fetchSearchEngineSuggestionsProvider =
    FetchSearchEngineSuggestionsFamily._();

final class FetchSearchEngineSuggestionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  FetchSearchEngineSuggestionsProvider._({
    required FetchSearchEngineSuggestionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'fetchSearchEngineSuggestionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fetchSearchEngineSuggestionsHash();

  @override
  String toString() {
    return r'fetchSearchEngineSuggestionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as String;
    return fetchSearchEngineSuggestions(ref, query: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FetchSearchEngineSuggestionsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fetchSearchEngineSuggestionsHash() =>
    r'c3e48a91139a581ceafbf94564e915382f94dcf6';

final class FetchSearchEngineSuggestionsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, String> {
  FetchSearchEngineSuggestionsFamily._()
    : super(
        retry: null,
        name: r'fetchSearchEngineSuggestionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FetchSearchEngineSuggestionsProvider call({required String query}) =>
      FetchSearchEngineSuggestionsProvider._(argument: query, from: this);

  @override
  String toString() => r'fetchSearchEngineSuggestionsProvider';
}

@ProviderFor(fetchSearchEngineArticles)
final fetchSearchEngineArticlesProvider = FetchSearchEngineArticlesFamily._();

final class FetchSearchEngineArticlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Article>>,
          List<Article>,
          FutureOr<List<Article>>
        >
    with $FutureModifier<List<Article>>, $FutureProvider<List<Article>> {
  FetchSearchEngineArticlesProvider._({
    required FetchSearchEngineArticlesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'fetchSearchEngineArticlesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fetchSearchEngineArticlesHash();

  @override
  String toString() {
    return r'fetchSearchEngineArticlesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Article>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Article>> create(Ref ref) {
    final argument = this.argument as String;
    return fetchSearchEngineArticles(ref, query: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FetchSearchEngineArticlesProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fetchSearchEngineArticlesHash() =>
    r'99c4e7b6404bc45c8ccdf54d0a7e86fdee7f8ab4';

final class FetchSearchEngineArticlesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Article>>, String> {
  FetchSearchEngineArticlesFamily._()
    : super(
        retry: null,
        name: r'fetchSearchEngineArticlesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FetchSearchEngineArticlesProvider call({required String query}) =>
      FetchSearchEngineArticlesProvider._(argument: query, from: this);

  @override
  String toString() => r'fetchSearchEngineArticlesProvider';
}

@ProviderFor(fetchSearchEngineImages)
final fetchSearchEngineImagesProvider = FetchSearchEngineImagesFamily._();

final class FetchSearchEngineImagesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SearchImageResult>>,
          List<SearchImageResult>,
          FutureOr<List<SearchImageResult>>
        >
    with
        $FutureModifier<List<SearchImageResult>>,
        $FutureProvider<List<SearchImageResult>> {
  FetchSearchEngineImagesProvider._({
    required FetchSearchEngineImagesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'fetchSearchEngineImagesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fetchSearchEngineImagesHash();

  @override
  String toString() {
    return r'fetchSearchEngineImagesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<SearchImageResult>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SearchImageResult>> create(Ref ref) {
    final argument = this.argument as String;
    return fetchSearchEngineImages(ref, query: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FetchSearchEngineImagesProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fetchSearchEngineImagesHash() =>
    r'2a0e9e06125aa9b6118054302f5cfa4f34e12820';

final class FetchSearchEngineImagesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<SearchImageResult>>, String> {
  FetchSearchEngineImagesFamily._()
    : super(
        retry: null,
        name: r'fetchSearchEngineImagesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FetchSearchEngineImagesProvider call({required String query}) =>
      FetchSearchEngineImagesProvider._(argument: query, from: this);

  @override
  String toString() => r'fetchSearchEngineImagesProvider';
}

@ProviderFor(fetchCategoryArticles)
final fetchCategoryArticlesProvider = FetchCategoryArticlesFamily._();

final class FetchCategoryArticlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Article>>,
          List<Article>,
          FutureOr<List<Article>>
        >
    with $FutureModifier<List<Article>>, $FutureProvider<List<Article>> {
  FetchCategoryArticlesProvider._({
    required FetchCategoryArticlesFamily super.from,
    required ({int page, Publisher publisher, String category}) super.argument,
  }) : super(
         retry: null,
         name: r'fetchCategoryArticlesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fetchCategoryArticlesHash();

  @override
  String toString() {
    return r'fetchCategoryArticlesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<Article>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Article>> create(Ref ref) {
    final argument =
        this.argument as ({int page, Publisher publisher, String category});
    return fetchCategoryArticles(
      ref,
      page: argument.page,
      publisher: argument.publisher,
      category: argument.category,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FetchCategoryArticlesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fetchCategoryArticlesHash() =>
    r'7ce3a410c69e9daae6ec87a362396f3945a8cd7c';

final class FetchCategoryArticlesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<Article>>,
          ({int page, Publisher publisher, String category})
        > {
  FetchCategoryArticlesFamily._()
    : super(
        retry: null,
        name: r'fetchCategoryArticlesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FetchCategoryArticlesProvider call({
    required int page,
    required Publisher publisher,
    required String category,
  }) => FetchCategoryArticlesProvider._(
    argument: (page: page, publisher: publisher, category: category),
    from: this,
  );

  @override
  String toString() => r'fetchCategoryArticlesProvider';
}

@ProviderFor(fetchSearchArticles)
final fetchSearchArticlesProvider = FetchSearchArticlesFamily._();

final class FetchSearchArticlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Article>>,
          List<Article>,
          FutureOr<List<Article>>
        >
    with $FutureModifier<List<Article>>, $FutureProvider<List<Article>> {
  FetchSearchArticlesProvider._({
    required FetchSearchArticlesFamily super.from,
    required ({int page, String query}) super.argument,
  }) : super(
         retry: null,
         name: r'fetchSearchArticlesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fetchSearchArticlesHash();

  @override
  String toString() {
    return r'fetchSearchArticlesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<Article>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Article>> create(Ref ref) {
    final argument = this.argument as ({int page, String query});
    return fetchSearchArticles(ref, page: argument.page, query: argument.query);
  }

  @override
  bool operator ==(Object other) {
    return other is FetchSearchArticlesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fetchSearchArticlesHash() =>
    r'f27ac6a3deafe4b3426ba8c956cdf6179cf4e67b';

final class FetchSearchArticlesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<Article>>,
          ({int page, String query})
        > {
  FetchSearchArticlesFamily._()
    : super(
        retry: null,
        name: r'fetchSearchArticlesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FetchSearchArticlesProvider call({
    required int page,
    required String query,
  }) => FetchSearchArticlesProvider._(
    argument: (page: page, query: query),
    from: this,
  );

  @override
  String toString() => r'fetchSearchArticlesProvider';
}

@ProviderFor(articlesFromUrl)
final articlesFromUrlProvider = ArticlesFromUrlFamily._();

final class ArticlesFromUrlProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Article>>,
          List<Article>,
          FutureOr<List<Article>>
        >
    with $FutureModifier<List<Article>>, $FutureProvider<List<Article>> {
  ArticlesFromUrlProvider._({
    required ArticlesFromUrlFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'articlesFromUrlProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$articlesFromUrlHash();

  @override
  String toString() {
    return r'articlesFromUrlProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Article>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Article>> create(Ref ref) {
    final argument = this.argument as String;
    return articlesFromUrl(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ArticlesFromUrlProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$articlesFromUrlHash() => r'a49a6f6749e5fdb45955eacf6cad6781c077775b';

final class ArticlesFromUrlFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Article>>, String> {
  ArticlesFromUrlFamily._()
    : super(
        retry: null,
        name: r'articlesFromUrlProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ArticlesFromUrlProvider call(String rssFeedUrl) =>
      ArticlesFromUrlProvider._(argument: rssFeedUrl, from: this);

  @override
  String toString() => r'articlesFromUrlProvider';
}
