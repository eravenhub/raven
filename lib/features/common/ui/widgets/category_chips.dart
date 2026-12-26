import 'package:material_ui/material_ui.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:raven/features/common/ui/design_tokens.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.small),
      child: Flex(
        mainAxisAlignment: MainAxisAlignment.end,
        direction: Axis.horizontal,
        children: article.tags
            .map(
              (tag) => Padding(
                padding: const EdgeInsets.only(right: AppSpacing.small),
                child: Chip(
                  padding: EdgeInsets.zero,
                  label: Text(tag),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
