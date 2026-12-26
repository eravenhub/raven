import 'package:material_ui/material_ui.dart';

ThemeData sepia() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF8B6F47),
      brightness: Brightness.light,
      primary: const Color(0xFF8B6F47),
      secondary: const Color(0xFFD4A574),
      tertiary: const Color(0xFF5C4033),
      surface: const Color(0xFFF5F1E8),
      error: const Color(0xFF8B3A1F),
    ),
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF3E2723),
        letterSpacing: 1.2,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF3E2723),
        letterSpacing: 0.8,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF3E2723),
        letterSpacing: 0.6,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF4E342E),
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF5D4037),
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF6D4C41),
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF5D4037),
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF6D4C41),
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF795548),
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFFFFAF7),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFFEDE7DC),
      foregroundColor: const Color(0xFF3E2723),
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF3E2723),
        letterSpacing: 2.0,
      ),
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFFFCF8F3),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: const BorderSide(color: Color(0xFFD7CCC8), width: 1),
      ),
      shadowColor: const Color(0xFF3E2723).withValues(alpha: 0.15),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF3E2723),
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF6D4C41),
        height: 1.4,
      ),
      leadingAndTrailingTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF795548),
      ),
      tileColor: const Color(0xFFFCF8F3),
      selectedTileColor: const Color(0xFFEFE0D9),
      selectedColor: const Color(0xFF8B6F47),
      textColor: const Color(0xFF5D4037),
      iconColor: const Color(0xFF8B6F47),
      horizontalTitleGap: 16,
      minVerticalPadding: 8,
      minLeadingWidth: 40,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF8B6F47),
        foregroundColor: const Color(0xFFFCF8F3),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        elevation: 4,
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF8B6F47),
        side: const BorderSide(color: Color(0xFF8B6F47), width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFFCF8F3),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2),
        borderSide: const BorderSide(color: Color(0xFFD7CCC8), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2),
        borderSide: const BorderSide(color: Color(0xFFD7CCC8), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2),
        borderSide: const BorderSide(color: Color(0xFF8B6F47), width: 2),
      ),
      hintStyle: TextStyle(fontSize: 14, color: const Color(0xFFA1887F)),
      labelStyle: TextStyle(
        fontSize: 14,
        color: const Color(0xFF8B6F47),
        fontWeight: FontWeight.w600,
      ),
    ),
    dividerTheme: DividerThemeData(color: Colors.transparent, space: 0),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFEFE0D9),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF5D4037),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFD7CCC8), width: 1),
      ),
    ),
    scaffoldBackgroundColor: const Color(0xFFEDE7DC),
  );
}
