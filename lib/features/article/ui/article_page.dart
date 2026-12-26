import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/settings/model/settings.dart';

enum ArticleState { done, loading, error }

class ArticlePage extends ConsumerWidget {
  final Article basicArticle;

  const ArticlePage(this.basicArticle, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AsyncValue<Article> maybeFullArticle = ref.watch(
        articleProvider(basicArticle)
    );
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(basicArticle.publisher.name)),
      body: maybeFullArticle.when(
          data: (article) {
            return _Article(article: article, textTheme: textTheme);
          },
          error: (error, stackTrace) {
            return _Article(
              article: basicArticle,
              textTheme: textTheme,
              state: ArticleState.error,
            );
          },
          loading: () {
            return _Article(
              article: basicArticle,
              textTheme: textTheme,
              state: ArticleState.loading,
            );
          },
          skipLoadingOnReload: true
      ),
    );
  }
}

class _Article extends StatelessWidget {
  final TextTheme textTheme;
  final Article article;
  final ArticleState state;

  const _Article({
    required this.textTheme,
    required this.article,
    this.state = ArticleState.done,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        state == ArticleState.loading
            ? LinearProgressIndicator()
            : SizedBox.shrink(),
        Padding(
          padding: AppInsets.articleContent,
          child: Material(
            type: MaterialType.transparency,
            child: Text(article.title, style: textTheme.headlineSmall),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Padding(
          padding: AppInsets.articleContent,
          child: Text(article.publishedAtString),
        ),
        const SizedBox(height: AppSpacing.small),
        Padding(
          padding: AppInsets.articleContent,
          child: Settings().get(Settings.showImages)
              ? CachedNetworkImage(imageUrl: article.thumbnail)
              : null,
        ),
        const SizedBox(height: AppSpacing.small),
        Padding(
          padding: AppInsets.articleContent,
          child: HtmlWidget(
            article.excerpt,
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Padding(
          padding: AppInsets.compactArticleContent,
          child: HtmlWidget(
            article.content,
            customWidgetBuilder: (element) {
              if (element.localName == 'img' && !Settings().get(Settings.showImages)) {
                return SizedBox.shrink();
              }
              return null;
            },
          ),
        ),
      ],
    );
  }
}
