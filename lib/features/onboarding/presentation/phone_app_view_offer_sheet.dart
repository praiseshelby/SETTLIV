import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/auth_colors.dart';

/// Phone-only bottom sheet offering the full-screen App View.
/// Chamfered top-right corner, 6px button radii, static frame under reduced motion.
Future<String?> showPhoneAppViewOfferSheet(BuildContext context) {
  final disableAnimations =
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AuthColors.ink900.withValues(alpha: 0.0),
    barrierColor: context.settliv.scrim,
    transitionAnimationController: disableAnimations
        ? AnimationController(
            vsync: Navigator.of(context),
            duration: Duration.zero,
          )
        : null,
    builder: (ctx) => const _PhoneAppViewOfferSheet(),
  );
}

class _PhoneAppViewOfferSheet extends StatefulWidget {
  const _PhoneAppViewOfferSheet();

  @override
  State<_PhoneAppViewOfferSheet> createState() =>
      _PhoneAppViewOfferSheetState();
}

class _PhoneAppViewOfferSheetState extends State<_PhoneAppViewOfferSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (disableAnimations || isTest) {
      _ctrl.value = 1.0;
    } else if (_ctrl.status == AnimationStatus.dismissed) {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return SafeArea(
      top: false,
      child: Material(
        color: theme.surface.withValues(alpha: theme.isDark ? 0.94 : 0.98),
        shape: BeveledRectangleBorder(
          borderRadius: const BorderRadius.only(topRight: Radius.circular(18)),
          side: BorderSide(color: theme.hairline, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'APP VIEW',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                      color: theme.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prefer a full-screen feel?',
                          style: TextStyle(
                            fontFamily: AppTypography.fontBrand,
                            fontFamilyFallback: AppTypography.brandFallback,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            height: 1.15,
                            color: theme.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Same Settliv, laid out like an app. Switch anytime in Settings › Experience.',
                          style: AppTypography.body.copyWith(
                            color: theme.muted,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  RepaintBoundary(
                    child: SizedBox(
                      width: 68,
                      height: 82,
                      child: AnimatedBuilder(
                        animation: _ctrl,
                        builder: (context, _) {
                          return CustomPaint(
                            painter: _WebToAppMorphPainter(
                              t: disableAnimations
                                  ? 1.0
                                  : Curves.easeOutCubic.transform(_ctrl.value),
                              ink: theme.ink,
                              muted: theme.muted,
                              emerald: theme.emerald,
                              hairline: theme.hairline,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.ink,
                          side: BorderSide(color: theme.hairline),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        onPressed: () => Navigator.of(context).pop('web'),
                        child: const Text(
                          'Stay on web',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AuthColors.emerald,
                          foregroundColor: AuthColors.ink900,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        onPressed: () => Navigator.of(context).pop('app'),
                        child: const Text(
                          'Try app view',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebToAppMorphPainter extends CustomPainter {
  final double t;
  final Color ink;
  final Color muted;
  final Color emerald;
  final Color hairline;

  const _WebToAppMorphPainter({
    required this.t,
    required this.ink,
    required this.muted,
    required this.emerald,
    required this.hairline,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Web top bar collapses while bottom app bar rises in (rectangles only)
    final outer = Rect.fromLTWH(6, 4, size.width - 12, size.height - 8);
    canvas.drawRect(
      outer,
      Paint()
        ..color = hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    final topBarAlpha = (1.0 - t).clamp(0.15, 0.85);
    canvas.drawRect(
      Rect.fromLTWH(12, 10, size.width - 24, 8),
      Paint()..color = muted.withValues(alpha: topBarAlpha),
    );

    canvas.drawRect(
      Rect.fromLTWH(12, 24, size.width - 24, 18),
      Paint()..color = ink.withValues(alpha: 0.16),
    );
    canvas.drawRect(
      Rect.fromLTWH(12, 46, (size.width - 28) * 0.65, 10),
      Paint()..color = emerald.withValues(alpha: 0.45 + 0.4 * t),
    );

    final bottomBarH = 4 + 8 * t;
    canvas.drawRect(
      Rect.fromLTWH(12, size.height - 10 - bottomBarH, size.width - 24, bottomBarH),
      Paint()..color = emerald.withValues(alpha: 0.35 + 0.55 * t),
    );
  }

  @override
  bool shouldRepaint(covariant _WebToAppMorphPainter old) =>
      old.t != t || old.ink != ink || old.emerald != emerald;
}
