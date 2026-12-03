import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_colors.dart';
import 'landing_theme.dart';

/// Procedurally generated static grain tile (64x64 RGBA = ~16KB), cached once.
class LandingGrainCache {
  LandingGrainCache._();

  static ui.Image? _cached;
  static Future<ui.Image>? _pending;

  static Future<ui.Image> getTile() {
    if (_cached != null) return Future.value(_cached!);
    if (_pending != null) return _pending!;

    const size = 64;
    final bytes = Uint8List(size * size * 4);
    final rng = math.Random(1516);
    for (var i = 0; i < size * size; i++) {
      final v = rng.nextBool() ? 255 : 11;
      final idx = i * 4;
      bytes[idx] = v;
      bytes[idx + 1] = v;
      bytes[idx + 2] = v;
      bytes[idx + 3] = 8; // ~3% opacity
    }

    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      bytes,
      size,
      size,
      ui.PixelFormat.rgba8888,
      (img) {
        _cached = img;
        completer.complete(img);
      },
    );
    _pending = completer.future;
    return _pending!;
  }
}

/// Static 3% grain overlay drawn once from the cached procedural tile.
class LandingStageGrainOverlay extends StatefulWidget {
  const LandingStageGrainOverlay({super.key});

  @override
  State<LandingStageGrainOverlay> createState() =>
      _LandingStageGrainOverlayState();
}

class _LandingStageGrainOverlayState extends State<LandingStageGrainOverlay> {
  ui.Image? _tile;

  @override
  void initState() {
    super.initState();
    LandingGrainCache.getTile().then((img) {
      if (mounted) setState(() => _tile = img);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_tile == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _GrainTilePainter(tile: _tile!),
        ),
      ),
    );
  }
}

class _GrainTilePainter extends CustomPainter {
  final ui.Image tile;

  const _GrainTilePainter({required this.tile});

  @override
  void paint(Canvas canvas, Size size) {
    final shader = ImageShader(
      tile,
      TileMode.repeated,
      TileMode.repeated,
      Float64List.fromList([
        1, 0, 0, 0,
        0, 1, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1,
      ]),
    );
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _GrainTilePainter oldDelegate) {
    return oldDelegate.tile != tile;
  }
}

/// Reusable craft glass pane with consistent top-left light source:
/// 1px inner top highlight (white 60%), 1px outer hairline, faint inner gradient,
/// and two-layer azure-tinted shadow (tight 4px @ 10% + wide 40px @ 8%).
class LandingGlassPane extends StatelessWidget {
  final double? width;
  final double? height;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const LandingGlassPane({
    super.key,
    this.width,
    this.height,
    this.radius = LandingPalette.radiusCard,
    this.padding = EdgeInsets.zero,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            LandingColors.glassInnerTop,
            LandingColors.glassInnerBottom,
          ],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: LandingColors.hairline, width: 1),
        boxShadow: const [
          BoxShadow(
            color: LandingColors.shadowTight,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
          BoxShadow(
            color: LandingColors.shadowWide,
            blurRadius: 40,
            offset: Offset(0, 18),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(padding: padding, child: child),
          // 1px inner top highlight (white 60%) for top-left light source
          Positioned(
            top: 0,
            left: 12,
            right: 12,
            height: 1,
            child: const ColoredBox(color: LandingColors.glassTopHighlight),
          ),
        ],
      ),
    );
  }
}

/// Line-by-line masked slide-up reveal (40ms stagger, ~600ms, cubic(0.22,1,0.36,1)).
/// Falls back to a static composition when [disableAnimations] is true.
class LandingMaskedLines extends StatelessWidget {
  final List<Widget> lines;
  final Animation<double>? progress;
  final bool disableAnimations;
  final CrossAxisAlignment crossAxisAlignment;

  const LandingMaskedLines({
    super.key,
    required this.lines,
    required this.progress,
    required this.disableAnimations,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(lines.length, (i) {
        final line = lines[i];
        if (disableAnimations || progress == null) {
          return line;
        }
        final start = (i * 0.08).clamp(0.0, 0.45);
        final end = (start + 0.72).clamp(0.0, 1.0);
        final anim = CurvedAnimation(
          parent: progress!,
          curve: Interval(start, end, curve: LandingPalette.ease),
        );
        return ClipRect(
          child: AnimatedBuilder(
            animation: anim,
            builder: (context, child) {
              return FractionalTranslation(
                translation: Offset(0, 1.0 - anim.value),
                child: child,
              );
            },
            child: line,
          ),
        );
      }),
    );
  }
}

/// Craft section header with oversized Sora index numeral behind the 56-64px title.
class LandingSectionHeader extends StatelessWidget {
  final String indexNumeral;
  final String eyebrow;
  final String title;
  final String? accentPhrase;
  final String subtitle;
  final Animation<double>? reveal;
  final bool disableAnimations;

  const LandingSectionHeader({
    super.key,
    required this.indexNumeral,
    required this.eyebrow,
    required this.title,
    this.accentPhrase,
    required this.subtitle,
    this.reveal,
    this.disableAnimations = false,
  });

  @override
  Widget build(BuildContext context) {
    const titleStyle = TextStyle(
      fontFamily: AppTypography.fontBrand,
      fontFamilyFallback: AppTypography.brandFallback,
      fontSize: 56,
      fontWeight: FontWeight.w700,
      color: LandingColors.ink,
      letterSpacing: -1.6,
      height: 1.04,
    );

    Widget titleWidget = Text(title, style: titleStyle);
    if (accentPhrase != null && title.contains(accentPhrase!)) {
      final parts = title.split(accentPhrase!);
      titleWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (parts.first.trim().isNotEmpty)
            Text(parts.first.trimRight(), style: titleStyle),
          ShaderMask(
            shaderCallback: (bounds) =>
                LandingColors.heroGradient.createShader(bounds),
            blendMode: BlendMode.srcIn,
            child: Text(accentPhrase!, style: titleStyle),
          ),
          if (parts.length > 1 && parts[1].trim().isNotEmpty)
            Text(parts[1].trimLeft(), style: titleStyle),
        ],
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -36,
          left: -8,
          child: IgnorePointer(
            child: Text(
              indexNumeral,
              style: const TextStyle(
                fontFamily: AppTypography.fontHeading,
                fontSize: 120,
                fontWeight: FontWeight.w800,
                color: LandingColors.indexNumeral,
                letterSpacing: -4.0,
                height: 1.0,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              eyebrow.toUpperCase(),
              style: const TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: LandingColors.azure,
                letterSpacing: 0.96, // +8%
              ),
            ),
            const SizedBox(height: 12),
            LandingMaskedLines(
              lines: [titleWidget],
              progress: reveal,
              disableAnimations: disableAnimations,
            ),
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: AppTypography.fontBody,
                  fontSize: 22,
                  fontWeight: FontWeight.w400,
                  color: LandingColors.ink2,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
