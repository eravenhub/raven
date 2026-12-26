import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/provider/feed_extractor.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/article/model/article_tags.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/feed/model/saved_article.dart';
import 'package:raven/hive/boxes.dart';

Future<bool> saveArticle(
  WidgetRef ref,
  Article article, {
  Set<String> tags = const {},
  Set<String> internalTags = const {},
  bool full = false,
}) async {
  if (full) {
    var savedArticles = Hive.box<HiveArticle>(MyBox.savedArticles);
    if (savedArticles.containsKey(article.url)) return false;
    article = await extractArticle(article, ref.read(dioProvider));
    await savedArticles.put(
      article.url,
      HiveArticle(
        article: article,
        time: DateTime.timestamp(),
        tags: tags,
        internalTags: {ArticleTag.saved.toString()},
        isFull: full,
      ),
    );
  } else {
    var bookmarkedArticles = Hive.box<HiveArticle>(MyBox.bookmarkedArticles);
    if (bookmarkedArticles.containsKey(article.url)) return false;
    await bookmarkedArticles.put(
      article.url,
      HiveArticle(
        article: article,
        time: DateTime.timestamp(),
        tags: tags,
        internalTags: {ArticleTag.bookmarked.toString()},
        isFull: false,
      ),
    );
  }
  return true;
}

Future<bool> deleteArticle(Article article, ArticleTag tag) async {
  var savedArticles = Hive.box<HiveArticle>(MyBox.savedArticles);
  if (savedArticles.containsKey(article.url)) {
    savedArticles.delete(article.url);
    AppLogger.info('Deleted saved article', source: 'bookmarks');
    return true;
  }
  var bookmarkedArticles = Hive.box<HiveArticle>(MyBox.bookmarkedArticles);
  if (bookmarkedArticles.containsKey(article.url)) {
    bookmarkedArticles.delete(article.url);
    AppLogger.info('Deleted bookmarked article', source: 'bookmarks');
    return true;
  }
  return false;
}

bool isArticleSaved(Article article) {
  var savedArticles = Hive.box<HiveArticle>(MyBox.savedArticles);
  return savedArticles.containsKey(article.url);
}

bool isArticleBookmarked(Article article) {
  var bookmarkedArticles = Hive.box<HiveArticle>(MyBox.bookmarkedArticles);
  return bookmarkedArticles.containsKey(article.url);
}
