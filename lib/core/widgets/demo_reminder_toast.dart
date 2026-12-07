import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// Auto-dismissing 4s non-interactive demo reminder toast shown once per session
/// after a guest finishes or exits the onboarding tour.
class DemoReminderToast extends StatefulWidget {
  final VoidCallback onDismissed;
  final double bottomOffset;

  const DemoReminderToast({
    super.key,
    required this.onDismissed,
    this.bottomOffset = 92,
  });

  @override
  State<DemoReminderToast> createState() => _DemoReminderToastState();
}

class _DemoReminderToastState extends State<DemoReminderToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drainCtrl;
  Timer? _dismissTimer;
  bool _fadingOut = false;

  @override
  void initState() {
    super.initState();
    _drainCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..forward();

    _dismissTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      setState(() => _fadingOut = true);
      Timer(const Duration(milliseconds: 220), () {
        if (mounted) widget.onDismissed();
      });
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _drainCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Positioned(
      left: 16,
      right: 16,
      bottom: widget.bottomOffset,
      child: IgnorePointer(
        child: Center(
          child: AnimatedOpacity(
            opacity: _fadingOut ? 0.0 : 1.0,
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 220),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Material(
                color: theme.isDark
                    ? theme.surface.withValues(alpha: 0.92)
                    : theme.surface.withValues(alpha: 0.96),
                shape: BeveledRectangleBorder(
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(10),
                  ),
                  side: BorderSide(color: theme.hairline, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      child: Text(
                        'Demo data. Sample figures only.',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: theme.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 2,
                      child: AnimatedBuilder(
                        animation: _drainCtrl,
                        builder: (context, _) {
                          final fraction = disableAnimations
                              ? 0.0
                              : (1.0 - _drainCtrl.value).clamp(0.0, 1.0);
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: fraction,
                              child: Container(color: theme.emerald),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
