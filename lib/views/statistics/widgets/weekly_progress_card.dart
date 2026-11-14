import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_flow_tokens.dart';

/// Weekly activity card — redesigned with a smooth curved wave chart matching
/// the reference mockup:
/// - Title "Weekly activity", subtitle "Completion trend, Mon–Sun".
/// - Smooth cubic wave line with soft purple gradient area fill.
/// - Hollow circular data points with a solid purple dot highlighting today.
/// - Bottom X-axis day indicators (M, T, W, T, F, S, S) with today highlighted.
class WeeklyProgressCard extends StatelessWidget {
  final List<bool> weeklyProgress;
  final List<int> dailyCompletions;
  final List<int> dailyTotals;

  const WeeklyProgressCard({
    super.key,
    required this.weeklyProgress,
    this.dailyCompletions = const [],
    this.dailyTotals = const [],
  });

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Today's weekday index: Monday=0 … Sunday=6
    final todayIdx = DateTime.now().weekday - 1;

    // Calculate normalized data points for 7 days
    final spots = List.generate(7, (i) {
      double ratio = 0.0;
      if (dailyTotals.length > i && dailyTotals[i] > 0) {
        ratio = (dailyCompletions.length > i ? dailyCompletions[i] : 0) /
            dailyTotals[i];
      } else if (weeklyProgress.length > i) {
        ratio = weeklyProgress[i] ? 1.0 : 0.0;
      }
      ratio = ratio.clamp(0.0, 1.0);

      // Map 0.0..1.0 to 0.06..0.94 so dots and curve curves have breathing room
      final y = 0.06 + (ratio * 0.88);
      return FlSpot(i.toDouble(), y);
    });

    final lineColor = tokens.accent;

    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(24.r),
        border: isDark ? Border.all(color: tokens.border, width: 1) : null,
        boxShadow: isDark ? null : tokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ───────────────────────────────────────────────
          Text(
            'Weekly activity',
            style: AppUrbanist.body(
              color: tokens.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            'Completion trend, Mon–Sun',
            style: AppUrbanist.body(color: tokens.mutedText, fontSize: 13),
          ),
          SizedBox(height: 22.h),

          // ── Wave Line Chart ───────────────────────────────────────
          SizedBox(
            height: 155.h,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 6,
                minY: 0.0,
                maxY: 1.06,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30.h,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= _dayLabels.length) {
                          return const SizedBox.shrink();
                        }
                        final isToday = i == todayIdx;
                        return Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            _dayLabels[i],
                            style: AppUrbanist.body(
                              color: isToday
                                  ? tokens.accent
                                  : tokens.mutedText,
                              fontSize: 13,
                              fontWeight: isToday
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.35,
                    color: lineColor,
                    barWidth: 3.2,
                    isStrokeCapRound: true,
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          lineColor.withValues(alpha: isDark ? 0.28 : 0.20),
                          lineColor.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        final isToday = index == todayIdx;
                        if (isToday) {
                          // Solid filled purple dot for today matching reference
                          return FlDotCirclePainter(
                            radius: 6.r,
                            color: lineColor,
                            strokeWidth: 0,
                          );
                        }
                        // Hollow white circle with purple stroke for other days
                        return FlDotCirclePainter(
                          radius: 4.5.r,
                          color: isDark ? tokens.surface : Colors.white,
                          strokeColor: lineColor,
                          strokeWidth: 2.4,
                        );
                      },
                    ),
                  ),
                ],
              ),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
            ),
          ),
        ],
      ),
    );
  }
}
