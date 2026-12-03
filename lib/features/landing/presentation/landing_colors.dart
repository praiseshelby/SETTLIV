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

  // Neutral graphite dark theme tokens for Auth screen dark mode
  static const Color darkBackground = Color(0xFF0B0D11);
  static const Color darkSurface = Color(0xFF101319);
  static const Color darkHairline = Color(0x12FFFFFF); // white at 7%
  static const Color darkInk = Color(0xFFF3F6FA);
  static const Color darkInk2 = Color(0xFFA0AEC0);
  static const Color darkInk3 = Color(0xFF6E7C91);
  static const Color darkRadialGlow = Color(0x0AFFFFFF); // white at <=4%
  static const Color darkAzureField = Color(0x0F1F6FEB); // azure at <=6%
  static const Color darkRingHairline = Color(0x2EFFFFFF); // white 18%
  static const Color lightRingHairline = Color(0x59FFFFFF); // white 35%
}
