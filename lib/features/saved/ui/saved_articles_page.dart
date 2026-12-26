import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:raven/features/common/ui/widgets/article_card.dart';
import 'package:raven/features/common/ui/widgets/empty_list.dart';
import 'package:raven/features/feed/model/saved_article.dart';
import 'package:raven/features/saved/repository/saved_provider.dart';
import 'package:raven/hive/boxes.dart';

class SavedArticlesPage extends ConsumerWidget {
  const SavedArticlesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(savedArticlesProvider);
    return Scaffold(
      appBar: AppBar(title: Text("Saved")),
      body: articles.isEmpty
          ? EmptyStateWidget(
              icon: Icons.circle_outlined,
              title: "No articles saved",
              subtitle: "These articles can be viewed even when offline",
            )
          : ListView(
              children: articles.map((article) {
                return ArticleCard(
                  article: article.article,
                  specialAction: () {
                    Hive.box<HiveArticle>(
                      MyBox.savedArticles,
                    ).delete(article.article.url);
                  },
                );
              }).toList(),
            ),
    );
  }
}
