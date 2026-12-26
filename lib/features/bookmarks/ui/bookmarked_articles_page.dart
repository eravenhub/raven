import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:raven/features/bookmarks/repository/bookmarks_provider.dart';
import 'package:raven/features/common/ui/widgets/article_card.dart';
import 'package:raven/features/common/ui/widgets/empty_list.dart';

class BookmarkedArticlesPage extends ConsumerWidget {
  const BookmarkedArticlesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(bookmarkedArticlesProvider);

    return Scaffold(
      appBar: AppBar(title: Text("Bookmarks")),
      body: articles.isEmpty
          ? EmptyStateWidget(
        icon: Icons.bookmark_remove_outlined,
        title: "No bookmarks added",
        subtitle: "These articles refresh each time you view them",
      )
          : ListView(
        children: articles.map((article) {
          return ArticleCard(
            article: article.article,
            specialAction: () {
              ref.read(bookmarkedArticlesProvider.notifier)
                  .deleteArticle(article.article.url);
            },
          );
        }).toList(),
      ),
    );
  }
}
