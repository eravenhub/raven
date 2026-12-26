import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raven/features/settings/repository/themes/_list.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every palette provides light and dark variants', () {
    final lightThemes = themes(brightness: Brightness.light);
    final darkThemes = themes(brightness: Brightness.dark);

    expect(darkThemes.keys, containsAll(lightThemes.keys));
    for (final name in lightThemes.keys) {
      expect(lightThemes[name]!.brightness, Brightness.light, reason: name);
      expect(
        lightThemes[name]!.colorScheme.brightness,
        Brightness.light,
        reason: name,
      );
      expect(darkThemes[name]!.brightness, Brightness.dark, reason: name);
      expect(
        darkThemes[name]!.colorScheme.brightness,
        Brightness.dark,
        reason: name,
      );
    }
  });

  test('Material You uses device colors when supplied', () {
    const dynamicSeed = Color(0xFF336699);
    final dynamicScheme = ColorScheme.fromSeed(
      seedColor: dynamicSeed,
      brightness: Brightness.dark,
    );

    final materialTheme = themes(
      brightness: Brightness.dark,
      dynamicSeedColor: dynamicSeed,
    )['Material You']!;

    expect(materialTheme.colorScheme, dynamicScheme);
  });

  test('Material You falls back to a seeded scheme', () {
    final materialTheme = themes(brightness: Brightness.light)['Material You']!;

    expect(materialTheme.useMaterial3, isTrue);
    expect(materialTheme.brightness, Brightness.light);
  });

  test(
    'group theme overrides the global theme, which falls back to Material You',
    () {
      expect(
        effectiveThemeName(groupTheme: 'Nord', globalTheme: 'Sepia'),
        'Nord',
      );
      expect(effectiveThemeName(globalTheme: 'Sepia'), 'Sepia');
      expect(effectiveThemeName(globalTheme: 'unknown'), 'Material You');
    },
  );

  test('removed themes are not offered and legacy names resolve safely', () {
    final themeNames = themes().keys;

    for (final name in [
      'Light',
      'Cyber',
      'Rose Pine',
      'Night Owl',
      'Catppuccin',
    ]) {
      expect(themeNames, isNot(contains(name)));
    }
    expect(canonicalThemeName('Amoled'), 'Pure');
    for (final name in [
      'Light',
      'Cyber',
      'Rose Pine',
      'Rose Pink',
      'Night Owl',
      'Catpucchin',
      'Catppuccin Frappe',
    ]) {
      expect(canonicalThemeName(name), 'Raven', reason: name);
    }
  });

  test('list tiles do not draw borders in any theme', () {
    for (final brightness in Brightness.values) {
      for (final entry in themes(brightness: brightness).entries) {
        final shape = entry.value.listTileTheme.shape;
        if (shape is RoundedRectangleBorder) {
          expect(
            shape.side.style,
            BorderStyle.none,
            reason: '${entry.key} ${brightness.name}',
          );
        }
      }
    }
  });

  test('Pure uses only black and white in both brightness variants', () {
    final monochrome = [Colors.black, Colors.white];
    for (final brightness in Brightness.values) {
      final pure = themes(brightness: brightness)['Pure']!;
      final scheme = pure.colorScheme;

      expect(scheme.brightness, brightness);
      expect(monochrome, contains(pure.scaffoldBackgroundColor));
      expect([
        scheme.primary,
        scheme.onPrimary,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        scheme.primaryFixed,
        scheme.primaryFixedDim,
        scheme.onPrimaryFixed,
        scheme.onPrimaryFixedVariant,
        scheme.secondary,
        scheme.onSecondary,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        scheme.secondaryFixed,
        scheme.secondaryFixedDim,
        scheme.onSecondaryFixed,
        scheme.onSecondaryFixedVariant,
        scheme.tertiary,
        scheme.onTertiary,
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        scheme.tertiaryFixed,
        scheme.tertiaryFixedDim,
        scheme.onTertiaryFixed,
        scheme.onTertiaryFixedVariant,
        scheme.error,
        scheme.onError,
        scheme.errorContainer,
        scheme.onErrorContainer,
        scheme.surface,
        scheme.onSurface,
        scheme.surfaceDim,
        scheme.surfaceBright,
        scheme.surfaceContainerLowest,
        scheme.surfaceContainerLow,
        scheme.surfaceContainer,
        scheme.surfaceContainerHigh,
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
        scheme.outline,
        scheme.outlineVariant,
        scheme.shadow,
        scheme.scrim,
        scheme.inverseSurface,
        scheme.onInverseSurface,
        scheme.inversePrimary,
        scheme.surfaceTint,
      ], everyElement(isIn(monochrome)));
    }
  });

  test('a selected font is applied to theme typography', () {
    final theme = themes(fontFamily: 'News Sans')['Raven']!;

    expect(theme.textTheme.bodyMedium?.fontFamily, 'News Sans');
    expect(theme.listTileTheme.titleTextStyle?.fontFamily, 'News Sans');
  });
}
