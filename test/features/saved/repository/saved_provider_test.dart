import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:raven/features/feed/model/saved_article.dart';
import 'package:raven/features/saved/repository/saved_provider.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/hive/hive_adapters.dart';

void main() {
  late Directory tempDirectory;
  late Box<HiveArticle> saved;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-saved-provider-test',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(HiveArticleAdapter());
    saved = await Hive.openBox<HiveArticle>(MyBox.savedArticles);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await saved.clear();
  });

  test('saved provider sorts and deletes saved articles', () async {
    await saved.put('old', _saved('Old', DateTime.utc(2025)));
    await saved.put('new', _saved('New', DateTime.utc(2026)));
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(savedArticlesProvider).map((item) => item.article.title),
      ['New', 'Old'],
    );

    await container.read(savedArticlesProvider.notifier).deleteArticle('new');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(
      container.read(savedArticlesProvider).single.article.title,
      'Old',
    );
  });
}

HiveArticle _saved(String title, DateTime time) {
  final article = Article(
    publisher: Publisher.unknown(),
    name: 'Publisher',
    title: title,
    content: '',
    excerpt: '',
    author: '',
    url: 'https://example.org/${title.toLowerCase()}',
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
    isFull: true,
  );
}
