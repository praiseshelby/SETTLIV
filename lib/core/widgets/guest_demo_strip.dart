import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth/auth_provider.dart';
import '../auth/auth_repository.dart';
import '../auth/demo_session_stub.dart'
    if (dart.library.js_interop) '../auth/demo_session_web.dart';
import '../auth/oauth_web_helper_stub.dart'
    if (dart.library.js_interop) '../auth/oauth_web_helper_web.dart';
import '../profile/experience_mode.dart';
import '../theme/app_theme.dart';
import '../theme/auth_colors.dart';

enum GuestDemoStripVariant { mobile, sidebar }

/// Quiet guest-only strip replacing the floating "Back to home" control.
/// Renders ONLY when [authStateProvider] is [AuthGuest]; returns [SizedBox.shrink]
/// for signed-in and signed-out users.
class GuestDemoStrip extends ConsumerWidget {
  final GuestDemoStripVariant variant;

  const GuestDemoStrip({
    super.key,
    this.variant = GuestDemoStripVariant.mobile,
  });

  Future<void> _goHome(WidgetRef ref) async {
    DemoSession.clearEnteredDemo();
    await ref.read(experienceModeProvider.notifier).resetOnExit();
    if (kIsWeb) {
      navigateToLandingRoot();
    } else {
      await launchUrl(
        Uri.parse('https://settliv.vercel.app/'),
        mode: LaunchMode.externalApplication,
      );
    }
  }

  Future<void> _createAccount(BuildContext context, WidgetRef ref) async {
    DemoSession.clearEnteredDemo();
    await ref.read(experienceModeProvider.notifier).resetOnExit();
    await ref.read(authStateProvider.notifier).exitGuestMode();
    if (context.mounted) {
      context.go('/signup');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(authStateProvider);
    if (status is! AuthGuest) {
      return const SizedBox.shrink();
    }

    final theme = context.settliv;
    final tagColor = theme.muted;
    final actionColor = theme.ink;
    final monoStyle = TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      color: tagColor,
      height: 1.0,
    );

    if (variant == GuestDemoStripVariant.sidebar) {
      return Material(
        color: theme.canvas.withValues(alpha: 0.45),
        shape: BeveledRectangleBorder(
          borderRadius: const BorderRadius.only(topRight: Radius.circular(8)),
          side: BorderSide(color: theme.hairline),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              _LedgerStepMini(emerald: theme.emerald, coral: theme.coral),
              const SizedBox(width: 6),
              Text('DEMO', style: monoStyle),
              const Spacer(),
              _StripAction(
                label: 'Home',
                color: actionColor,
                onTap: () => _goHome(ref),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text('·', style: monoStyle),
              ),
              _StripAction(
                label: 'Create account',
                color: theme.isDark ? theme.emerald : AuthColors.emeraldDeep,
                onTap: () => _createAccount(context, ref),
              ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.noScaling,
        ),
        child: Material(
        color: theme.surface.withValues(alpha: theme.isDark ? 0.65 : 0.85),
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: theme.hairline, width: 1),
            ),
          ),
        child: Row(
          children: [
            _LedgerStepMini(emerald: theme.emerald, coral: theme.coral),
            const SizedBox(width: 6),
            Text('DEMO', style: monoStyle),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _StripAction(
                        label: 'Home',
                        color: actionColor,
                        onTap: () => _goHome(ref),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text('·', style: monoStyle),
                      ),
                      _StripAction(
                        label: 'Create account',
                        color: theme.isDark ? theme.emerald : AuthColors.emeraldDeep,
                        onTap: () => _createAccount(context, ref),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
      ),
    );
  }
}

class _StripAction extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _StripAction({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _LedgerStepMini extends StatelessWidget {
  final Color emerald;
  final Color coral;

  const _LedgerStepMini({required this.emerald, required this.coral});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 12,
      height: 12,
      child: CustomPaint(
        painter: _LedgerStepMiniPainter(emerald: emerald, coral: coral),
      ),
    );
  }
}

class _LedgerStepMiniPainter extends CustomPainter {
  final Color emerald;
  final Color coral;

  const _LedgerStepMiniPainter({required this.emerald, required this.coral});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 12.0;
    Path slab(double x, double y, double w, double h, double skew) {
      return Path()
        ..moveTo((x + skew) * s, y * s)
        ..lineTo((x + w + skew) * s, y * s)
        ..lineTo((x + w) * s, (y + h) * s)
        ..lineTo(x * s, (y + h) * s)
        ..close();
    }

    canvas.drawPath(slab(0.5, 1.5, 9.5, 3.6, 1.2), Paint()..color = emerald);
    canvas.drawPath(slab(0.5, 6.9, 9.5, 3.6, -1.2), Paint()..color = coral);
  }

  @override
  bool shouldRepaint(covariant _LedgerStepMiniPainter old) =>
      old.emerald != emerald || old.coral != coral;
}
