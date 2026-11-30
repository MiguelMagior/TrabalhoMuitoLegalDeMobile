import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const background = Color(0xFFF5F6F8);
  static const accent = Colors.red;
  static const positive = Color(0xFF00E600);
  static const primaryAction = Colors.black87;
  static const pagePadding = EdgeInsets.symmetric(horizontal: 16, vertical: 20);
  static const cardPadding = EdgeInsets.all(20);
  static const sectionSpacing = 20.0;
  static const title = TextStyle(fontSize: 24, fontWeight: FontWeight.bold);

  static final card = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: const [
      BoxShadow(color: Color(0x0D000000), blurRadius: 10, offset: Offset(0, 4)),
    ],
  );

  static const authPadding = EdgeInsets.all(24);
  static const authTitle = TextStyle(fontSize: 28, fontWeight: FontWeight.bold);

  static InputDecoration authField(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      );

  static final loginButton = ElevatedButton.styleFrom(
    backgroundColor: accent,
    foregroundColor: Colors.white,
  );

  static final saveButton = ElevatedButton.styleFrom(
    backgroundColor: primaryAction,
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );

  static InputDecoration formField(
    String hint, {
    EdgeInsets padding = const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 10,
    ),
  }) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.grey.shade300,
    contentPadding: padding,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide.none,
    ),
  );

  static final data = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    useMaterial3: true,
  );
}
