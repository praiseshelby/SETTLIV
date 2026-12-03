import 'package:flutter/material.dart';

/// Single source of truth for all desktop-web landing, Explore, and footer colours.
class LandingColors {
  LandingColors._();

  static const Color background = Color(0xFFF6F9FC);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color azureTint = Color(0xFFE3EEFF);
  static const Color mintTint = Color(0xFFDDF6EC);
  static const Color coralTint = Color(0xFFFFEAE6);

  static const Color ink = Color(0xFF0B1B33);
  static const Color ink2 = Color(0xFF4B5B73);
  static const Color ink3 = Color(0xFF8493A8);

  /// Ink at 8% opacity.
  static const Color hairline = Color(0x140B1B33);

  /// Ink at 5% opacity for the subtle 64px hero background grid.
  static const Color gridHairline = Color(0x0D0B1B33);

  /// Ink at 7% opacity for oversized Sora section index numerals.
  static const Color indexNumeral = Color(0x120B1B33);

  static const Color azure = Color(0xFF1F6FEB);
  static const Color azurePressed = Color(0xFF1553C7);
  static const Color cyan = Color(0xFF19C3E6);

  static const Color emerald = Color(0xFF12B886);
  static const Color coral = Color(0xFFFF6B57);

  /// Nav bar glass fill (white at ~78% opacity).
  static const Color navGlass = Color(0xC7FFFFFF);
  static const Color navSolid = surface;

  /// White at 20% opacity for the 1px inner hairline on stage panels.
  static const Color stageInnerHairline = Color(0x33FFFFFF);

  /// White at 60% opacity for the 1px top-left inner highlight on glass panes.
  static const Color glassTopHighlight = Color(0x99FFFFFF);

  /// White at 92% / 78% for subtle glass pane inner gradients.
  static const Color glassInnerTop = Color(0xEBFFFFFF);
  static const Color glassInnerBottom = Color(0xC7F6F9FC);

  /// Two-layer azure-tinted shadows (tight 4px @ ~10%, wide 40px @ ~8%).
  static const Color shadowTight = Color(0x1A1F6FEB);
  static const Color shadowWide = Color(0x141F6FEB);
  static const Color stageShadow = Color(0x1F1F6FEB);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [azure, cyan],
  );
}
