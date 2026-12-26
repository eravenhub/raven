import 'package:material_ui/material_ui.dart';
import 'package:raven/features/common/ui/design_tokens.dart';

class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final VoidCallback? onAction;
  final String? actionButtonText;

  const EmptyStateWidget({
    super.key,
    this.title = 'No Items Found',
    this.subtitle = 'Start by adding your first item',
    this.icon,
    this.onAction,
    this.actionButtonText,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    var accent = colorScheme.primary;
    return Container(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxxLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon != null
                  ? Container(
                      width: AppSizes.largeEmptyStateIcon,
                      height: AppSizes.largeEmptyStateIcon,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            accent.withValues(alpha: 0.1),
                            accent.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(
                          AppRadii.extraLarge,
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: AppSizes.emptyStateGlyph,
                        color: accent,
                      ),
                    )
                  : SizedBox.shrink(),
              const SizedBox(height: AppSpacing.xxLarge),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
                textAlign: TextAlign.start,
              ),
              const SizedBox(height: AppSpacing.medium),
              Text(
                subtitle,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
                textAlign: TextAlign.start,
              ),
              const SizedBox(height: AppSpacing.xxxLarge),
              if (onAction != null && actionButtonText != null)
                OutlinedButton(
                  onPressed: onAction,
                  child: Text(actionButtonText!),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxxLarge,
                      vertical: AppSpacing.large,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.medium),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
