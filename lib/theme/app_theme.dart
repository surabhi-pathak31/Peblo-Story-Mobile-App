import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Peblo brand palette — vibrant, warm, and high-contrast so it reads
/// well for young children on small/mid-range screens.
class PebloColors {
  static const Color purple = Color(0xFF6C4AB6); // primary / buddy
  static const Color purpleDark = Color(0xFF4E2F8F);
  static const Color sunYellow = Color(0xFFFFC94D); // CTA button
  static const Color teal = Color(0xFF2EC4B6); // success / correct
  static const Color coral = Color(0xFFFF6F61); // wrong / alert (gentle, not scary)
  static const Color cream = Color(0xFFFFF8EC); // card background
  static const Color skyTop = Color(0xFF8E6FE0);
  static const Color skyBottom = Color(0xFFB7A0F0);
  static const Color ink = Color(0xFF362759); // primary text
}

class PebloTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.baloo2TextTheme(base.textTheme).apply(
      bodyColor: PebloColors.ink,
      displayColor: PebloColors.ink,
    );
    return base.copyWith(
      scaffoldBackgroundColor: PebloColors.skyTop,
      textTheme: textTheme,
      colorScheme: base.colorScheme.copyWith(
        primary: PebloColors.purple,
        secondary: PebloColors.sunYellow,
      ),
      splashFactory: InkRipple.splashFactory,
    );
  }
}
