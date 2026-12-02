import 'package:flutter/material.dart';

/// Single source of truth for all desktop-web landing, Explore, and footer colours.
class LandingColors {
  LandingColors._();

  static const Color background = Color(0xFFF6F9FC);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color azureTint = Color(0xFFE3EEFF);
  static const Color mintTint = Color(0xFFDDF6EC);

  static const Color ink = Color(0xFF0B1B33);
  static const Color ink2 = Color(0xFF4B5B73);
  static const Color ink3 = Color(0xFF8493A8);

  /// Ink at 8% opacity.
  static const Color hairline = Color(0x140B1B33);

  /// Ink at 5% opacity for the subtle 64px hero background grid.
  static const Color gridHairline = Color(0x0D0B1B33);

  static const Color azure = Color(0xFF1F6FEB);
  static const Color azurePressed = Color(0xFF1553C7);
  static const Color cyan = Color(0xFF19C3E6);

  static const Color emerald = Color(0xFF12B886);
  static const Color coral = Color(0xFFFF6B57);

  /// Nav bar glass fill (white at ~78% opacity).
  static const Color navGlass = Color(0xC7FFFFFF);
  static const Color navSolid = surface;

  /// White at 20% opacity for the 1px inner hairline on the hero stage.
  static const Color stageInnerHairline = Color(0x33FFFFFF);

  /// Soft azure-tinted shadow (alpha <= 12%).
  static const Color stageShadow = Color(0x1F1F6FEB);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [azure, cyan],
  );
}
