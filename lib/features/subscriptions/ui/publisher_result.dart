import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/common/ui/publisher.dart';
import 'package:raven/features/subscriptions/repository/providers.dart';

class PublisherResult extends ConsumerWidget {
  const PublisherResult({required this.url, super.key});

  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sourceProvider = savePublisherProvider(url: url);
    ref.listen(sourceProvider, (previous, next) {
      if (next.hasValue) {
        ref.read(publisherNotifierProvider.notifier).refresh();
      } else if (next.hasError && previous?.hasError != true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Failed to add source.")));
      }
    });
    final publisher = ref.watch(sourceProvider);

    return publisher.when(
      data: (Publisher source) => Card(
        child: ListTile(
          leading: PublisherIcon(source),
          title: Text(source.name),
          subtitle: Text(source.siteCategories.join(", ")),
        ),
      ),
      error: (error, stackTrace) => const SizedBox.shrink(),
      loading: () => const Card(
        child: ListTile(
          leading: SizedBox(
            width: AppSizes.smallProgressIndicator,
            height: AppSizes.smallProgressIndicator,
            child: CircularProgressIndicator(),
          ),
          title: Text("Fetching source..."),
        ),
      ),
    );
  }
}
