import 'package:flutter/material.dart';

/// Deployed landing site URL. Leave empty until deployed; when non-empty,
/// the desktop-web Auth screen shows a "Back to home" link.
const String kLandingUrl = '';

/// Colour tokens for the Auth screen, mirroring SITE SPEC v2 in PLAN.md.
class AuthColors {
  const AuthColors._();

  static const Color transparent = Color(0x00000000);
  static const Color black = Color(0xFF000000);

  static const Color ink900 = Color(0xFF08090D);
  static const Color ink800 = Color(0xFF0E1016);
  static const Color ink700 = Color(0xFF151823);
  static const Color ink700Glass = Color(0xEB151823);

  static const Color paper = Color(0xFFEDEFF3);
  static const Color white = Color(0xFFF4F6FA);
  static const Color text2OnDark = Color(0xFF9AA3B5);
  static const Color text2OnPaper = Color(0xFF424B5E);

  static const Color emerald = Color(0xFF19E3A1);
  static const Color emeraldDeep = Color(0xFF0AA878);
  static const Color emeraldDisabled = Color(0x6619E3A1);
  static const Color emeraldFocusRing = Color(0x3319E3A1);

  static const Color coral = Color(0xFFFF6A55);
  static const Color errorOnPaper = Color(0xFFC9382A);

  static const Color hairlineDark = Color(0x14FFFFFF);
  static const Color hairlinePaper = Color(0x1F0B0D14);

  static const Color glowEmerald = Color(0x3319E3A1);
  static const Color glowCoral = Color(0x26FF6A55);
}
