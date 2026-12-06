import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/category_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../data/models/expense.dart';

class MonthRecapCard extends StatefulWidget {
  final List<Expense> expenses;
  final String currentUserId;
  final DateTime now;

  const MonthRecapCard({
    super.key,
    required this.expenses,
    required this.currentUserId,
    required this.now,
  });

  @override
  State<MonthRecapCard> createState() => _MonthRecapCardState();
}

class _MonthRecapCardState extends State<MonthRecapCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnimations) {
      _controller.value = 1.0;
      _hasStarted = true;
    } else if (!_hasStarted) {
      _hasStarted = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;
    final refDate = widget.now;

    final thisMonthStart = DateTime(refDate.year, refDate.month, 1);
    final daysInMonth = DateTime(refDate.year, refDate.month + 1, 0).day;
    final thisMonthEnd =
        DateTime(refDate.year, refDate.month, daysInMonth, 23, 59, 59);

    final lastMonthStart = DateTime(refDate.year, refDate.month - 1, 1);
    final lastMonthEnd = DateTime(refDate.year, refDate.month, 0, 23, 59, 59);

    int thisMonthSpendPaise = 0;
    int lastMonthSpendPaise = 0;
    final categoryTotals = <ExpenseCategory, int>{};
    final dailyTotals = List<int>.filled(daysInMonth, 0);

    for (final e in widget.expenses) {
      if (e.isDeleted) continue;
      final userShare = e.computedShares[widget.currentUserId] ?? 0;
      if (userShare <= 0) continue;

      if (!e.date.isBefore(thisMonthStart) && !e.date.isAfter(thisMonthEnd)) {
        thisMonthSpendPaise += userShare;
        categoryTotals[e.category] =
            (categoryTotals[e.category] ?? 0) + userShare;
        final dayIdx = (e.date.day - 1).clamp(0, daysInMonth - 1);
        dailyTotals[dayIdx] += userShare;
      } else if (!e.date.isBefore(lastMonthStart) &&
          !e.date.isAfter(lastMonthEnd)) {
        lastMonthSpendPaise += userShare;
      }
    }

    final sortedCategories = categoryTotals.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top3 = sortedCategories.take(3).toList();
    final topCategory = top3.isNotEmpty ? top3.first.key : null;

    int busiestDayIndex = -1;
    int busiestDayPaise = 0;
    for (int i = 0; i < dailyTotals.length; i++) {
      if (dailyTotals[i] > busiestDayPaise) {
        busiestDayPaise = dailyTotals[i];
        busiestDayIndex = i;
      }
    }
    final DateTime? busiestDate = busiestDayIndex >= 0
        ? DateTime(refDate.year, refDate.month, busiestDayIndex + 1)
        : null;

    final monthLabel = DateFormat('MMM yyyy').format(refDate);
    final comparisonLine = _buildComparisonLine(
      thisMonthSpendPaise,
      lastMonthSpendPaise,
    );

    return GlassSurface(
      level: GlassLevel.level2,
      borderRadius: 24,
      padding: const EdgeInsets.all(22),
      child: AnimatedBuilder(
        animation: _progress,
        builder: (context, _) {
          final t = _progress.value;
          final animatedTotal = (thisMonthSpendPaise * t).round();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'MONTH IN REVIEW · ${monthLabel.toUpperCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.eyebrow.copyWith(
                        color: theme.muted,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                  if (thisMonthSpendPaise > 0) ...[
                    const SizedBox(width: 8),
                    Text(
                      CurrencyFormatter.formatPaise(animatedTotal),
                      style: AppTypography.titleMedium.copyWith(
                        color: theme.ink,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),

              if (thisMonthSpendPaise <= 0) ...[
                Text(
                  'No personal spending logged for $monthLabel yet.',
                  style: AppTypography.body.copyWith(
                    color: theme.muted,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: theme.surface.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: theme.hairline),
                  ),
                  child: Center(
                    child: Text(
                      'Daily rhythm will appear once you log an expense',
                      style: AppTypography.caption.copyWith(
                        color: theme.tertiary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                _buildHeadline(
                  theme: theme,
                  topCategory: topCategory,
                  busiestDate: busiestDate,
                ),

                if (comparisonLine != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    comparisonLine,
                    style: AppTypography.caption.copyWith(
                      color: theme.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                Row(
                  children: [
                    Text(
                      'Daily spend',
                      style: AppTypography.caption.copyWith(
                        color: theme.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (busiestDate != null)
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Peak ${DateFormat('d MMM').format(busiestDate)} · ${CurrencyFormatter.formatPaise((busiestDayPaise * t).round())}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                color: theme.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                RepaintBoundary(
                  child: SizedBox(
                    height: 44,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _DailySparkStripPainter(
                        dailyTotals: dailyTotals,
                        busiestIndex: busiestDayIndex,
                        progress: t,
                        barColor: theme.ink.withValues(alpha: 0.22),
                        peakColor: theme.accent,
                        baselineColor: theme.hairline,
                      ),
                    ),
                  ),
                ),

                if (top3.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  for (final entry in top3) ...[
                    _CategoryBarRow(
                      category: entry.key,
                      paise: (entry.value * t).round(),
                      fraction: thisMonthSpendPaise > 0
                          ? (entry.value / thisMonthSpendPaise).clamp(0.0, 1.0)
                          : 0.0,
                      progress: t,
                    ),
                    if (entry != top3.last) const SizedBox(height: 10),
                  ],
                ],
              ],

              const SizedBox(height: 16),
              Text(
                "Based on expenses you've logged",
                style: AppTypography.caption.copyWith(
                  color: theme.muted,
                  fontSize: 11,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeadline({
    required SettlivThemeExtension theme,
    required ExpenseCategory? topCategory,
    required DateTime? busiestDate,
  }) {
    final baseStyle = AppTypography.titleMedium.copyWith(
      color: theme.ink,
      fontWeight: FontWeight.w500,
      height: 1.35,
    );
    final strongStyle = baseStyle.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.ink,
    );
    final accentStyle = baseStyle.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.accent,
    );

    if (topCategory != null && busiestDate != null) {
      final dayStr = DateFormat('d MMM').format(busiestDate);
      return Text.rich(
        TextSpan(
          style: baseStyle,
          children: [
            TextSpan(text: topCategory.label, style: accentStyle),
            const TextSpan(text: ' led your spending, and '),
            TextSpan(text: dayStr, style: strongStyle),
            const TextSpan(text: ' was your busiest day.'),
          ],
        ),
      );
    }

    if (topCategory != null) {
      return Text.rich(
        TextSpan(
          style: baseStyle,
          children: [
            TextSpan(text: topCategory.label, style: accentStyle),
            const TextSpan(text: ' led your spending this month.'),
          ],
        ),
      );
    }

    return Text(
      'Your monthly spending summary.',
      style: baseStyle,
    );
  }

  String? _buildComparisonLine(int currentPaise, int prevPaise) {
    if (prevPaise <= 0) return null;
    final diff = currentPaise - prevPaise;
    if (diff == 0) return 'Same as last month';
    final absDiff = diff.abs();
    final pct = (absDiff / prevPaise) * 100.0;
    final direction = diff > 0 ? 'more' : 'less';
    if (prevPaise < 500000 || pct > 300.0) {
      return '${CurrencyFormatter.formatPaise(absDiff, absolute: true)} $direction than last month';
    }
    return '${pct.toStringAsFixed(0)}% $direction than last month';
  }
}

class _CategoryBarRow extends StatelessWidget {
  final ExpenseCategory category;
  final int paise;
  final double fraction;
  final double progress;

  const _CategoryBarRow({
    required this.category,
    required this.paise,
    required this.fraction,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;
    final catColor =
        CategoryPalette.getColors(category, isDark: theme.isDark).base;
    final barFactor = (fraction * progress).clamp(0.03, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: catColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: theme.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              CurrencyFormatter.formatPaise(paise),
              style: AppTypography.caption.copyWith(
                color: theme.ink,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 5,
            color: theme.hairline.withValues(alpha: 0.65),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: barFactor,
              child: Container(
                decoration: BoxDecoration(
                  color: catColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DailySparkStripPainter extends CustomPainter {
  final List<int> dailyTotals;
  final int busiestIndex;
  final double progress;
  final Color barColor;
  final Color peakColor;
  final Color baselineColor;

  const _DailySparkStripPainter({
    required this.dailyTotals,
    required this.busiestIndex,
    required this.progress,
    required this.barColor,
    required this.peakColor,
    required this.baselineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final count = dailyTotals.length;
    if (count == 0 || size.width <= 0 || size.height <= 0) return;

    final maxVal = dailyTotals.fold<int>(0, math.max);
    final baselineY = size.height - 2;

    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      Paint()
        ..color = baselineColor
        ..strokeWidth = 1.0,
    );

    if (maxVal <= 0) return;

    final slotWidth = size.width / count;
    final barWidth = math.max(2.0, slotWidth * 0.62);
    final maxBarHeight = size.height - 10;

    final normalPaint = Paint()..color = barColor;
    final peakPaint = Paint()..color = peakColor;

    for (int i = 0; i < count; i++) {
      final val = dailyTotals[i];
      if (val <= 0) continue;
      final normalized = (val / maxVal).clamp(0.0, 1.0);
      final h = math.max(3.0, normalized * maxBarHeight * progress);
      final x = i * slotWidth + (slotWidth - barWidth) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, baselineY - h, barWidth, h),
        const Radius.circular(2),
      );
      final isPeak = i == busiestIndex;
      canvas.drawRRect(rect, isPeak ? peakPaint : normalPaint);

      if (isPeak && progress > 0.85) {
        canvas.drawCircle(
          Offset(x + barWidth / 2, math.max(3.0, baselineY - h - 4)),
          2.5,
          peakPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DailySparkStripPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.busiestIndex != busiestIndex ||
        oldDelegate.barColor != barColor ||
        oldDelegate.peakColor != peakColor ||
        oldDelegate.dailyTotals != dailyTotals;
  }
}
