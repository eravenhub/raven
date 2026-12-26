import 'package:material_ui/material_ui.dart';

ThemeData raven() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF8A2BE2),
      brightness: Brightness.dark,
      primary: const Color(0xFF9D4EDD),
      secondary: const Color(0xFF4B0082),
      tertiary: const Color(0xFFFF69B4),
      surface: const Color(0xFF050208),
      error: const Color(0xFFDC143C),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: const Color(0xFFE6E6FA),
      onError: Colors.white,
    ),
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFE6E6FA),
        letterSpacing: 2,
      ),
      displayMedium: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFE6E6FA),
        letterSpacing: 1.8,
      ),
      headlineSmall: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: const Color(0xFFE6E6FA),
        letterSpacing: 1.5,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFD8BFD8),
      ),
      titleMedium: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFC8A2C8),
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFB0A0C0),
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFD8BFD8),
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFC8A2C8),
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF9B7EBD),
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFFF69B4),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF050208),
      foregroundColor: const Color(0xFFE6E6FA),
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFE6E6FA),
        letterSpacing: 2,
      ),
      surfaceTintColor: Colors.transparent,
    ),

    drawerTheme: DrawerThemeData(
      backgroundColor: const Color(0xFF1A0A20),
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF1A0A20),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFF4B0082), width: 1.5),
      ),
      shadowColor: const Color(0x609D4EDD),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFE6E6FA),
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFC8A2C8),
        height: 1.4,
      ),
      leadingAndTrailingTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF9B7EBD),
      ),
      tileColor: const Color(0xFF1A0A20),
      selectedTileColor: const Color(0xFF2D1036),
      selectedColor: const Color(0xFFFF69B4),
      textColor: const Color(0xFFD8BFD8),
      iconColor: const Color(0xFFFF69B4),
      horizontalTitleGap: 16,
      minVerticalPadding: 12,
      minLeadingWidth: 40,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4B0082),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFFFF69B4), width: 1),
        ),
        elevation: 4,
        shadowColor: const Color(0x80FF69B4),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFFF69B4),
        side: const BorderSide(color: Color(0xFFFF69B4), width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1A0A20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF4B0082), width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF4B0082), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFFF69B4), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDC143C), width: 1.5),
      ),
      hintStyle: TextStyle(fontSize: 14, color: const Color(0xFF7B6888)),
      labelStyle: TextStyle(
        fontSize: 14,
        color: const Color(0xFFC8A2C8),
        fontWeight: FontWeight.w600,
      ),
    ),
    dividerTheme: DividerThemeData(color: const Color(0xFF4B0082), space: 1),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFF2D1036),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFD8BFD8),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFFF69B4), width: 1),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: const Color(0xFF4B0082),
      foregroundColor: const Color(0xFFFF69B4),
      elevation: 4,
    ),
    scaffoldBackgroundColor: const Color(0xFF050208),
  );
}
