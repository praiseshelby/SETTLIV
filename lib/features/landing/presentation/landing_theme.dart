import 'package:flutter/material.dart';
import 'landing_colors.dart';

/// Design tokens and geometry for the desktop-web landing experience.
/// All colours are sourced from [LandingColors].
class LandingPalette {
  LandingPalette._();

  static const Color background = LandingColors.background;
  static const Color surface = LandingColors.surface;
  static const Color ink = LandingColors.ink;
  static const Color secondaryInk = LandingColors.ink2;
  static const Color tertiaryInk = LandingColors.ink3;
  static const Color hairline = LandingColors.hairline;
  static const Color glassFill = LandingColors.navGlass;
  static const Color solidFill = LandingColors.navSolid;
  static const Color azure = LandingColors.azure;
  static const Color azurePressed = LandingColors.azurePressed;
  static const Color cyan = LandingColors.cyan;
  static const Color emerald = LandingColors.emerald;
  static const Color coral = LandingColors.coral;
  static const Color white = LandingColors.surface;

  static const double maxContentWidth = 1280.0;
  static const double radiusCard = 20.0;
  static const double radiusStage = 28.0;
  static const Cubic ease = Cubic(0.22, 1.0, 0.36, 1.0);
}
