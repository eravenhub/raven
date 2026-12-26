import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:raven/features/common/ui/design_tokens.dart';

class PublisherIcon extends StatelessWidget {
  final Publisher publisher;

  const PublisherIcon(this.publisher, {super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: CachedNetworkImage(
        imageUrl: publisher.iconUrl,
        height: AppSizes.publisherIcon,
        width: AppSizes.publisherIcon,
        alignment: Alignment.center,
        fit: BoxFit.fitHeight,
        errorWidget: (context, url, error) {
          return Icon(Icons.language);
        },
      ),
    );
  }
}
