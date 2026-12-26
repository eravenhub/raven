import 'package:material_ui/material_ui.dart';

ThemeData pure(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final foreground = isDark ? Colors.white : Colors.black;
  final background = isDark ? Colors.black : Colors.white;
  final baseScheme = isDark
      ? const ColorScheme.dark()
      : const ColorScheme.light();
  final colorScheme = baseScheme.copyWith(
    primary: foreground,
    onPrimary: background,
    primaryContainer: background,
    onPrimaryContainer: foreground,
    primaryFixed: background,
    primaryFixedDim: background,
    onPrimaryFixed: foreground,
    onPrimaryFixedVariant: foreground,
    secondary: foreground,
    onSecondary: background,
    secondaryContainer: background,
    onSecondaryContainer: foreground,
    secondaryFixed: background,
    secondaryFixedDim: background,
    onSecondaryFixed: foreground,
    onSecondaryFixedVariant: foreground,
    tertiary: foreground,
    onTertiary: background,
    tertiaryContainer: background,
    onTertiaryContainer: foreground,
    tertiaryFixed: background,
    tertiaryFixedDim: background,
    onTertiaryFixed: foreground,
    onTertiaryFixedVariant: foreground,
    error: foreground,
    onError: background,
    errorContainer: background,
    onErrorContainer: foreground,
    surface: background,
    onSurface: foreground,
    surfaceDim: background,
    surfaceBright: background,
    surfaceContainerLowest: background,
    surfaceContainerLow: background,
    surfaceContainer: background,
    surfaceContainerHigh: background,
    surfaceContainerHighest: background,
    onSurfaceVariant: foreground,
    outline: foreground,
    outlineVariant: foreground,
    shadow: background,
    scrim: background,
    inverseSurface: foreground,
    onInverseSurface: background,
    inversePrimary: background,
    surfaceTint: background,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: background,
  );
}
