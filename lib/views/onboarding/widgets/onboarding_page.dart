import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_flow_tokens.dart';
import '../../../app/theme/app_spacing.dart';
import '../onboarding_items.dart';
import 'onboarding_habits_hero.dart';
import 'onboarding_insights_hero.dart';
import 'onboarding_welcome_hero.dart';

class OnboardingPage extends StatelessWidget {
  final OnboardingItem item;
  final double pageOffset;

  const OnboardingPage({
    super.key,
    required this.item,
    required this.pageOffset,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final focusFactor = (1.0 - pageOffset.abs().clamp(0.0, 1.0));
    final textOpacity = (0.25 + 0.75 * focusFactor).clamp(0.0, 1.0);
    final textSlideY = (1.0 - focusFactor) * 10.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final content = Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: item.slideType == OnboardingSlideType.welcome
              ? _buildWelcomeLayout(tokens, textOpacity, textSlideY)
              : _buildFeatureLayout(tokens, textOpacity, textSlideY),
        );

        if (constraints.maxHeight < 420) {
          return SingleChildScrollView(
            child: SizedBox(
              height: 420,
              child: content,
            ),
          );
        }
        return content;
      },
    );
  }

  Widget _buildWelcomeLayout(
    HabitFlowTokens tokens,
    double textOpacity,
    double textSlideY,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Center(
            child: OnboardingWelcomeHero(pageOffset: pageOffset),
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Opacity(
          opacity: textOpacity,
          child: Transform.translate(
            offset: Offset(0, textSlideY),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  textAlign: TextAlign.center,
                  style: AppUrbanist.greeting(color: tokens.text).copyWith(
                    fontSize: 30.sp,
                    height: 1.12,
                  ),
                ),
                SizedBox(height: AppSpacing.gap12),
                Text(
                  item.subtitle,
                  textAlign: TextAlign.center,
                  style: AppUrbanist.body(
                    color: tokens.mutedText,
                    fontSize: 15.sp,
                  ).copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xs),
      ],
    );
  }

  Widget _buildFeatureLayout(
    HabitFlowTokens tokens,
    double textOpacity,
    double textSlideY,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: textOpacity,
          child: Transform.translate(
            offset: Offset(0, textSlideY),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item.badgeLabel != null) ...[
                  _FeatureBadgePill(
                    label: item.badgeLabel!,
                    icon: item.badgeIcon,
                  ),
                  SizedBox(height: AppSpacing.gap12),
                ],
                Text(
                  item.title,
                  style: AppUrbanist.greeting(color: tokens.text).copyWith(
                    fontSize: 30.sp,
                    height: 1.12,
                  ),
                ),
                SizedBox(height: AppSpacing.gap12),
                Text(
                  item.subtitle,
                  style: AppUrbanist.body(
                    color: tokens.mutedText,
                    fontSize: 15.sp,
                  ).copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Expanded(
          child: item.slideType == OnboardingSlideType.insights
              ? OnboardingInsightsHero(pageOffset: pageOffset)
              : OnboardingHabitsHero(pageOffset: pageOffset),
        ),
      ],
    );
  }
}

class _FeatureBadgePill extends StatelessWidget {
  final String label;
  final IconData? icon;

  const _FeatureBadgePill({
    required this.label,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: tokens.raised,
        borderRadius: BorderRadius.circular(999),
        border: isDark ? Border.all(color: tokens.border, width: 1) : null,
        boxShadow: isDark ? null : tokens.cardShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 15.r,
              color: tokens.accent,
            ),
            SizedBox(width: 6.w),
          ],
          Text(
            label,
            style: AppUrbanist.tileLabel(color: tokens.text).copyWith(
              fontSize: 12.5.sp,
            ),
          ),
        ],
      ),
    );
  }
}
