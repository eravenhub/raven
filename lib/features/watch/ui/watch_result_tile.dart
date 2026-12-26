import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:url_launcher/url_launcher.dart';

class WatchResultTile extends StatelessWidget {
  final Items items;
  final UserWatch userWatch;
  final bool showLastChecked;

  const WatchResultTile({
    required this.items,
    required this.userWatch,
    this.showLastChecked = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final title = _maybeText(items.title.join());
    final subtitle = _maybeText(items.subtitle.join());
    final difference = DateTime.now().difference(userWatch.lastChecked);
    final lastChecked = showLastChecked
        ? Text(
            '${difference.inHours}h ${difference.inMinutes.remainder(60)}m ago',
          )
        : null;

    return Card(
      child: InkWell(
        borderRadius: AppRadii.card(context),
        onTap: () {
          final url = Uri.tryParse(userWatch.watch.items?.url ?? '');
          if (url != null) launchUrl(url);
        },
        child: Flex(
          crossAxisAlignment: CrossAxisAlignment.start,
          direction: Axis.vertical,
          children: [
            if (title != null)
              ListTile(title: title, subtitle: subtitle, trailing: lastChecked)
            else if (items.image.isNotEmpty)
              ListTile(
                title: subtitle,
                subtitle: CachedNetworkImage(imageUrl: items.image),
              )
            else
              ListTile(title: subtitle, trailing: lastChecked),
          ],
        ),
      ),
    );
  }

  Text? _maybeText(String value) {
    if (value.trim().isEmpty) return null;
    return Text(value);
  }
}
