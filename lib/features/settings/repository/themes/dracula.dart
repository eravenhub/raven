import 'package:material_ui/material_ui.dart';

ThemeData dracula() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFBD93F9),
      brightness: Brightness.dark,
      primary: const Color(0xFFBD93F9),
      secondary: const Color(0xFFFF79C6),
      tertiary: const Color(0xFF8BE9FD),
      surface: const Color(0xFF282A36),
      error: const Color(0xFFFF5555),
      onPrimary: const Color(0xFF282A36),
      onSecondary: Colors.white,
      onSurface: const Color(0xFFF8F8F2),
      onError: Colors.white,
    ),
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFF8F8F2),
        letterSpacing: 0,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFF8F8F2),
        letterSpacing: 0,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: const Color(0xFFF8F8F2),
        letterSpacing: 0,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFE9E9F4),
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFDBD9F3),
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFC9C3E6),
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFE9E9F4),
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFDBD9F3),
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF6272A4),
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF282A36),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF282A36),
      foregroundColor: const Color(0xFFF8F8F2),
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFF8F8F2),
        letterSpacing: 0,
      ),
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF44475A),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF6272A4), width: 1),
      ),
      shadowColor: const Color(0x401B1F2A),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFF8F8F2),
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFDBD9F3),
        height: 1.4,
      ),
      leadingAndTrailingTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF6272A4),
      ),
      tileColor: const Color(0xFF44475A),
      selectedTileColor: const Color(0xFF4D5068),
      selectedColor: const Color(0xFFBD93F9),
      textColor: const Color(0xFFE9E9F4),
      iconColor: const Color(0xFF8BE9FD),
      horizontalTitleGap: 16,
      minVerticalPadding: 8,
      minLeadingWidth: 40,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFBD93F9),
        foregroundColor: const Color(0xFF282A36),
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
        foregroundColor: const Color(0xFF8BE9FD),
        side: const BorderSide(color: Color(0xFF8BE9FD), width: 1),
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
      fillColor: const Color(0xFF44475A),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF6272A4), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF6272A4), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF8BE9FD), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFFF5555), width: 1),
      ),
      hintStyle: TextStyle(fontSize: 14, color: const Color(0xFF6272A4)),
      labelStyle: TextStyle(
        fontSize: 14,
        color: const Color(0xFFDBD9F3),
        fontWeight: FontWeight.w600,
      ),
    ),
    dividerTheme: DividerThemeData(color: const Color(0xFF6272A4), space: 1),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFF4D5068),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFF8F8F2),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFBD93F9), width: 1),
      ),
    ),
    scaffoldBackgroundColor: const Color(0xFF282A36),
  );
}
