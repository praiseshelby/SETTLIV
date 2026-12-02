import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../routes/app_router.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_sheet_scaffold.dart';
import '../widgets/primary_button.dart';
import 'auth_provider.dart';
import 'auth_repository.dart';

/// Action-level and route-level gate for sharing features in guest mode.
class GuestSharingGate {
  GuestSharingGate._();

  /// Returns `true` if the user is allowed to use sharing features.
  /// If in guest mode (`AuthGuest`), opens [SharingNeedsAccountSheet] and returns `false`.
  static bool requireAccount(BuildContext context, WidgetRef ref) {
    final status = ref.read(authStateProvider);
    if (status is AuthGuest) {
      SharingNeedsAccountSheet.show(context);
      return false;
    }
    return true;
  }
}

class SharingNeedsAccountSheet extends ConsumerWidget {
  const SharingNeedsAccountSheet({super.key});

  static Future<void> show(BuildContext context) {
    final targetContext = rootNavigatorKey.currentContext ?? context;
    return GlassSheetScaffold.show<void>(
      context: targetContext,
      title: 'Sharing needs an account',
      isScrollControlled: true,
      child: const SharingNeedsAccountSheet(),
    );
  }

  Future<void> _navigateToAuth(
    BuildContext context,
    WidgetRef ref,
    String route,
  ) async {
    final router = GoRouter.maybeOf(context);
    Navigator.of(context, rootNavigator: true).pop();
    await ref.read(authStateProvider.notifier).exitGuestMode();
    router?.go(route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.settliv;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: RepaintBoundary(
            child: SizedBox(
              width: 88,
              height: 52,
              child: CustomPaint(
                painter: _LinkingOrbitPainter(
                  ringColor: theme.hairline,
                  emerald: theme.emerald,
                  coral: theme.coral,
                  surface: theme.surface,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Create a free account to invite people and split with them in real time. Your demo stays here.',
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            color: theme.muted,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Create account',
          onPressed: () => _navigateToAuth(context, ref, '/signup'),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: OutlinedButton(
            onPressed: () => _navigateToAuth(context, ref, '/signin'),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.ink,
              side: BorderSide(color: theme.hairline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Sign in',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: TextButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            child: Text(
              'Not now',
              style: AppTypography.button.copyWith(color: theme.muted),
            ),
          ),
        ),
      ],
    );
  }
}

class _LinkingOrbitPainter extends CustomPainter {
  final Color ringColor;
  final Color emerald;
  final Color coral;
  final Color surface;

  const _LinkingOrbitPainter({
    required this.ringColor,
    required this.emerald,
    required this.coral,
    required this.surface,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final leftCenter = Offset(size.width * 0.34, cy);
    final rightCenter = Offset(size.width * 0.66, cy);
    final ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    canvas.drawCircle(leftCenter, 18, ringPaint);
    canvas.drawCircle(rightCenter, 18, ringPaint);

    // Connecting arc
    final linkPaint = Paint()
      ..color = emerald.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..moveTo(leftCenter.dx, cy)
      ..quadraticBezierTo(size.width * 0.5, cy - 14, rightCenter.dx, cy);
    canvas.drawPath(path, linkPaint);

    // Two people nodes
    canvas.drawCircle(leftCenter, 6, Paint()..color = emerald);
    canvas.drawCircle(
      leftCenter,
      6,
      Paint()
        ..color = surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(rightCenter, 6, Paint()..color = coral);
    canvas.drawCircle(
      rightCenter,
      6,
      Paint()
        ..color = surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _LinkingOrbitPainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.emerald != emerald ||
        oldDelegate.coral != coral ||
        oldDelegate.surface != surface;
  }
}
