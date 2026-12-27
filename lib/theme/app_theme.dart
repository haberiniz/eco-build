
import 'package:flutter/material.dart';

class AppTheme {
  static const _font = 'Manrope';

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF52796F),
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFFFF9EF),
      fontFamily: _font,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
      ),
    );
  }
}

