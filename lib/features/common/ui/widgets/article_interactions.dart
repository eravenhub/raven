import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:raven/features/article/model/article_tags.dart';
import 'package:raven/features/feed/model/saved_article.dart';
import 'package:raven/features/feed/repository/article_interactions.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/features/common/ui/design_tokens.dart';

class Save extends ConsumerWidget {
  final Article article;
  Save(this.article);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var box = Hive.box<HiveArticle>(MyBox.savedArticles);
    return StreamBuilder(
      stream: box.watch(key: article.url),
      builder: (context, snapshot) {
        var isSaved = box.containsKey(article.url);
        return IconButton(
          icon: Icon(isSaved ? Icons.download : Icons.download_outlined),
          onPressed: () {
            if (isSaved) {
              deleteArticle(article, ArticleTag.saved);
            } else {
              saveArticle(ref, article, full: true);
            }
          },
          padding: const EdgeInsets.all(AppSpacing.large),
        );
      },
    );
  }
}

class Bookmark extends ConsumerWidget {
  final Article article;
  Bookmark(this.article);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var box = Hive.box<HiveArticle>(MyBox.bookmarkedArticles);
    return StreamBuilder(
      stream: box.watch(key: article.url),
      builder: (context, snapshot) {
        var isBookmarked = box.containsKey(article.url);
        return IconButton(
          icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_outline),
          onPressed: () {
            if (isBookmarked) {
              deleteArticle(article, ArticleTag.bookmarked);
            } else {
              saveArticle(ref, article, full: false);
            }
          },
          padding: const EdgeInsets.all(AppSpacing.large),
        );
      },
    );
  }
}
