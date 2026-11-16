import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_flow_tokens.dart';

/// Monthly progress section matching the reference mockup:
/// - Large bold purple percentage with inline "monthly progress" label.
/// - Amber streak pill badge on the right with icon.
/// - Informational line: "(i) X of Y habits completed this month".
/// - Subtle hairline divider at the bottom.
class MonthlyProgressCard extends StatelessWidget {
  final int monthlyCompleted;
  final int monthlyTotal;
  final int currentStreak;

  const MonthlyProgressCard({
    super.key,
    required this.monthlyCompleted,
    required this.monthlyTotal,
    required this.currentStreak,
  });

  int get _pct => monthlyTotal == 0
      ? 0
      : ((monthlyCompleted / monthlyTotal) * 100).round();

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final streakText = currentStreak == 0
        ? 'Start streak'
        : '$currentStreak day streak';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Top row: percentage + label + streak pill ────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left: Big percentage + "monthly progress"
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    flex: 4,
                    fit: FlexFit.loose,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        '$_pct%',
                        style: AppUrbanist.body(
                          color: tokens.accent,
                          fontSize: 58.sp,
                          fontWeight: FontWeight.w900,
                        ).copyWith(height: 1.05),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 5.h),
                      child: Text(
                        'monthly progress',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppUrbanist.body(
                          color: tokens.mutedText,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),

            // Right: Streak pill badge matching reference
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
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
                    Icons.local_fire_department_rounded,
                    color: tokens.tileButterIcon,
                    size: 14.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    streakText,
                    style: AppUrbanist.body(
                      color: tokens.tileButterIcon,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        SizedBox(height: 10.h),

        // ── Info line: "(i) X of Y habits completed this month" ──────
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 15.sp,
              color: tokens.mutedText,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                '$monthlyCompleted of $monthlyTotal habits completed this month',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppUrbanist.body(
                  color: tokens.mutedText,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 16.h),

        // ── Hairline divider ─────────────────────────────────────────
        Divider(
          height: 1,
          thickness: 1,
          color: isDark
              ? tokens.border.withValues(alpha: 0.5)
              : const Color(0xFFF0EDF6),
        ),
      ],
    );
  }
}
