import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light(Locale locale) => ThemeData(
        useMaterial3: false,
        scaffoldBackgroundColor: const Color(0xFFFCF6FC),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
      );
}

