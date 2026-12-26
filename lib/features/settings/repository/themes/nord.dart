import 'package:material_ui/material_ui.dart';

ThemeData nord() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF88C0D0),
      brightness: Brightness.dark,
      primary: const Color(0xFF88C0D0),
      secondary: const Color(0xFF81A1C1),
      tertiary: const Color(0xFFA3BE8C),
      surface: const Color(0xFF2E3440),
      error: const Color(0xFFBF616A),
      onPrimary: const Color(0xFF2E3440),
      onSecondary: const Color(0xFFECEFF4),
      onSurface: const Color(0xFFECEFF4),
      onError: Colors.white,
    ),
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFECEFF4),
        letterSpacing: 0,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFECEFF4),
        letterSpacing: 0,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: const Color(0xFFECEFF4),
        letterSpacing: 0,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFE5E9F0),
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFD8DEE9),
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFB8C3D8),
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFE5E9F0),
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFD8DEE9),
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF8190A6),
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF2E3440),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF2E3440),
      foregroundColor: const Color(0xFFECEFF4),
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFECEFF4),
        letterSpacing: 0,
      ),
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF3B4252),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF4C566A), width: 1),
      ),
      shadowColor: const Color(0x401D2433),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFECEFF4),
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFD8DEE9),
        height: 1.4,
      ),
      leadingAndTrailingTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF8190A6),
      ),
      tileColor: const Color(0xFF3B4252),
      selectedTileColor: const Color(0xFF434C5E),
      selectedColor: const Color(0xFF88C0D0),
      textColor: const Color(0xFFE5E9F0),
      iconColor: const Color(0xFF88C0D0),
      horizontalTitleGap: 16,
      minVerticalPadding: 8,
      minLeadingWidth: 40,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF88C0D0),
        foregroundColor: const Color(0xFF2E3440),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF8FBCBB),
        side: const BorderSide(color: Color(0xFF8FBCBB), width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF3B4252),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF4C566A), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF4C566A), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF88C0D0), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFBF616A), width: 1),
      ),
      hintStyle: TextStyle(fontSize: 14, color: const Color(0xFF8190A6)),
      labelStyle: TextStyle(
        fontSize: 14,
        color: const Color(0xFFD8DEE9),
        fontWeight: FontWeight.w600,
      ),
    ),
    dividerTheme: DividerThemeData(color: const Color(0xFF4C566A), space: 1),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFF434C5E),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFECEFF4),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF88C0D0), width: 1),
      ),
    ),
    scaffoldBackgroundColor: const Color(0xFF2E3440),
  );
}
