import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/util/util.dart';
import 'package:raven/features/article/ui/article_page.dart';

import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/common/ui/widgets/article_interactions.dart';
import 'package:raven/features/common/ui/widgets/category_chips.dart';
import 'package:raven/features/common/ui/widgets/thumbnail_fallback.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/publisher.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ArticleCard extends ConsumerWidget {
  final Article article;
  final Function? specialAction;
  final IconData? specialActionIcon;

  const ArticleCard({
    super.key,
    required this.article,
    this.specialAction,
    this.specialActionIcon = Icons.delete_rounded,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: AppInsets.articleCard,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (context) => ArticlePage(article)),
          );
        },
        child: Card(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ArticleCardThumbnail(article: article),
              _ArticleCardDetails(article: article),
              _ArticleCardActions(
                article: article,
                specialAction: specialAction,
                specialActionIcon: specialActionIcon,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleCardThumbnail extends ConsumerWidget {
  final Article article;

  const _ArticleCardThumbnail({required this.article});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardBorderRadius = AppRadii.card(context);

    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: cardBorderRadius.topLeft,
        topRight: cardBorderRadius.topRight,
      ),
      child: Stack(
        children: [
          Container(
            child: Settings().get(Settings.showImages)
                ? CachedNetworkImage(
                    imageUrl: article.thumbnail,
                    fit: BoxFit.fill,
                    width: double.infinity,
                    placeholder: (context, url) {
                      return Container(
                        height: AppSizes.thumbnailHeight,
                        color: Colors.grey,
                      );
                    },
                    errorWidget: (context, url, error) {
                      AsyncValue<List<Color>> publisherIconColor = ref.watch(
                        imageMajorColorProvider(article),
                      );
                      return ThumbnailFallback(
                        publisherIconColor: publisherIconColor,
                        article: article,
                      );
                    },
                  )
                : null,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: CategoryChips(article: article),
          ),
        ],
      ),
    );
  }
}

class _ArticleCardDetails extends StatelessWidget {
  final Article article;

  const _ArticleCardDetails({required this.article});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Settings().get(Settings.showImages)
          ? PublisherIcon(article.publisher)
          : null,
      title: Text(article.title),
      subtitle: Text(
        [
          article.publisher.name,
          timeAgo(article.publishedAt),
        ].where((i) => i.isNotEmpty).join(" - "),
      ),
    );
  }
}

class _ArticleCardActions extends StatelessWidget {
  final Article article;
  final Function? specialAction;
  final IconData? specialActionIcon;

  const _ArticleCardActions({
    required this.article,
    this.specialAction,
    this.specialActionIcon = Icons.delete_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Flex(
      direction: Axis.horizontal,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (specialAction == null) Bookmark(article),
        if (specialAction == null) Save(article),
        IconButton(
          icon: const Icon(Icons.open_in_new),
          onPressed: () async {
            final uri = Uri.tryParse(article.url);
            if (uri != null) launchUrl(uri);
          },
          padding: const EdgeInsets.all(AppSpacing.large),
        ),
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () {
            SharePlus.instance.share(ShareParams(text: article.url));
          },
          padding: const EdgeInsets.all(AppSpacing.large),
        ),
        if (specialAction != null)
          IconButton(
            icon: Icon(specialActionIcon),
            onPressed: () {
              specialAction?.call();
            },
            padding: const EdgeInsets.all(AppSpacing.large),
          ),
      ],
    );
  }
}
