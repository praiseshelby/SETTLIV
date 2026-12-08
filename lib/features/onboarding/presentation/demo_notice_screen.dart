import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/profile/experience_mode.dart';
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
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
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

  Future<void> _enterDemo() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    DemoSession.markEnteredDemo();
    await ref.read(authStateProvider.notifier).enterGuestMode();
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
        body: SafeArea(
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
