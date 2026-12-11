import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_curves.dart';
import '../../../app/theme/app_durations.dart';
import '../../../app/theme/app_flow_tokens.dart';
import '../../../app/theme/app_radius.dart';

/// Hero illustration for the second onboarding slide:
/// directly mirrors HabitFlow's Statistics screen (`WeeklyProgressCard` + metric rows)
/// with borderless 24px cards, purple spline wave chart, and interactive Day/Week/Month pills.
class OnboardingInsightsHero extends StatefulWidget {
  final double pageOffset;

  const OnboardingInsightsHero({
    super.key,
    required this.pageOffset,
  });

  @override
  State<OnboardingInsightsHero> createState() => _OnboardingInsightsHeroState();
}

class _OnboardingInsightsHeroState extends State<OnboardingInsightsHero>
    with SingleTickerProviderStateMixin {
  static const _periods = ['Day', 'Week', 'Month'];

  static const _datasets = [
    _StatsDataset(
      percentText: '92%',
      progressLabel: 'daily progress',
      streakLabel: '5 day streak',
      chartTitle: 'Daily activity',
      chartSubtitle: 'Completion trend, 6am–11pm',
      values: [0.18, 0.42, 0.92, 0.56, 0.72, 0.38, 0.80],
      labels: ['6a', '9a', '12p', '3p', '6p', '9p', '11p'],
      highlightIndex: 2,
      rateValue: '100%',
      rateBadge: '↑ 3/3',
      doneValue: '3',
    ),
    _StatsDataset(
      percentText: '85%',
      progressLabel: 'weekly progress',
      streakLabel: '5 day streak',
      chartTitle: 'Weekly activity',
      chartSubtitle: 'Completion trend, Mon–Sun',
      values: [0.15, 0.20, 0.90, 0.18, 0.32, 0.24, 0.46],
      labels: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      highlightIndex: 2,
      rateValue: '100%',
      rateBadge: '↑ 3/3',
      doneValue: '3',
    ),
    _StatsDataset(
      percentText: '88%',
      progressLabel: 'monthly progress',
      streakLabel: '14 day streak',
      chartTitle: 'Monthly activity',
      chartSubtitle: 'Completion trend, W1–W7',
      values: [0.34, 0.52, 0.46, 0.76, 0.60, 0.70, 0.88],
      labels: ['W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7'],
      highlightIndex: 6,
      rateValue: '96%',
      rateBadge: '↑ 27/28',
      doneValue: '27',
    ),
  ];

  late final AnimationController _waveController;
  bool _hasTriggeredEntrance = false;
  int _selectedPeriodIndex = 1;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _checkAndTriggerEntrance();
  }

  @override
  void didUpdateWidget(covariant OnboardingInsightsHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkAndTriggerEntrance();
  }

  void _checkAndTriggerEntrance() {
    if (!_hasTriggeredEntrance && widget.pageOffset.abs() < 0.45) {
      _hasTriggeredEntrance = true;
      _waveController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  void _selectPeriod(int index) {
    if (_selectedPeriodIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedPeriodIndex = index);
    _waveController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dataset = _datasets[_selectedPeriodIndex];

    return LayoutBuilder(
      builder: (context, constraints) {
        return Transform.translate(
          offset: Offset(widget.pageOffset * 18, 0),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: constraints.maxWidth > 0 ? constraints.maxWidth : 336.w,
              child: AnimatedBuilder(
                animation: _waveController,
                builder: (context, _) {
                  final drawProgress = CurvedAnimation(
                    parent: _waveController,
                    curve: AppCurves.standard,
                  ).value;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Stat Header matching Statistics screen
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          AnimatedSwitcher(
                            duration: AppDurations.fast,
                            child: Text(
                              dataset.percentText,
                              key: ValueKey(dataset.percentText),
                              style: AppUrbanist.statNumber(
                                color: tokens.accent,
                              ).copyWith(
                                fontSize: 34.sp,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              dataset.progressLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppUrbanist.body(
                                color: tokens.mutedText,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 5.h,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.tileButter,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 13.r,
                                  color: AppColors.warning,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  dataset.streakLabel,
                                  style: AppUrbanist.daysCaption(
                                    color: tokens.text,
                                  ).copyWith(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 10.h),

                      // Interactive raised Day / Week / Month pills
                      Row(
                        children: List.generate(_periods.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: _PeriodPill(
                              label: _periods[index],
                              isSelected: _selectedPeriodIndex == index,
                              isDark: isDark,
                              onTap: () => _selectPeriod(index),
                            ),
                          );
                        }),
                      ),

                      SizedBox(height: 12.h),

                      // Weekly Activity Spline Wave Card (matches WeeklyProgressCard)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 14.h),
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          borderRadius: BorderRadius.circular(AppRadius.xl.r),
                          border: isDark
                              ? Border.all(color: tokens.border, width: 1)
                              : null,
                          boxShadow: isDark ? null : tokens.cardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              dataset.chartTitle,
                              style: AppUrbanist.habitName(
                                color: tokens.text,
                              ).copyWith(fontSize: 15.sp),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              dataset.chartSubtitle,
                              style: AppUrbanist.daysCaption(
                                color: tokens.mutedText,
                              ).copyWith(fontSize: 11.5.sp),
                            ),
                            SizedBox(height: 12.h),
                            SizedBox(
                              height: 102.h,
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _SplineWaveChartPainter(
                                  values: dataset.values,
                                  highlightIndex: dataset.highlightIndex,
                                  drawProgress: drawProgress,
                                  accentColor: tokens.accent,
                                  surfaceColor: tokens.surface,
                                ),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(dataset.labels.length, (
                                index,
                              ) {
                                final isHighlighted =
                                    index == dataset.highlightIndex;
                                return Text(
                                  dataset.labels[index],
                                  style: AppUrbanist.daysCaption(
                                    color: isHighlighted
                                        ? tokens.accent
                                        : tokens.mutedText,
                                  ).copyWith(
                                    fontSize: 10.5.sp,
                                    fontWeight: isHighlighted
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 12.h),

                      // Bottom 2 metric rows matching Statistics screen
                      _MetricSummaryRow(
                        icon: Icons.percent_rounded,
                        iconBg: tokens.tileMint,
                        iconColor: tokens.tileMintIcon,
                        title: "Today's Rate",
                        subtitle: 'habits completed today',
                        value: dataset.rateValue,
                        badgeLabel: dataset.rateBadge,
                        badgeBg: tokens.tileMint,
                        badgeColor: tokens.tileMintIcon,
                      ),
                      SizedBox(height: 8.h),
                      _MetricSummaryRow(
                        icon: Icons.check_rounded,
                        iconBg: tokens.tileButter,
                        iconColor: tokens.tileButterIcon,
                        title: 'Done Today',
                        subtitle: 'habits finished',
                        value: dataset.doneValue,
                        badgeLabel: '✓ habits',
                        badgeBg: tokens.tileButter,
                        badgeColor: tokens.tileButterIcon,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatsDataset {
  final String percentText;
  final String progressLabel;
  final String streakLabel;
  final String chartTitle;
  final String chartSubtitle;
  final List<double> values;
  final List<String> labels;
  final int highlightIndex;
  final String rateValue;
  final String rateBadge;
  final String doneValue;

  const _StatsDataset({
    required this.percentText,
    required this.progressLabel,
    required this.streakLabel,
    required this.chartTitle,
    required this.chartSubtitle,
    required this.values,
    required this.labels,
    required this.highlightIndex,
    required this.rateValue,
    required this.rateBadge,
    required this.doneValue,
  });
}

class _PeriodPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _PeriodPill({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        curve: AppCurves.standard,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? tokens.ink : tokens.raised,
          borderRadius: BorderRadius.circular(999),
          border: (!isSelected && isDark)
              ? Border.all(color: tokens.border, width: 1)
              : null,
          boxShadow: (!isSelected && !isDark) ? tokens.cardShadow : null,
        ),
        child: Text(
          label,
          style: AppUrbanist.daysCaption(
            color: isSelected ? tokens.onInk : tokens.mutedText,
          ).copyWith(
            fontSize: 11.sp,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _MetricSummaryRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String value;
  final String badgeLabel;
  final Color badgeBg;
  final Color badgeColor;

  const _MetricSummaryRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.badgeLabel,
    required this.badgeBg,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;

    return Row(
      children: [
        Container(
          width: 32.r,
          height: 32.r,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 15.r, color: iconColor),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppUrbanist.pillButton(
                  color: tokens.text,
                ).copyWith(fontSize: 13.sp),
              ),
              Text(
                subtitle,
                style: AppUrbanist.daysCaption(
                  color: tokens.mutedText,
                ).copyWith(fontSize: 10.5.sp),
              ),
            ],
          ),
        ),
        Text(
          value,
          style: AppUrbanist.habitName(
            color: tokens.text,
          ).copyWith(
            fontSize: 14.5.sp,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SizedBox(width: 8.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            badgeLabel,
            style: AppUrbanist.daysCaption(
              color: badgeColor,
            ).copyWith(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _SplineWaveChartPainter extends CustomPainter {
  final List<double> values;
  final int highlightIndex;
  final double drawProgress;
  final Color accentColor;
  final Color surfaceColor;

  const _SplineWaveChartPainter({
    required this.values,
    required this.highlightIndex,
    required this.drawProgress,
    required this.accentColor,
    required this.surfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const topPad = 10.0;
    const bottomPad = 10.0;
    const hPad = 8.0;
    final usableW = size.width - hPad * 2;
    final usableH = size.height - topPad - bottomPad;

    final points = List<Offset>.generate(values.length, (i) {
      final x = hPad + (usableW * i / (values.length - 1));
      final y = topPad + usableH * (1.0 - values[i]);
      return Offset(x, y);
    });

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final currentPath = metric.extractPath(0, metric.length * drawProgress);

    if (drawProgress > 0.05) {
      final lastPoint = metric
          .getTangentForOffset(metric.length * drawProgress)
          ?.position;
      if (lastPoint != null) {
        final fillPath = Path.from(currentPath)
          ..lineTo(lastPoint.dx, size.height)
          ..lineTo(points.first.dx, size.height)
          ..close();

        final fillPaint = Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, topPad),
            Offset(0, size.height),
            [
              accentColor.withValues(alpha: 0.20 * drawProgress),
              accentColor.withValues(alpha: 0.0),
            ],
          );
        canvas.drawPath(fillPath, fillPaint);
      }
    }

    final linePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(currentPath, linePaint);

    final currentMaxX = hPad + usableW * drawProgress;
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      if (pt.dx > currentMaxX + 2) continue;

      final isHighlighted = i == highlightIndex;
      if (isHighlighted) {
        canvas.drawCircle(pt, 5.5, Paint()..color = accentColor);
      } else {
        canvas.drawCircle(pt, 4.5, Paint()..color = surfaceColor);
        canvas.drawCircle(
          pt,
          4.5,
          Paint()
            ..color = accentColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SplineWaveChartPainter oldDelegate) {
    return oldDelegate.drawProgress != drawProgress ||
        oldDelegate.highlightIndex != highlightIndex ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.values != values;
  }
}
