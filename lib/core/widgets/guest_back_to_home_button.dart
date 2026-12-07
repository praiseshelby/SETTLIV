import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth/auth_provider.dart';
import '../auth/auth_repository.dart';
import '../auth/oauth_web_helper_stub.dart'
    if (dart.library.js_interop) '../auth/oauth_web_helper_web.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// Guest-only "Back to home" control.
/// Renders ONLY when [authStateProvider] is [AuthGuest]; returns [SizedBox.shrink]
/// for signed-in and signed-out users.
class GuestBackToHomeButton extends ConsumerWidget {
  final bool compact;

  const GuestBackToHomeButton({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(authStateProvider);
    if (status is! AuthGuest) {
      return const SizedBox.shrink();
    }

    final theme = context.settliv;
    const chamfer = 8.0;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: compact ? 1.05 : 1.2,
      child: Semantics(
        button: true,
        excludeSemantics: true,
        label: 'Back to home',
        child: Material(
          color: theme.transparent,
          child: InkWell(
            onTap: () async {
              if (kIsWeb) {
                navigateToLandingRoot();
              } else {
                await launchUrl(
                  Uri.parse('https://settliv.vercel.app/'),
                  mode: LaunchMode.externalApplication,
                );
              }
            },
            child: CustomPaint(
              painter: _ChamferGlassPainter(
                chamfer: chamfer,
                fill: theme.isDark
                    ? theme.surface.withValues(alpha: 0.72)
                    : theme.surface.withValues(alpha: 0.88),
                border: theme.hairline,
              ),
              child: ClipPath(
                clipper: const _ChamferClipper(chamfer),
                child: Container(
                  height: 36,
                  padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LedgerStepIcon(
                        size: 14,
                        emerald: theme.emerald,
                        coral: theme.coral,
                      ),
                      SizedBox(width: compact ? 5 : 7),
                      Text(
                        'Back to home',
                        maxLines: 1,
                        softWrap: false,
                        style: AppTypography.caption.copyWith(
                          color: theme.ink,
                          fontSize: compact ? 11 : 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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

class _ChamferClipper extends CustomClipper<Path> {
  final double chamfer;
  const _ChamferClipper(this.chamfer);

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - chamfer, 0)
      ..lineTo(size.width, chamfer)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_ChamferClipper old) => old.chamfer != chamfer;
}

class _ChamferGlassPainter extends CustomPainter {
  final double chamfer;
  final Color fill;
  final Color border;

  const _ChamferGlassPainter({
    required this.chamfer,
    required this.fill,
    required this.border,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - chamfer, 0)
      ..lineTo(size.width, chamfer)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, Paint()..color = fill..style = PaintingStyle.fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(_ChamferGlassPainter old) =>
      old.chamfer != chamfer || old.fill != fill || old.border != border;
}

class _LedgerStepIcon extends StatelessWidget {
  final double size;
  final Color emerald;
  final Color coral;

  const _LedgerStepIcon({
    required this.size,
    required this.emerald,
    required this.coral,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LedgerStepPainter(emerald: emerald, coral: coral),
      ),
    );
  }
}

class _LedgerStepPainter extends CustomPainter {
  final Color emerald;
  final Color coral;

  const _LedgerStepPainter({required this.emerald, required this.coral});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 28.0;
    final sy = size.height / 28.0;
    final left = Path()
      ..moveTo(5 * sx, 5 * sy)
      ..lineTo(12 * sx, 5 * sy)
      ..lineTo(10 * sx, 23 * sy)
      ..lineTo(3 * sx, 23 * sy)
      ..close();
    final right = Path()
      ..moveTo(16 * sx, 5 * sy)
      ..lineTo(23 * sx, 5 * sy)
      ..lineTo(25 * sx, 23 * sy)
      ..lineTo(18 * sx, 23 * sy)
      ..close();
    canvas.drawPath(left, Paint()..color = emerald);
    canvas.drawPath(right, Paint()..color = coral);
  }

  @override
  bool shouldRepaint(_LedgerStepPainter old) =>
      old.emerald != emerald || old.coral != coral;
}
