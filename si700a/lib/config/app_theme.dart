import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const background = Color(0xFFF6F7F9);
  static const accent = Color(0xFFDC2626);
  static const accentDark = Color(0xFF991B1B);
  static const accentSoft = Color(0xFFFEF2F2);
  static const accentBorder = Color(0xFFFECACA);

  static const positive = accent;
  static const positiveDark = accentDark;
  static const positiveSoft = accentSoft;

  static const primaryAction = Color(0xFF18181B);
  static const textSecondary = Color(0xFF71717A);
  static const surfaceMuted = Color(0xFFF4F4F5);
  static const borderSubtle = Color(0xFFE4E4E7);

  static const pagePadding = EdgeInsets.fromLTRB(16, 12, 16, 16);
  static const cardPadding = EdgeInsets.all(20);
  static const sectionSpacing = 16.0;
  static const title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
    color: primaryAction,
  );

  static final card = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: borderSubtle),
    boxShadow: const [
      BoxShadow(
        color: Color(0x0A09090B),
        blurRadius: 14,
        offset: Offset(0, 4),
      ),
    ],
  );

  static final innerTile = BoxDecoration(
    color: surfaceMuted,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: borderSubtle),
  );

  static const authPadding = EdgeInsets.all(24);
  static const authTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.6,
    color: primaryAction,
  );

  static InputDecoration authField(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: textSecondary),
        filled: true,
        fillColor: surfaceMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
      );

  static final loginButton = ElevatedButton.styleFrom(
    backgroundColor: accent,
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 50),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    textStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
    ),
  );

  static final saveButton = ElevatedButton.styleFrom(
    backgroundColor: accent,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );

  static InputDecoration formField(
    String hint, {
    EdgeInsets padding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 12,
    ),
  }) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: textSecondary),
    filled: true,
    fillColor: surfaceMuted,
    contentPadding: padding,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: borderSubtle),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: borderSubtle),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: accent, width: 1.5),
    ),
  );

  static final data = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: accent,
      primary: accent,
      secondary: primaryAction,
      surface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: primaryAction,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: borderSubtle,
      thickness: 1,
    ),
  );
}