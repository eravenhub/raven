import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:raven/features/common/ui/design_tokens.dart';

class ThumbnailFallback extends StatelessWidget {
  const ThumbnailFallback({
    super.key,
    required this.publisherIconColor,
    required this.article,
  });

  final AsyncValue<List<Color>> publisherIconColor;
  final Article article;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.thumbnailHeight,
      child: Stack(
        children: [
          Container(
            height: AppSizes.thumbnailHeight,
            decoration: BoxDecoration(
              color: publisherIconColor.when(
                data: (data) => data.firstOrNull,
                error: (error, stackTrace) => Colors.grey,
                loading: () => Colors.grey,
              ),
            ),
          ),
          Container(
            alignment: Alignment.center,
            child: CachedNetworkImage(
              imageUrl: article.publisher.iconUrl,
              scale: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
