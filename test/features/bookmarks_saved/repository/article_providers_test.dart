import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:raven/features/bookmarks/repository/bookmarks_provider.dart';
import 'package:raven/features/feed/model/saved_article.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/hive/hive_adapters.dart';
import 'package:raven/features/saved/repository/saved_provider.dart';

void main() {
  late Directory tempDirectory;
  late Box<HiveArticle> saved;
  late Box<HiveArticle> bookmarked;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-article-provider-test',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(HiveArticleAdapter());
    saved = await Hive.openBox<HiveArticle>(MyBox.savedArticles);
    bookmarked = await Hive.openBox<HiveArticle>(
      MyBox.bookmarkedArticles,
    );
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await saved.clear();
    await bookmarked.clear();
  });

  test('saved and bookmarked providers sort newest articles first', () async {
    await bookmarked.put(
      'old',
      _hiveArticle('Old', DateTime.utc(2025)),
    );
    await bookmarked.put(
      'new',
      _hiveArticle('New', DateTime.utc(2026)),
    );
    await saved.put('saved', _hiveArticle('Saved', DateTime.utc(2026, 2)));
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final bookmarks = container.read(bookmarkedArticlesProvider);
    final savedArticles = container.read(savedArticlesProvider);

    expect(bookmarks.map((item) => item.article.title), ['New', 'Old']);
    expect(savedArticles.single.article.title, 'Saved');

    await container
        .read(bookmarkedArticlesProvider.notifier)
        .deleteArticle('new');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(
      container.read(bookmarkedArticlesProvider).single.article.title,
      'Old',
    );
  });
}

HiveArticle _hiveArticle(String title, DateTime time) {
  final article = Article(
    publisher: Publisher.unknown(),
    name: 'Publisher',
    title: title,
    content: '',
    excerpt: '',
    author: '',
    url: 'https://example.org/$title',
    thumbnail: '',
    category: '',
    tags: const [],
    publishedAt: time,
    publishedAtString: time.toString(),
  );
  return HiveArticle(
    article: article,
    time: time,
    tags: const {},
    internalTags: const {},
    isFull: false,
  );
}
