import 'package:flutter/material.dart';

/// Light-only "Pearl" design tokens for the desktop-web landing experience.
class LandingPalette {
  LandingPalette._();

  static const Color background = Color(0xFFF5F3EE);
  static const Color ink = Color(0xFF0E1116);
  static const Color secondaryInk = Color(0xFF4A5160);
  static const Color tertiaryInk = Color(0xFF7A8090);
  static const Color hairline = Color(0x140E1116); // ink at 8%
  static const Color glassFill = Color(0xB3FFFFFF); // white at 70%
  static const Color solidFill = Color(0xFFFFFFFF);
  static const Color emerald = Color(0xFF0E9F6E);
  static const Color coral = Color(0xFFE5533D);
  static const Color white = Color(0xFFFFFFFF);

  static const double maxContentWidth = 1200.0;
  static const double radiusCard = 20.0;
  static const double radiusStage = 28.0;
  static const Cubic ease = Cubic(0.22, 1.0, 0.36, 1.0);
}
