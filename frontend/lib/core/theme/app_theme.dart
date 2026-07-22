import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color backgroundColor = Color(0xFF0A0A0A);
  static const Color accentColor = Color(0xFFC6FF3D);
  static const Color fieldBackground = Color(0xFF161616);
  static const Color mutedColor = Color(0xFF8A8A8E);
  static const Color borderColor = Color(0xFF2A2A2A);
  static const Color errorColor = Color(0xFFFF4D4D);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColor,
        brightness: Brightness.dark,
      ),
    );
  }
}
