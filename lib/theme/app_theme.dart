import 'package:flutter/material.dart';

class AppTheme {
  static const biru = Color(0xFF1565F0);

  static ThemeData terang() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: biru, primary: biru),
        scaffoldBackgroundColor: const Color(0xFFF6F8FE),
      );

  static ThemeData gelap() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: biru, brightness: Brightness.dark),
      );
}
