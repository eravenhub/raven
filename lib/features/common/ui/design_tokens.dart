import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const double xxSmall = 2;
  static const double xSmall = 4;
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double xLarge = 20;
  static const double xxLarge = 24;
  static const double xxxLarge = 32;

  static const double fieldHorizontal = 18;
}

abstract final class AppRadii {
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double pill = 20;
  static const double extraLarge = 30;

  static BorderRadius card(BuildContext context) {
    final shape = Theme.of(context).cardTheme.shape;
    if (shape is RoundedRectangleBorder) {
      return shape.borderRadius.resolve(Directionality.of(context));
    }
    return const BorderRadius.all(Radius.circular(medium));
  }
}

abstract final class AppSizes {
  static const double smallIcon = 12;
  static const double progressIndicator = 20;
  static const double smallProgressIndicator = 24;
  static const double publisherIcon = 42;
  static const double thumbnailIcon = 50;
  static const double emptyStateIcon = 64;
  static const double largeEmptyStateIcon = 120;
  static const double emptyStateGlyph = 60;
  static const double thumbnailHeight = 200;
  static const double progressStroke = 2;
}

abstract final class AppInsets {
  static const EdgeInsets articleCard = EdgeInsets.fromLTRB(
    AppSpacing.large,
    AppSpacing.small,
    AppSpacing.large,
    AppSpacing.small,
  );
  static const EdgeInsets articleContent = EdgeInsets.symmetric(
    horizontal: AppSpacing.large,
  );
  static const EdgeInsets compactArticleContent = EdgeInsets.symmetric(
    horizontal: AppSpacing.small,
  );
  static const EdgeInsets drawerItem = EdgeInsets.fromLTRB(
    AppSpacing.small,
    AppSpacing.xxSmall,
    AppSpacing.small,
    AppSpacing.xxSmall,
  );
  static const EdgeInsets nestedDrawerItem = EdgeInsets.only(
    left: AppSpacing.xxxLarge,
    right: AppSpacing.small,
  );
  static const EdgeInsets modalHeader = EdgeInsets.fromLTRB(
    AppSpacing.large,
    AppSpacing.xLarge,
    AppSpacing.large,
    AppSpacing.small,
  );
  static const EdgeInsets urlEntry = EdgeInsets.fromLTRB(
    AppSpacing.large,
    AppSpacing.small,
    AppSpacing.large,
    AppSpacing.medium,
  );
}
