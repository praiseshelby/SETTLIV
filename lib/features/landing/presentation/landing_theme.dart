import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Unified theme tokens for all desktop-web landing routes (/, /features, /about),
/// derived from the app's light theme tokens + Prompt 18 Direction B palette.
class LandingTheme {
  LandingTheme._();

  // Core cool-white & punchy Direction B colours
  static const Color coolWhite = Color(0xFFF4F8FF);
  static const Color surface = AppColors.lightSurfaceSolid; // #FFFFFF
  static const Color inkNavy = Color(0xFF0B1440);
  static const Color ink2 = Color(0xFF3E4A6B);
  static const Color ink3 = Color(0xFF6B7799);

  static const Color azure = Color(0xFF1E6BFF);
  static const Color azurePressed = Color(0xFF1553C7);
  static const Color cyan = Color(0xFF00B8FF);
  static const Color emerald = Color(0xFF12B886);
  static const Color coral = Color(0xFFFF5C47);

  // Derived surface tints
  static const Color azureTint = AppColors.lightAuroraBlue; // #E4EEFF
  static const Color mintTint = Color(0xFFE3F9F1);
  static const Color hairline = Color(0x140B1440);
  static const Color whiteHairline = Color(0x33FFFFFF);
  static const Color navGlass = Color(0xD9FFFFFF); // ~85% white
  static const Color navSolid = surface;

  // Shadows (azure/navy-tinted, soft)
  static const Color shadowTight = Color(0x140B1440);
  static const Color shadowWide = Color(0x1A1E6BFF);

  static const LinearGradient azureCyanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [azure, cyan],
  );

  // Geometry & Motion
  static const double maxContentWidth = 1280.0;
  static const double navHeight = 72.0;
  static const double navHeightCondensed = 64.0;
  static const double radiusField = 12.0;
  static const double radiusButton = 14.0;
  static const double radiusCard = 20.0;
  static const double radiusStage = 28.0;
  static const Cubic ease = Cubic(0.22, 1.0, 0.36, 1.0);
}
