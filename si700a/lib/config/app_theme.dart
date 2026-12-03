import 'package:flutter/material.dart';

abstract final class AppTheme {
  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.system);

  static void setMode(ThemeMode next) {
    if (mode.value != next) {
      mode.value = next;
    }
  }

  static bool get isDark => switch (mode.value) {
    ThemeMode.dark => true,
    ThemeMode.light => false,
    ThemeMode.system =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark,
  };

  static Color get background =>
      isDark ? const Color(0xFF0B0E14) : const Color(0xFFF6F7F9);
  static Color get surface =>
      isDark ? const Color(0xFF141923) : Colors.white;
  static Color get accent =>
      isDark ? const Color(0xFFEF4444) : const Color(0xFFDC2626);
  static const accentDark = Color(0xFF991B1B);
  static Color get accentSoft =>
      isDark ? const Color(0xFF2A151B) : const Color(0xFFFEF2F2);
  static Color get accentBorder =>
      isDark ? const Color(0xFF5C1E26) : const Color(0xFFFECACA);

  static Color get positive =>
      isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A);
  static Color get positiveDark =>
      isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
  static Color get positiveSoft =>
      isDark ? const Color(0xFF0F291E) : const Color(0xFFF0FDF4);
  static Color get positiveBorder =>
      isDark ? const Color(0xFF1E4D38) : const Color(0xFFBBF7D0);

  static Color get primaryAction =>
      isDark ? const Color(0xFFF8FAFC) : const Color(0xFF18181B);
  static Color get textSecondary =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF71717A);
  static Color get surfaceMuted =>
      isDark ? const Color(0xFF1C2331) : const Color(0xFFF4F4F5);
  static Color get borderSubtle =>
      isDark ? const Color(0xFF262F40) : const Color(0xFFE4E4E7);

  static const pagePadding = EdgeInsets.fromLTRB(16, 12, 16, 20);
  static const cardPadding = EdgeInsets.all(20);
  static const sectionSpacing = 14.0;

  static TextStyle get title => TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.3,
    color: primaryAction,
  );

  static TextStyle get sectionLabel => TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.7,
    color: textSecondary,
  );

  static BoxDecoration get card => BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: borderSubtle),
    boxShadow: isDark
        ? const []
        : const [
            BoxShadow(
              color: Color(0x0809090B),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
            BoxShadow(
              color: Color(0x0409090B),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
  );

  static BoxDecoration get innerTile => BoxDecoration(
    color: surfaceMuted,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: borderSubtle),
  );

  static const authPadding = EdgeInsets.all(24);
  static TextStyle get authTitle => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.5,
    color: primaryAction,
  );

  static InputDecoration authField(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textSecondary,
        ),
        prefixIcon: Icon(icon, color: textSecondary, size: 20),
        filled: true,
        fillColor: surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accent, width: 1.6),
        ),
      );

  static ButtonStyle get loginButton => ElevatedButton.styleFrom(
    backgroundColor: accent,
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 52),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    textStyle: const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.7,
    ),
  );

  static ButtonStyle get saveButton => ElevatedButton.styleFrom(
    backgroundColor: accent,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    textStyle: const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.3,
    ),
  );

  static InputDecoration formField(
    String hint, {
    EdgeInsets padding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 13,
    ),
  }) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      color: textSecondary,
      fontWeight: FontWeight.w400,
    ),
    filled: true,
    fillColor: surfaceMuted,
    contentPadding: padding,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: borderSubtle),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: borderSubtle),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: accent, width: 1.6),
    ),
  );

  static ThemeData get data => isDark ? darkData : lightData;

  static final lightData = _buildTheme(
    brightness: Brightness.light,
    bg: const Color(0xFFF6F7F9),
    surf: Colors.white,
    surfMuted: const Color(0xFFF4F4F5),
    border: const Color(0xFFE4E4E7),
    primaryText: const Color(0xFF18181B),
    secondaryText: const Color(0xFF71717A),
    accentColor: const Color(0xFFDC2626),
    accentSoftColor: const Color(0xFFFEF2F2),
    accentBorderColor: const Color(0xFFFECACA),
    snackBg: const Color(0xFF18181B),
    snackFg: Colors.white,
  );

  static final darkData = _buildTheme(
    brightness: Brightness.dark,
    bg: const Color(0xFF0B0E14),
    surf: const Color(0xFF141923),
    surfMuted: const Color(0xFF1C2331),
    border: const Color(0xFF262F40),
    primaryText: const Color(0xFFF8FAFC),
    secondaryText: const Color(0xFF94A3B8),
    accentColor: const Color(0xFFEF4444),
    accentSoftColor: const Color(0xFF2A151B),
    accentBorderColor: const Color(0xFF5C1E26),
    snackBg: const Color(0xFF1C2331),
    snackFg: const Color(0xFFF8FAFC),
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color bg,
    required Color surf,
    required Color surfMuted,
    required Color border,
    required Color primaryText,
    required Color secondaryText,
    required Color accentColor,
    required Color accentSoftColor,
    required Color accentBorderColor,
    required Color snackBg,
    required Color snackFg,
  }) {
    final isDarkTheme = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColor,
        brightness: brightness,
        primary: accentColor,
        onPrimary: Colors.white,
        secondary: primaryText,
        onSecondary: surf,
        surface: surf,
        onSurface: primaryText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surf,
        foregroundColor: primaryText,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
          color: primaryText,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surf,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border),
        ),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: primaryText,
        ),
        contentTextStyle: TextStyle(
          fontSize: 14,
          color: secondaryText,
          height: 1.4,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surf,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: snackBg,
        contentTextStyle: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: snackFg,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentColor;
          return surfMuted;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: BorderSide(
          color: isDarkTheme ? const Color(0xFF475569) : const Color(0xFFD4D4D8),
          width: 1.6,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentColor;
          return isDarkTheme ? secondaryText : Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentBorderColor;
          return border;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return accentSoftColor;
            return surfMuted;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return accentColor;
            return secondaryText;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return BorderSide(color: accentBorderColor);
            }
            return BorderSide(color: border);
          }),
          textStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          visualDensity: VisualDensity.compact,
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: surf,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: accentColor,
        headerForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentColor,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
      ),
    );
  }
}
