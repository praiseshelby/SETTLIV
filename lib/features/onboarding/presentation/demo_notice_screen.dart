import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/profile/experience_mode.dart';
import '../../../data/repositories/in_memory_app_repository.dart';
import '../../../core/auth/demo_session_stub.dart'
    if (dart.library.js_interop) '../../../core/auth/demo_session_web.dart';
import '../../../core/auth/oauth_web_helper_stub.dart'
    if (dart.library.js_interop) '../../../core/auth/oauth_web_helper_web.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/auth_colors.dart';

/// Full-screen, theme-aware Demo Notice screen shown before entering explore
/// mode from any external or signed-out entry point.
class DemoNoticeScreen extends ConsumerStatefulWidget {
  final String? fromLocation;

  const DemoNoticeScreen({super.key, this.fromLocation});

  @override
  ConsumerState<DemoNoticeScreen> createState() => _DemoNoticeScreenState();
}

class _DemoNoticeScreenState extends ConsumerState<DemoNoticeScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _ctrl;
  late final AnimationController _bgIntroCtrl;
  Timer? _sweepTimer;
  double _sweepPhase = 0.0;
  bool _appResumed = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bgIntroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
  }

  void _ensureSweepTimer(bool disableAnimations, bool isTest) {
    if (disableAnimations || isTest) {
      _sweepTimer?.cancel();
      _sweepTimer = null;
      return;
    }
    if (_sweepTimer != null) return;
    // 9s cycle, capped at ~30fps (33ms interval)
    _sweepTimer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (!mounted || !_appResumed) return;
      if (!TickerMode.of(context)) return;
      setState(() {
        _sweepPhase = (_sweepPhase + 33.0 / 9000.0) % 1.0;
      });
    });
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
      _bgIntroCtrl.value = 1.0;
    } else if (_ctrl.status == AnimationStatus.dismissed) {
      _ctrl.forward().whenComplete(() {
        if (mounted && _bgIntroCtrl.status == AnimationStatus.dismissed) {
          _bgIntroCtrl.forward();
        }
      });
    }
    _ensureSweepTimer(disableAnimations, isTest);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sweepTimer?.cancel();
    _ctrl.dispose();
    _bgIntroCtrl.dispose();
    super.dispose();
  }

  Future<void> _enterDemo() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    DemoSession.markEnteredDemo();
    await ref.read(authStateProvider.notifier).enterGuestMode();
    await ref.read(appStateProvider.notifier).reseedDemoFresh();
    if (!mounted) return;
    final dest = widget.fromLocation;
    if (dest != null &&
        dest.startsWith('/') &&
        !dest.startsWith('/welcome') &&
        !dest.startsWith('/signin') &&
        !dest.startsWith('/signup') &&
        !dest.startsWith('/demo-notice')) {
      context.go(dest);
    } else {
      context.go('/');
    }
  }

  Future<void> _createAccount() async {
    if (_submitting) return;
    DemoSession.clearEnteredDemo();
    await ref.read(experienceModeProvider.notifier).resetOnExit();
    await ref.read(authStateProvider.notifier).exitGuestMode();
    if (mounted) context.go('/signup');
  }

  Future<void> _backToHome() async {
    DemoSession.clearEnteredDemo();
    await ref.read(experienceModeProvider.notifier).resetOnExit();
    if (!mounted) return;
    if (kIsWeb) {
      navigateToLandingRoot();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/signin');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;
    final isDark = theme.isDark;
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final bg = isDark ? AuthColors.ink900 : AuthColors.paper;
    final cardSurface = isDark ? AuthColors.ink700Glass : AuthColors.white;
    final cardBorder =
        isDark ? AuthColors.hairlineDark : AuthColors.hairlinePaper;
    final inkColor = isDark ? AuthColors.white : AuthColors.ink900;
    final mutedColor =
        isDark ? AuthColors.text2OnDark : AuthColors.text2OnPaper;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): _enterDemo,
        const SingleActivator(LogicalKeyboardKey.numpadEnter): _enterDemo,
      },
      child: Scaffold(
        backgroundColor: bg,
        body: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _bgIntroCtrl,
                  builder: (context, child) {
                    final bt = Curves.easeOutCubic.transform(_bgIntroCtrl.value);
                    return Opacity(
                      opacity: bt,
                      child: Transform.translate(
                        offset: disableAnimations
                            ? Offset.zero
                            : Offset(0, 8 * (1 - bt)),
                        child: child,
                      ),
                    );
                  },
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _DemoNoticeBgPainter(
                        isDark: isDark,
                        emerald: theme.emerald,
                        coral: theme.coral,
                        lineBase: isDark ? AuthColors.white : AuthColors.ink900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!disableAnimations)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _DemoNoticeSweepPainter(
                        phase: _sweepPhase,
                        isDark: isDark,
                        emerald: theme.emerald,
                      ),
                    ),
                  ),
                ),
              ),
            SafeArea(
              child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, child) {
                    final t = Curves.easeOutCubic.transform(_ctrl.value);
                    return Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: disableAnimations
                            ? Offset.zero
                            : Offset(0, 10 * (1 - t)),
                        child: child,
                      ),
                    );
                  },
                  child: Material(
                    color: cardSurface,
                    shape: BeveledRectangleBorder(
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(18),
                      ),
                      side: BorderSide(color: cardBorder, width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              RepaintBoundary(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: AnimatedBuilder(
                                    animation: _ctrl,
                                    builder: (context, _) {
                                      return CustomPaint(
                                        painter: _LedgerStepSettlingPainter(
                                          progress: disableAnimations
                                              ? 1.0
                                              : Curves.easeOutCubic
                                                  .transform(_ctrl.value),
                                          emerald: theme.emerald,
                                          coral: theme.coral,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'DEMO LEDGER',
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.4,
                                  color: mutedColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'This is a demo ledger.',
                            style: TextStyle(
                              fontFamily: AppTypography.fontBrand,
                              fontFamilyFallback: AppTypography.brandFallback,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              height: 1.1,
                              color: inkColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Everything inside is sample data on this device. Saving your own, groups and invites need an account.',
                            style: AppTypography.body.copyWith(
                              color: mutedColor,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              autofocus: true,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AuthColors.emerald,
                                foregroundColor: AuthColors.ink900,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              onPressed: _submitting ? null : _enterDemo,
                              child: const Text(
                                'Enter the demo',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              TextButton(
                                onPressed: _createAccount,
                                child: Text(
                                  'Create account instead',
                                  style: AppTypography.caption.copyWith(
                                    color: inkColor,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                    decorationColor: inkColor,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _backToHome,
                                child: Text(
                                  'Back to home',
                                  style: AppTypography.caption.copyWith(
                                    color: mutedColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _LedgerStepSettlingPainter extends CustomPainter {
  final double progress;
  final Color emerald;
  final Color coral;

  const _LedgerStepSettlingPainter({
    required this.progress,
    required this.emerald,
    required this.coral,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 26.0;
    final offset = 4.5 * (1.0 - progress);

    Path slab(double x, double y, double w, double h, double skew) {
      return Path()
        ..moveTo((x + skew) * s, y * s)
        ..lineTo((x + w + skew) * s, y * s)
        ..lineTo((x + w) * s, (y + h) * s)
        ..lineTo(x * s, (y + h) * s)
        ..close();
    }

    canvas.drawPath(
      slab(2 - offset, 3, 20, 8, 2.2),
      Paint()..color = emerald,
    );
    canvas.drawPath(
      slab(2 + offset, 15, 20, 8, -2.2),
      Paint()..color = coral,
    );
  }

  @override
  bool shouldRepaint(covariant _LedgerStepSettlingPainter old) =>
      old.progress != progress || old.emerald != emerald || old.coral != coral;
}

class _DemoNoticeBgPainter extends CustomPainter {
  final bool isDark;
  final Color emerald;
  final Color coral;
  final Color lineBase;

  const _DemoNoticeBgPainter({
    required this.isDark,
    required this.emerald,
    required this.coral,
    required this.lineBase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final clear = lineBase.withValues(alpha: 0.0);

    // 1. Two soft LINEAR light fields (blurred rectangles, <= 12% opacity)
    final emeraldRect = Rect.fromLTWH(w * 0.04, h * 0.06, w * 0.34, h * 0.24);
    canvas.drawRect(
      emeraldRect,
      Paint()
        ..shader = ui.Gradient.linear(
          emeraldRect.topLeft,
          emeraldRect.bottomRight,
          [
            emerald.withValues(alpha: isDark ? 0.11 : 0.09),
            emerald.withValues(alpha: 0.0),
          ],
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 44),
    );

    final coralRect = Rect.fromLTWH(w * 0.62, h * 0.68, w * 0.34, h * 0.24);
    canvas.drawRect(
      coralRect,
      Paint()
        ..shader = ui.Gradient.linear(
          coralRect.bottomRight,
          coralRect.topLeft,
          [
            coral.withValues(alpha: isDark ? 0.10 : 0.08),
            coral.withValues(alpha: 0.0),
          ],
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 44),
    );

    // 2. Ledger floor: 7 hairlines converging toward horizon at ~62% height
    final horizonY = h * 0.62;
    final vanishX = w * 0.5;
    final lineColor = lineBase.withValues(alpha: isDark ? 0.07 : 0.065);
    final floorPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = ui.Gradient.linear(
        Offset(0, horizonY),
        Offset(w, horizonY),
        [
          clear,
          lineColor,
          lineColor,
          clear,
        ],
        const [0.0, 0.18, 0.82, 1.0],
      );

    // Perspective rays from horizon down to bottom edge
    for (int i = -3; i <= 3; i++) {
      final t = i / 3.0;
      final topX = vanishX + t * (w * 0.16);
      final botX = vanishX + t * (w * 0.62);
      canvas.drawLine(Offset(topX, horizonY), Offset(botX, h), floorPaint);
    }

    // 3. Behind-card chamfered plane offset (-28, -28)
    final cardW = math.min(520.0, math.max(0.0, w - 40.0));
    final cardH = math.min(312.0, math.max(0.0, h - 40.0));
    if (cardW > 80 && cardH > 80) {
      final left = (w - cardW) / 2 - 28.0;
      final top = (h - cardH) / 2 - 28.0;
      const chamfer = 18.0;
      final planePath = Path()
        ..moveTo(left, top)
        ..lineTo(left + cardW - chamfer, top)
        ..lineTo(left + cardW, top + chamfer)
        ..lineTo(left + cardW, top + cardH)
        ..lineTo(left, top + cardH)
        ..close();

      canvas.drawPath(
        planePath,
        Paint()..color = lineBase.withValues(alpha: 0.025),
      );
      canvas.drawPath(
        planePath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = lineBase.withValues(alpha: isDark ? 0.10 : 0.08),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DemoNoticeBgPainter old) =>
      old.isDark != isDark ||
      old.emerald != emerald ||
      old.coral != coral ||
      old.lineBase != lineBase;
}

class _DemoNoticeSweepPainter extends CustomPainter {
  final double phase;
  final bool isDark;
  final Color emerald;

  const _DemoNoticeSweepPainter({
    required this.phase,
    required this.isDark,
    required this.emerald,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cardW = math.min(520.0, math.max(0.0, w - 40.0));
    final cardH = math.min(308.0, math.max(0.0, h - 40.0));
    if (cardW <= 80 || cardH <= 80) return;

    final left = (w - cardW) / 2;
    final top = (h - cardH) / 2;
    final sweepX = left - 80.0 + (cardW + 160.0) * phase;
    final highlightColor = emerald.withValues(alpha: isDark ? 0.35 : 0.28);

    final clear = emerald.withValues(alpha: 0.0);
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = ui.Gradient.linear(
        Offset(sweepX - 70, top),
        Offset(sweepX + 70, top),
        [clear, highlightColor, clear],
        const [0.0, 0.5, 1.0],
      );

    canvas.drawLine(
      Offset(left, top),
      Offset(left + cardW - 18.0, top),
      edgePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DemoNoticeSweepPainter old) =>
      old.phase != phase || old.isDark != isDark || old.emerald != emerald;
}
