import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_flow_tokens.dart';

/// Two-row overview section matching the reference mockup:
/// - Row 1: Today's Rate (mint squircle "%", title/subtitle, percentage, "↑ X/Y" pill).
/// - Hairline divider.
/// - Row 2: Done Today (butter squircle checkmark, title/subtitle, count, "✓ habits" pill).
class StatisticsOverviewCard extends StatelessWidget {
  final int completedToday;
  final int totalHabits;
  final int currentStreak;

  const StatisticsOverviewCard({
    super.key,
    required this.completedToday,
    required this.totalHabits,
    required this.currentStreak,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pct = totalHabits == 0
        ? 0
        : ((completedToday / totalHabits) * 100).round();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Row 1: Today's Rate ─────────────────────────────────────
        Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          child: Row(
            children: [
              // Mint circular icon badge
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: isDark
                      ? tokens.tileMint.withValues(alpha: 0.16)
                      : tokens.tileMint,
                  shape: BoxShape.circle,
                  border: isDark
                      ? Border.all(
                          color: tokens.tileMintIcon.withValues(alpha: 0.3),
                          width: 1,
                        )
                      : null,
                ),
                child: Icon(
                  Icons.percent_rounded,
                  color: tokens.tileMintIcon,
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 14.w),

              // Title and subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Today's Rate",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppUrbanist.body(
                        color: tokens.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'habits completed today',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppUrbanist.body(
                        color: tokens.mutedText,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Large percentage
              Text(
                '$pct%',
                style: AppUrbanist.body(
                  color: tokens.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 10.w),

              // Fractional ratio pill ("↑ 5/5")
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? tokens.tileMint.withValues(alpha: 0.16)
                      : tokens.tileMint,
                  borderRadius: BorderRadius.circular(50.r),
                  border: isDark
                      ? Border.all(
                          color: tokens.tileMintIcon.withValues(alpha: 0.3),
                          width: 1,
                        )
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.arrow_upward_rounded,
                      size: 13.sp,
                      color: tokens.tileMintIcon,
                    ),
                    SizedBox(width: 3.w),
                    Text(
                      '$completedToday/$totalHabits',
                      style: AppUrbanist.body(
                        color: tokens.tileMintIcon,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Hairline divider ─────────────────────────────────────────
        Divider(
          height: 1,
          thickness: 1,
          color: isDark
              ? tokens.border.withValues(alpha: 0.5)
              : const Color(0xFFF0EDF6),
        ),

        // ── Row 2: Done Today ───────────────────────────────────────
        Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          child: Row(
            children: [
              // Butter circular checkmark badge
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: isDark
                      ? tokens.tileButter.withValues(alpha: 0.16)
                      : tokens.tileButter,
                  shape: BoxShape.circle,
                  border: isDark
                      ? Border.all(
                          color: tokens.tileButterIcon.withValues(alpha: 0.3),
                          width: 1,
                        )
                      : null,
                ),
                child: Icon(
                  Icons.check_rounded,
                  color: tokens.tileButterIcon,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 14.w),

              // Title and subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Done Today',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppUrbanist.body(
                        color: tokens.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'habits finished',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppUrbanist.body(
                        color: tokens.mutedText,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Large count
              Text(
                '$completedToday',
                style: AppUrbanist.body(
                  color: tokens.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 10.w),

              // "✓ habits" badge pill
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? tokens.tileButter.withValues(alpha: 0.16)
                      : tokens.tileButter,
                  borderRadius: BorderRadius.circular(50.r),
                  border: isDark
                      ? Border.all(
                          color: tokens.tileButterIcon.withValues(alpha: 0.3),
                          width: 1,
                        )
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: 13.sp,
                      color: tokens.tileButterIcon,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'habits',
                      style: AppUrbanist.body(
                        color: tokens.tileButterIcon,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
