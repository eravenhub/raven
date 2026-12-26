import 'package:material_ui/material_ui.dart';

ThemeData themeVariant(ThemeData base, Brightness brightness) {
  final sourceScheme = base.colorScheme;
  final colorScheme = sourceScheme.brightness == brightness
      ? sourceScheme
      : ColorScheme.fromSeed(
          seedColor: sourceScheme.primary,
          brightness: brightness,
        );
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: colorScheme.outline),
  );

  return base.copyWith(
    brightness: brightness,
    colorScheme: colorScheme,
    textTheme: base.textTheme.apply(
      displayColor: colorScheme.onSurface,
      bodyColor: colorScheme.onSurfaceVariant,
    ),
    primaryTextTheme: base.primaryTextTheme.apply(
      displayColor: colorScheme.onPrimary,
      bodyColor: colorScheme.onPrimary,
    ),
    iconTheme: base.iconTheme.copyWith(color: colorScheme.onSurfaceVariant),
    primaryIconTheme: base.primaryIconTheme.copyWith(
      color: colorScheme.onPrimary,
    ),
    scaffoldBackgroundColor: colorScheme.surface,
    canvasColor: colorScheme.surface,
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(
        color: colorScheme.onSurface,
      ),
      iconTheme: base.appBarTheme.iconTheme?.copyWith(
        color: colorScheme.onSurface,
      ),
    ),
    cardTheme: base.cardTheme.copyWith(
      color: colorScheme.surfaceContainer,
      shadowColor: colorScheme.shadow,
    ),
    listTileTheme: base.listTileTheme.copyWith(
      titleTextStyle: base.listTileTheme.titleTextStyle?.copyWith(
        color: colorScheme.onSurface,
      ),
      subtitleTextStyle: base.listTileTheme.subtitleTextStyle?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      leadingAndTrailingTextStyle: base
          .listTileTheme
          .leadingAndTrailingTextStyle
          ?.copyWith(color: colorScheme.onSurfaceVariant),
      tileColor: base.listTileTheme.tileColor == null
          ? null
          : colorScheme.surfaceContainerLow,
      selectedTileColor: colorScheme.secondaryContainer,
      selectedColor: colorScheme.primary,
      textColor: colorScheme.onSurface,
      iconColor: colorScheme.onSurfaceVariant,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: base.elevatedButtonTheme.style?.copyWith(
        backgroundColor: WidgetStatePropertyAll<Color?>(colorScheme.primary),
        foregroundColor: WidgetStatePropertyAll<Color?>(colorScheme.onPrimary),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: base.outlinedButtonTheme.style?.copyWith(
        foregroundColor: WidgetStatePropertyAll<Color?>(colorScheme.primary),
        side: WidgetStatePropertyAll<BorderSide?>(
          BorderSide(color: colorScheme.outline),
        ),
      ),
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      filled: true,
      fillColor: colorScheme.surfaceContainer,
      hintStyle: base.inputDecorationTheme.hintStyle?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      labelStyle: base.inputDecorationTheme.labelStyle?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
    ),
    dividerTheme: base.dividerTheme.copyWith(color: colorScheme.outlineVariant),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: colorScheme.secondaryContainer,
      labelStyle: base.chipTheme.labelStyle?.copyWith(
        color: colorScheme.onSecondaryContainer,
      ),
    ),
    drawerTheme: base.drawerTheme.copyWith(
      backgroundColor: colorScheme.surfaceContainer,
    ),
    floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
      backgroundColor: colorScheme.primaryContainer,
      foregroundColor: colorScheme.onPrimaryContainer,
    ),
  );
}
