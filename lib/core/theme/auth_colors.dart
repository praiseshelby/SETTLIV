import 'package:flutter/material.dart';

/// Deployed landing site URL. Leave empty until deployed; when non-empty,
/// the desktop-web Auth screen shows a "Back to home" link.
const String kLandingUrl = '';

/// Colour tokens for the Auth screen, mirroring SITE SPEC v2 in PLAN.md.
class AuthColors {
  const AuthColors._();

  static const Color transparent = Color(0x00000000);
  static const Color black = Color(0xFF000000);

  static const Color ink900 = Color(0xFF0B1230);
  static const Color ink800 = Color(0xFF121B45);
  static const Color ink700 = Color(0xFF1A2556);
  static const Color ink700Glass = Color(0x991A2556);

  static const Color paper = Color(0xFFF2F5FA);
  static const Color white = Color(0xFFF7FAFF);
  static const Color text2OnDark = Color(0xFFB3BCD6);
  static const Color text2OnPaper = Color(0xFF4A5573);

  static const Color emerald = Color(0xFF19E3A1);
  static const Color emeraldDeep = Color(0xFF0AA878);
  static const Color emeraldDisabled = Color(0x6619E3A1);
  static const Color emeraldFocusRing = Color(0x3319E3A1);

  static const Color coral = Color(0xFFFF6A55);
  static const Color errorOnPaper = Color(0xFFC9382A);

  static const Color hairlineDark = Color(0x24F7FAFF);
  static const Color hairlinePaper = Color(0x1F0B1230);

  static const Color glowEmerald = Color(0x2419E3A1);
  static const Color glowCoral = Color(0x1AFF6A55);
}
