import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_theme.dart';

/// Real product screenshot inside a crisp Phone or Browser device frame
/// with Matrix4 perspective and soft shadows.
class DeviceFrame extends StatelessWidget {
  final String assetPath;
  final bool isPhone;
  final double? width;
  final double? height;
  final int cacheWidth;
  final double rotateX;
  final double rotateY;
  final bool isDarkChrome;

  const DeviceFrame({
    super.key,
    required this.assetPath,
    this.isPhone = false,
    this.width,
    this.height,
    this.cacheWidth = 1200,
    this.rotateX = 0.0,
    this.rotateY = 0.0,
    this.isDarkChrome = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = isPhone ? 26.0 : 18.0;
    final chromeColor =
        isDarkChrome ? LandingTheme.inkNavy : LandingTheme.surface;
    final borderColor =
        isDarkChrome ? LandingTheme.whiteHairline : LandingTheme.hairline;

    final frame = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: chromeColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: LandingTheme.shadowTight,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
          BoxShadow(
            color: LandingTheme.shadowWide,
            blurRadius: 42,
            offset: Offset(0, 20),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: isPhone ? 22 : 28,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: borderColor, width: 1),
              ),
            ),
            child: Row(
              children: [
                if (isPhone)
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 34,
                        height: 4,
                        decoration: BoxDecoration(
                          color: borderColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  )
                else ...[
                  _dot(LandingTheme.coral),
                  const SizedBox(width: 5),
                  _dot(LandingTheme.emerald),
                  const SizedBox(width: 5),
                  _dot(LandingTheme.azure),
                ],
              ],
            ),
          ),
          Expanded(
            child: Image.asset(
              assetPath,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              cacheWidth: cacheWidth,
              errorBuilder: (_, __, ___) => Container(
                color: LandingTheme.coolWhite,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.devices_rounded,
                  color: LandingTheme.ink3,
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (rotateX == 0.0 && rotateY == 0.0) return frame;

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..rotateX(rotateX)
        ..rotateY(rotateY),
      child: frame,
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Animated callout badge with highlight ring and optional tap indicator.
class Callout extends StatelessWidget {
  final String label;
  final Color accent;
  final bool showTapIndicator;

  const Callout({
    super.key,
    required this.label,
    this.accent = LandingTheme.azure,
    this.showTapIndicator = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: LandingTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: LandingTheme.shadowTight,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: LandingTheme.inkNavy,
              ),
            ),
          ),
          if (showTapIndicator) ...[
            const SizedBox(width: 6),
            Icon(Icons.touch_app_rounded, size: 14, color: accent),
          ],
        ],
      ),
    );
  }
}

/// Masked line-by-line headline reveal (about 600ms, 40ms stagger, once).
class KineticHeadline extends StatelessWidget {
  final List<Widget> lines;
  final Animation<double>? progress;
  final bool disableAnimations;
  final CrossAxisAlignment crossAxisAlignment;

  const KineticHeadline({
    super.key,
    required this.lines,
    required this.progress,
    this.disableAnimations = false,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(lines.length, (i) {
        final line = lines[i];
        if (disableAnimations || progress == null) return line;
        final start = (i * 0.08).clamp(0.0, 0.45);
        final end = (start + 0.72).clamp(0.0, 1.0);
        final anim = CurvedAnimation(
          parent: progress!,
          curve: Interval(start, end, curve: LandingTheme.ease),
        );
        return ClipRect(
          child: AnimatedBuilder(
            animation: anim,
            builder: (context, child) => FractionalTranslation(
              translation: Offset(0, 1.0 - anim.value),
              child: child,
            ),
            child: line,
          ),
        );
      }),
    );
  }
}

/// Full-bleed colour block section with 1280px centred container.
class ColourBlockSection extends StatelessWidget {
  final Color? backgroundColor;
  final Gradient? backgroundGradient;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const ColourBlockSection({
    super.key,
    this.backgroundColor,
    this.backgroundGradient,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 96),
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        gradient: backgroundGradient,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: LandingTheme.maxContentWidth,
          ),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Scroll-progress helper reading a ValueNotifier<double> without setState per frame.
class ScrollProgress extends StatelessWidget {
  final ValueNotifier<double> scrollOffset;
  final double startOffset;
  final double range;
  final Widget Function(BuildContext context, double progress) builder;

  const ScrollProgress({
    super.key,
    required this.scrollOffset,
    this.startOffset = 0.0,
    this.range = 600.0,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: scrollOffset,
      builder: (context, offset, _) {
        final p = ((offset - startOffset) / range).clamp(0.0, 1.0);
        return builder(context, LandingTheme.ease.transform(p));
      },
    );
  }
}

/// Word-by-word scroll-highlighted statement block.
class WordScrollHighlight extends StatelessWidget {
  final String text;
  final double progress;
  final TextStyle style;
  final Color activeColor;
  final Color inactiveColor;

  const WordScrollHighlight({
    super.key,
    required this.text,
    required this.progress,
    required this.style,
    this.activeColor = LandingTheme.inkNavy,
    this.inactiveColor = const Color(0x4D0B1440),
  });

  @override
  Widget build(BuildContext context) {
    final words = text.split(' ');
    final activeCount = (words.length * progress.clamp(0.0, 1.0)).ceil();
    return Text.rich(
      TextSpan(
        children: List.generate(words.length, (i) {
          final isLit = i < activeCount;
          return TextSpan(
            text: i == words.length - 1 ? words[i] : '${words[i]} ',
            style: style.copyWith(
              color: isLit ? activeColor : inactiveColor,
            ),
          );
        }),
      ),
    );
  }
}

/// Marquee strip of the app's real category names with the app's own Material Icons.
class LandingMarquee extends StatefulWidget {
  final bool disableAnimations;

  const LandingMarquee({
    super.key,
    this.disableAnimations = false,
  });

  static const List<(String, IconData)> items = [
    ('Food & Drink', Icons.restaurant_rounded),
    ('Rent & Home', Icons.home_rounded),
    ('Groceries', Icons.shopping_cart_rounded),
    ('Travel', Icons.flight_rounded),
    ('Fuel', Icons.local_gas_station_rounded),
    ('Bills & Utilities', Icons.bolt_rounded),
    ('Shopping', Icons.shopping_bag_rounded),
    ('Entertainment', Icons.movie_rounded),
    ('Health', Icons.medical_services_rounded),
    ('Gifts', Icons.card_giftcard_rounded),
    ('Subscriptions', Icons.autorenew_rounded),
  ];

  @override
  State<LandingMarquee> createState() => _LandingMarqueeState();
}

class _LandingMarqueeState extends State<LandingMarquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    );
    if (!widget.disableAnimations) {
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in LandingMarquee.items)
          Container(
            margin: const EdgeInsets.only(right: 28),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: LandingTheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: LandingTheme.hairline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.$2, size: 18, color: LandingTheme.azure),
                const SizedBox(width: 8),
                Text(
                  item.$1,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontBody,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: LandingTheme.inkNavy,
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    if (widget.disableAnimations) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: row,
      );
    }

    return RepaintBoundary(
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
            return FractionalTranslation(
              translation: Offset(-_ctrl.value * 0.5, 0),
              child: child,
            );
          },
          child: OverflowBox(
            maxWidth: double.infinity,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [row, row],
            ),
          ),
        ),
      ),
    );
  }
}
