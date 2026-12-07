import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ledger Step logomark: two opposite-skew parallelogram slabs separated by a 4-unit seam.
class SettlivLogomark extends StatelessWidget {
  final double size;
  final Color? color;
  const SettlivLogomark({super.key, this.size = 48, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _LogomarkPainter(
            emerald: color ?? theme.emerald,
            coral: color ?? theme.coral,
          ),
        ),
      ),
    );
  }
}

class _LogomarkPainter extends CustomPainter {
  final Color emerald;
  final Color coral;
  _LogomarkPainter({required this.emerald, required this.coral});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 28.0;
    final sy = size.height / 28.0;

    final leftSlab = Path()
      ..moveTo(5 * sx, 5 * sy)
      ..lineTo(12 * sx, 5 * sy)
      ..lineTo(10 * sx, 23 * sy)
      ..lineTo(3 * sx, 23 * sy)
      ..close();

    final rightSlab = Path()
      ..moveTo(16 * sx, 5 * sy)
      ..lineTo(23 * sx, 5 * sy)
      ..lineTo(25 * sx, 23 * sy)
      ..lineTo(18 * sx, 23 * sy)
      ..close();

    canvas.drawPath(leftSlab, Paint()..color = emerald..style = PaintingStyle.fill);
    canvas.drawPath(rightSlab, Paint()..color = coral..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_LogomarkPainter old) =>
      old.emerald != emerald || old.coral != coral;
}
