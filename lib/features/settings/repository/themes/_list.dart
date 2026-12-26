import 'package:material_ui/material_ui.dart';

import '_variant.dart';
import 'dracula.dart';
import 'everforest.dart';
import 'nord.dart';
import 'pure.dart';
import 'raven.dart';
import 'sepia.dart';

Map<String, ThemeData> themes({
  Brightness brightness = Brightness.light,
  Color? dynamicSeedColor,
  String? fontFamily,
}) {
  final availableThemes = {
    "Pure": themeVariant(pure(brightness), brightness),
    "Sepia": themeVariant(sepia(), brightness),
    "Raven": themeVariant(raven(), brightness),
    "Dracula": themeVariant(dracula(), brightness),
    "Nord": themeVariant(nord(), brightness),
    "Everforest": themeVariant(everforest(), brightness),
    "Material You": ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: dynamicSeedColor ?? const Color(0xFF6750A4),
        brightness: brightness,
      ),
    ),
  };
  if (fontFamily == null) return availableThemes;
  return availableThemes.map(
    (name, theme) => MapEntry(name, _applyFontFamily(theme, fontFamily)),
  );
}

String canonicalThemeName(String name, {String? fallback}) {
  final normalizedName = name.trim().toLowerCase();
  if (normalizedName == 'amoled') return 'Pure';
  if (const {
    'light',
    'cyber',
    'rose pink',
    'rose pine',
    'night owl',
    'catpucchin',
    'catppuccin',
    'catppuccin latte',
    'catppuccin frappe',
    'catppuccin frappé',
    'catppuccin macchiato',
    'catppuccin mocha',
  }.contains(normalizedName)) {
    return 'Raven';
  }

  return themes().keys.firstWhere(
    (themeName) => themeName.toLowerCase() == normalizedName,
    orElse: () =>
        fallback ?? (throw StateError('Theme "$name" does not exist.')),
  );
}

String effectiveThemeName({String? groupTheme, required String globalTheme}) {
  return canonicalThemeName(
    groupTheme ?? globalTheme,
    fallback: 'Material You',
  );
}

ThemeData _applyFontFamily(ThemeData theme, String fontFamily) {
  TextStyle? apply(TextStyle? style) => style?.copyWith(fontFamily: fontFamily);

  ButtonStyle? applyButtonFont(ButtonStyle? style) {
    if (style == null) return null;
    return style.copyWith(
      textStyle: WidgetStateProperty.resolveWith(
        (states) => apply(style.textStyle?.resolve(states)),
      ),
    );
  }

  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamily: fontFamily),
    primaryTextTheme: theme.primaryTextTheme.apply(fontFamily: fontFamily),
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: apply(theme.appBarTheme.titleTextStyle),
    ),
    listTileTheme: theme.listTileTheme.copyWith(
      titleTextStyle: apply(theme.listTileTheme.titleTextStyle),
      subtitleTextStyle: apply(theme.listTileTheme.subtitleTextStyle),
      leadingAndTrailingTextStyle: apply(
        theme.listTileTheme.leadingAndTrailingTextStyle,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: applyButtonFont(theme.elevatedButtonTheme.style),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: applyButtonFont(theme.outlinedButtonTheme.style),
    ),
    inputDecorationTheme: theme.inputDecorationTheme.copyWith(
      hintStyle: apply(theme.inputDecorationTheme.hintStyle),
      labelStyle: apply(theme.inputDecorationTheme.labelStyle),
    ),
    chipTheme: theme.chipTheme.copyWith(
      labelStyle: apply(theme.chipTheme.labelStyle),
    ),
  );
}
