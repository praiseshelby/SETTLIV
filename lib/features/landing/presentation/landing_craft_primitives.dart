import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_colors.dart';
import 'landing_theme.dart';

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
          const Positioned(
            top: 0,
            left: 12,
            right: 12,
            height: 1,
            child: ColoredBox(color: LandingColors.glassTopHighlight),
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

/// Craft section header without section numbers.
class LandingSectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? accentPhrase;
  final String subtitle;
  final Animation<double>? reveal;
  final bool disableAnimations;

  const LandingSectionHeader({
    super.key,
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

    return Column(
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
            letterSpacing: 0.96,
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
    );
  }
}
