import 'package:flutter/material.dart';

import '../branding/readen_colors.dart';

abstract final class ReadenTheme {
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: ReadenColors.knowledgeTeal,
          brightness: Brightness.light,
          surface: ReadenColors.warmIvory,
        ).copyWith(
          primary: ReadenColors.midnightNavy,
          onPrimary: Colors.white,
          secondary: ReadenColors.knowledgeTeal,
          onSecondary: Colors.white,
          tertiary: ReadenColors.softGold,
          onTertiary: ReadenColors.midnightNavy,
          surface: ReadenColors.warmIvory,
          onSurface: ReadenColors.graphite,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: ReadenColors.warmIvory,
      appBarTheme: const AppBarTheme(
        backgroundColor: ReadenColors.warmIvory,
        foregroundColor: ReadenColors.midnightNavy,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0x14727780)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: ReadenColors.knowledgeTeal.withValues(alpha: 0.16),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Color(0xFFFDFBF7),
        indicatorColor: Color(0x2A20A69A),
      ),
    );
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: ReadenColors.knowledgeTeal,
          brightness: Brightness.dark,
        ).copyWith(
          primary: ReadenColors.knowledgeTeal,
          secondary: ReadenColors.softGold,
          surface: ReadenColors.midnightNavy,
          onSurface: const Color(0xFFF4F2ED),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: ReadenColors.midnightNavy,
      cardTheme: CardThemeData(
        color: const Color(0xFF18283B),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
