import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_curves.dart';
import '../../../app/theme/app_durations.dart';
import '../../../app/theme/app_flow_tokens.dart';
import '../../../app/theme/app_radius.dart';

/// Hero illustration for the third onboarding slide:
/// directly mirrors HabitFlow's Dashboard (`MainProgressCard`, `UpNextCard`, and
/// `StadiumBorder` `CompactHabitRow` pills) with live interactive completion state.
class OnboardingHabitsHero extends StatefulWidget {
  final double pageOffset;

  const OnboardingHabitsHero({
    super.key,
    required this.pageOffset,
  });

  @override
  State<OnboardingHabitsHero> createState() => _OnboardingHabitsHeroState();
}

class _OnboardingHabitsHeroState extends State<OnboardingHabitsHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  bool _hasTriggeredEntrance = false;

  // 0: Reading (Up next), 1: Water, 2: Running
  final List<bool> _completed = [false, true, false];

  static const _weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _weekDates = ['7', '8', '9', '10', '11', '12', '13'];

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    );
    _checkAndTriggerEntrance();
  }

  @override
  void didUpdateWidget(covariant OnboardingHabitsHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkAndTriggerEntrance();
  }

  void _checkAndTriggerEntrance() {
    if (!_hasTriggeredEntrance && widget.pageOffset.abs() < 0.45) {
      _hasTriggeredEntrance = true;
      _entranceController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _toggleHabit(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      _completed[index] = !_completed[index];
    });
  }

  double _itemProgress(int index) {
    final begin = index * 0.12;
    final end = (begin + 0.50).clamp(0.0, 1.0);
    return CurvedAnimation(
      parent: _entranceController,
      curve: Interval(begin, end, curve: AppCurves.standard),
    ).value;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final doneCount = _completed.where((c) => c).length;
    final totalCount = _completed.length;
    final leftCount = totalCount - doneCount;
    final progress = doneCount / totalCount;
    final percentInt = (progress * 100).round();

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
                animation: _entranceController,
                builder: (context, _) {
                  final card0 = _itemProgress(0);
                  final card1 = _itemProgress(1);
                  final card2 = _itemProgress(2);
                  final card3 = _itemProgress(3);

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 1. Borderless 24.r Lavender MainProgressCard
                      Opacity(
                        opacity: card0,
                        child: Transform.translate(
                          offset: Offset(0, (1.0 - card0) * 14),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: tokens.tileLavender,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.xl.r),
                              border: isDark
                                  ? Border.all(color: tokens.border, width: 1)
                                  : null,
                              boxShadow: isDark ? null : tokens.cardShadow,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    TweenAnimationBuilder<double>(
                                      tween: Tween<double>(
                                        begin: 0.0,
                                        end: progress * card0,
                                      ),
                                      duration: AppDurations.medium,
                                      curve: AppCurves.standard,
                                      builder: (context, value, _) {
                                        return SizedBox(
                                          width: 58.r,
                                          height: 58.r,
                                          child: CustomPaint(
                                            painter: _ProgressRingPainter(
                                              progress: value,
                                              trackColor: tokens.surface
                                                  .withValues(
                                                alpha: isDark ? 0.18 : 0.65,
                                              ),
                                              fillColor: tokens.accent,
                                            ),
                                            child: Center(
                                              child: Text(
                                                '$percentInt%',
                                                style: AppUrbanist.pillButton(
                                                  color: tokens.text,
                                                ).copyWith(
                                                  fontSize: 13.5.sp,
                                                  fontWeight: FontWeight.w800,
                                                  fontFeatures: const [
                                                    FontFeature
                                                        .tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            "Today's progress",
                                            style: AppUrbanist.daysCaption(
                                              color: tokens.mutedText,
                                            ).copyWith(fontSize: 11.sp),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text.rich(
                                            TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: '$doneCount',
                                                  style:
                                                      AppUrbanist.sectionTitle(
                                                    color: tokens.text,
                                                  ).copyWith(
                                                    fontSize: 20.sp,
                                                    fontWeight: FontWeight.w800,
                                                    fontFeatures: const [
                                                      FontFeature
                                                          .tabularFigures(),
                                                    ],
                                                  ),
                                                ),
                                                TextSpan(
                                                  text:
                                                      ' / $totalCount habits done',
                                                  style: AppUrbanist.daysCaption(
                                                    color: tokens.mutedText,
                                                  ).copyWith(
                                                    fontSize: 11.5.sp,
                                                    fontFeatures: const [
                                                      FontFeature
                                                          .tabularFigures(),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 6.h),
                                          Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8.w,
                                                  vertical: 3.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: tokens.surface
                                                      .withValues(
                                                    alpha: isDark ? 0.25 : 0.85,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(999),
                                                ),
                                                child: Text(
                                                  leftCount == 0
                                                      ? 'All done'
                                                      : '$leftCount left',
                                                  style:
                                                      AppUrbanist.daysCaption(
                                                    color: tokens.text,
                                                  ).copyWith(
                                                    fontSize: 10.sp,
                                                    fontWeight: FontWeight.w700,
                                                    fontFeatures: const [
                                                      FontFeature
                                                          .tabularFigures(),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 6.w),
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8.w,
                                                  vertical: 3.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: tokens.tileButter,
                                                  borderRadius:
                                                      BorderRadius.circular(999),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .local_fire_department_rounded,
                                                      size: 11.r,
                                                      color: AppColors.warning,
                                                    ),
                                                    SizedBox(width: 3.w),
                                                    Text(
                                                      '5 day streak',
                                                      style: AppUrbanist
                                                          .daysCaption(
                                                        color: tokens.text,
                                                      ).copyWith(
                                                        fontSize: 10.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 10.h),

                                // Week Calendar Strip matching Dashboard
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.surface.withValues(
                                      alpha: isDark ? 0.22 : 0.72,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md.r,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: List.generate(7, (index) {
                                      final isActive = index == 2;
                                      return Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 7.w,
                                          vertical: 4.h,
                                        ),
                                        decoration: isActive
                                            ? BoxDecoration(
                                                color: tokens.surface,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadius.sm.r,
                                                ),
                                                boxShadow: isDark
                                                    ? null
                                                    : tokens.cardShadow,
                                              )
                                            : null,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              _weekDays[index],
                                              style: AppUrbanist.daysCaption(
                                                color: isActive
                                                    ? tokens.accent
                                                    : tokens.mutedText,
                                              ).copyWith(
                                                fontSize: 9.5.sp,
                                                fontWeight: isActive
                                                    ? FontWeight.w800
                                                    : FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              _weekDates[index],
                                              style: AppUrbanist.daysCaption(
                                                color: isActive
                                                    ? tokens.text
                                                    : tokens.mutedText,
                                              ).copyWith(
                                                fontSize: 10.sp,
                                                fontWeight: isActive
                                                    ? FontWeight.w800
                                                    : FontWeight.w600,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 10.h),

                      // 2. Borderless 24.r Mint UpNextCard
                      Opacity(
                        opacity: card1,
                        child: Transform.translate(
                          offset: Offset(0, (1.0 - card1) * 14),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: tokens.tileMint,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.xl.r),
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
                                  'Up next',
                                  style: AppUrbanist.daysCaption(
                                    color: tokens.mutedText,
                                  ).copyWith(fontSize: 10.5.sp),
                                ),
                                SizedBox(height: 6.h),
                                Row(
                                  children: [
                                    Container(
                                      width: 38.r,
                                      height: 38.r,
                                      decoration: BoxDecoration(
                                        color: tokens.surface,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.menu_book_rounded,
                                        size: 19.r,
                                        color: tokens.tileMintIcon,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Reading',
                                          style: AppUrbanist.habitName(
                                            color: tokens.text,
                                          ).copyWith(fontSize: 16.sp),
                                        ),
                                        Text(
                                          'Custom',
                                          style: AppUrbanist.daysCaption(
                                            color: tokens.mutedText,
                                          ).copyWith(fontSize: 11.sp),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10.h),
                                GestureDetector(
                                  onTap: () => _toggleHabit(0),
                                  behavior: HitTestBehavior.opaque,
                                  child: AnimatedContainer(
                                    duration: AppDurations.fast,
                                    curve: AppCurves.standard,
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 9.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _completed[0]
                                          ? AppColors.success
                                          : tokens.ink,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.check_rounded,
                                          size: 15.r,
                                          color: _completed[0]
                                              ? AppColors.white
                                              : tokens.onInk,
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          _completed[0]
                                              ? 'Completed'
                                              : 'Mark as done',
                                          style: AppUrbanist.pillButton(
                                            color: _completed[0]
                                                ? AppColors.white
                                                : tokens.onInk,
                                          ).copyWith(fontSize: 13.sp),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 8.h),

                      // 3. StadiumBorder CompactHabitRow pills
                      Opacity(
                        opacity: card2,
                        child: Transform.translate(
                          offset: Offset(0, (1.0 - card2) * 14),
                          child: _DashboardHabitRow(
                            icon: Icons.water_drop_rounded,
                            iconBg: tokens.tilePink,
                            iconColor: tokens.tilePinkIcon,
                            title: 'Water',
                            meta: 'Daily',
                            isCompleted: _completed[1],
                            isDark: isDark,
                            onTap: () => _toggleHabit(1),
                          ),
                        ),
                      ),

                      SizedBox(height: 6.h),

                      Opacity(
                        opacity: card3,
                        child: Transform.translate(
                          offset: Offset(0, (1.0 - card3) * 14),
                          child: _DashboardHabitRow(
                            icon: Icons.directions_run_rounded,
                            iconBg: tokens.tileButter,
                            iconColor: tokens.tileButterIcon,
                            title: 'Running',
                            meta: '5 km',
                            isCompleted: _completed[2],
                            isDark: isDark,
                            onTap: () => _toggleHabit(2),
                          ),
                        ),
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

class _DashboardHabitRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String meta;
  final bool isCompleted;
  final bool isDark;
  final VoidCallback onTap;

  const _DashboardHabitRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.meta,
    required this.isCompleted,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: ShapeDecoration(
          color: tokens.surface,
          shape: StadiumBorder(
            side: isDark
                ? BorderSide(color: tokens.border, width: 1)
                : BorderSide.none,
          ),
          shadows: isDark ? null : tokens.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 30.r,
              height: 30.r,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 15.r, color: iconColor),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                title,
                style: AppUrbanist.pillButton(
                  color: tokens.text,
                ).copyWith(fontSize: 13.5.sp),
              ),
            ),
            Text(
              meta,
              style: AppUrbanist.daysCaption(
                color: tokens.mutedText,
              ).copyWith(fontSize: 11.5.sp),
            ),
            SizedBox(width: 10.w),
            AnimatedContainer(
              duration: AppDurations.fast,
              curve: AppCurves.standard,
              width: 22.r,
              height: 22.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? AppColors.success : Colors.transparent,
                border: Border.all(
                  color: isCompleted ? AppColors.success : tokens.hairline,
                  width: 1.8,
                ),
              ),
              child: AnimatedScale(
                scale: isCompleted ? 1.0 : 0.0,
                duration: AppDurations.normal,
                curve: AppCurves.bounce,
                child: Icon(
                  Icons.check_rounded,
                  size: 13.r,
                  color: AppColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;

  const _ProgressRingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 6) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor;
  }
}
