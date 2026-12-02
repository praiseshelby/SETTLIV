import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_theme.dart';

/// Manages scroll state via [ValueNotifier] (zero setState-per-frame) and
/// monitors rolling 60-frame timings to switch to "lite" mode if average
/// frame time stays above 20ms for ~2s.
class LandingController {
  final ValueNotifier<double> scrollOffset = ValueNotifier<double>(0.0);
  final ValueNotifier<bool> isLiteMode = ValueNotifier<bool>(false);
  final ValueNotifier<double> avgFrameMs = ValueNotifier<double>(0.0);

  final Queue<double> _recentFrameMs = Queue<double>();
  DateTime? _overBudgetSince;
  bool _attached = false;

  void attachTimingsMonitor() {
    if (_attached) return;
    _attached = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      final totalMs =
          (timing.buildDuration.inMicroseconds +
              timing.rasterDuration.inMicroseconds) /
          1000.0;
      _recentFrameMs.addLast(totalMs);
      while (_recentFrameMs.length > 60) {
        _recentFrameMs.removeFirst();
      }
    }
    if (_recentFrameMs.isEmpty) return;
    final avg =
        _recentFrameMs.reduce((a, b) => a + b) / _recentFrameMs.length;
    avgFrameMs.value = avg;

    if (_recentFrameMs.length >= 60 && !isLiteMode.value) {
      final now = DateTime.now();
      if (avg > 20.0) {
        _overBudgetSince ??= now;
        if (now.difference(_overBudgetSince!).inMilliseconds >= 2000) {
          isLiteMode.value = true;
        }
      } else {
        _overBudgetSince = null;
      }
    }
  }

  void dispose() {
    if (_attached) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
      _attached = false;
    }
    scrollOffset.dispose();
    isLiteMode.dispose();
    avgFrameMs.dispose();
  }
}

/// Optional `?perf=1` overlay showing rolling frame-time and lite-mode status.
class LandingPerfBadge extends StatelessWidget {
  final LandingController controller;

  const LandingPerfBadge({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: controller.avgFrameMs,
      builder: (context, ms, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: controller.isLiteMode,
          builder: (context, lite, _) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: LandingPalette.ink.withOpacity(0.88),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: LandingPalette.hairline),
              ),
              child: Text(
                '${ms.toStringAsFixed(1)} ms · ${lite ? 'lite' : 'full'}',
                style: AppTypography.caption.copyWith(
                  color: LandingPalette.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
