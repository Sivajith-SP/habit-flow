import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_flow_tokens.dart';

class _MilestoneDefinition {
  final int targetDays;
  final String title;
  final IconData icon;
  final Color Function(HabitFlowTokens tokens) bg;
  final Color Function(HabitFlowTokens tokens) iconColor;

  const _MilestoneDefinition({
    required this.targetDays,
    required this.title,
    required this.icon,
    required this.bg,
    required this.iconColor,
  });
}

/// Milestones card displaying streak and consistency achievements matching
/// the reference mockup:
/// - Surface container with "Milestones" header.
/// - 3 contextual milestones: achieved milestones in soft mint green with
///   checkmarks, and the active milestone with progress bar and remaining days.
/// - Colorful circular icon badges mapped to design tokens.
class MilestonesCard extends StatelessWidget {
  final int currentStreak;

  const MilestonesCard({super.key, required this.currentStreak});

  static const List<_MilestoneDefinition> _milestones = [
    _MilestoneDefinition(
      targetDays: 3,
      title: 'Getting Started',
      icon: Icons.eco_rounded,
      bg: _mintBg,
      iconColor: _mintIcon,
    ),
    _MilestoneDefinition(
      targetDays: 5,
      title: 'Building Momentum',
      icon: Icons.local_fire_department_rounded,
      bg: _butterBg,
      iconColor: _butterIcon,
    ),
    _MilestoneDefinition(
      targetDays: 7,
      title: 'On a Roll',
      icon: Icons.emoji_events_rounded,
      bg: _lavenderBg,
      iconColor: _lavenderIcon,
    ),
    _MilestoneDefinition(
      targetDays: 14,
      title: 'Consistency Pro',
      icon: Icons.workspace_premium_rounded,
      bg: _pinkBg,
      iconColor: _pinkIcon,
    ),
    _MilestoneDefinition(
      targetDays: 30,
      title: 'Monthly Champion',
      icon: Icons.military_tech_rounded,
      bg: _butterBg,
      iconColor: _butterIcon,
    ),
    _MilestoneDefinition(
      targetDays: 60,
      title: 'Unstoppable',
      icon: Icons.diamond_rounded,
      bg: _mintBg,
      iconColor: _mintIcon,
    ),
    _MilestoneDefinition(
      targetDays: 100,
      title: 'Century Club',
      icon: Icons.stars_rounded,
      bg: _pinkBg,
      iconColor: _pinkIcon,
    ),
  ];

  static Color _mintBg(HabitFlowTokens t) => t.tileMint;
  static Color _mintIcon(HabitFlowTokens t) => t.tileMintIcon;
  static Color _butterBg(HabitFlowTokens t) => t.tileButter;
  static Color _butterIcon(HabitFlowTokens t) => t.tileButterIcon;
  static Color _lavenderBg(HabitFlowTokens t) => t.tileLavender;
  static Color _lavenderIcon(HabitFlowTokens t) => t.tileLavenderIcon;
  static Color _pinkBg(HabitFlowTokens t) => t.tilePink;
  static Color _pinkIcon(HabitFlowTokens t) => t.tilePinkIcon;

  List<_MilestoneDefinition> _pickDisplayMilestones() {
    final activeIdx =
        _milestones.indexWhere((m) => currentStreak < m.targetDays);

    if (activeIdx == -1) {
      // All milestones completed: show the final 3 achievements
      return _milestones.sublist(_milestones.length - 3);
    }

    if (activeIdx == 0) {
      // First milestone active
      return _milestones.sublist(0, 3.clamp(0, _milestones.length));
    }

    if (activeIdx == 1) {
      // Second milestone active
      return _milestones.sublist(0, 3.clamp(0, _milestones.length));
    }

    // Two achieved + one active
    final start = (activeIdx - 2).clamp(0, _milestones.length - 3);
    return _milestones.sublist(start, start + 3);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final displayItems = _pickDisplayMilestones();

    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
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
            'Milestones',
            style: AppUrbanist.body(
              color: tokens.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            'Streak & consistency levels',
            style: AppUrbanist.body(color: tokens.mutedText, fontSize: 13),
          ),
          SizedBox(height: 16.h),

          // ── 3-item milestone cards ─────────────────────────────────
          ...displayItems.map((item) {
            final isCompleted = currentStreak >= item.targetDays;
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: isCompleted
                  ? _CompletedMilestoneTile(
                      milestone: item,
                      tokens: tokens,
                      isDark: isDark,
                    )
                  : _ActiveMilestoneTile(
                      milestone: item,
                      currentStreak: currentStreak,
                      tokens: tokens,
                      isDark: isDark,
                    ),
            );
          }),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Completed Milestone Tile — Mint green with checkmark and circular icon badge
// ─────────────────────────────────────────────────────────────────────────────

class _CompletedMilestoneTile extends StatelessWidget {
  final _MilestoneDefinition milestone;
  final HabitFlowTokens tokens;
  final bool isDark;

  const _CompletedMilestoneTile({
    required this.milestone,
    required this.tokens,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark
        ? tokens.tileMint.withValues(alpha: 0.16)
        : const Color(0xFFD3F2DD);
    final accentColor = tokens.tileMintIcon;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18.r),
        border: isDark
            ? Border.all(
                color: tokens.tileMintIcon.withValues(alpha: 0.3),
                width: 1,
              )
            : null,
      ),
      child: Row(
        children: [
          // Circular icon badge with colorful tier tint
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: isDark ? tokens.surface : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              milestone.icon,
              color: milestone.iconColor(tokens),
              size: 20.sp,
            ),
          ),
          SizedBox(width: 14.w),

          // Title & target label
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  milestone.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppUrbanist.body(
                    color: isDark ? tokens.text : const Color(0xFF1B4332),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${milestone.targetDays}-day streak',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppUrbanist.body(
                    color: accentColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),

          // Circular check badge
          Container(
            width: 26.r,
            height: 26.r,
            decoration: BoxDecoration(
              color: isDark ? tokens.surface : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_rounded,
              color: accentColor,
              size: 16.sp,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Active In-Progress Milestone Tile — Neutral container with colorful circle badge & progress bar
// ─────────────────────────────────────────────────────────────────────────────

class _ActiveMilestoneTile extends StatelessWidget {
  final _MilestoneDefinition milestone;
  final int currentStreak;
  final HabitFlowTokens tokens;
  final bool isDark;

  const _ActiveMilestoneTile({
    required this.milestone,
    required this.currentStreak,
    required this.tokens,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final daysRemaining =
        (milestone.targetDays - currentStreak).clamp(0, milestone.targetDays);
    final progress = (currentStreak / milestone.targetDays).clamp(0.0, 1.0);

    final cardBg = isDark ? tokens.raised : const Color(0xFFF6F5FA);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18.r),
        border: isDark ? Border.all(color: tokens.border, width: 1) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Colorful circular icon badge matching Today's Rate / Done Today
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: isDark
                      ? milestone.bg(tokens).withValues(alpha: 0.16)
                      : milestone.bg(tokens),
                  shape: BoxShape.circle,
                  border: isDark
                      ? Border.all(
                          color: milestone
                              .iconColor(tokens)
                              .withValues(alpha: 0.3),
                          width: 1,
                        )
                      : null,
                ),
                child: Icon(
                  milestone.icon,
                  color: milestone.iconColor(tokens),
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 14.w),

              // Title and dynamic countdown
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      milestone.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppUrbanist.body(
                        color: tokens.text,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${milestone.targetDays}-day streak · $daysRemaining ${daysRemaining == 1 ? 'day' : 'days'} to go',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppUrbanist.body(
                        color: tokens.mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Linear progress bar matching reference
          ClipRRect(
            borderRadius: BorderRadius.circular(50.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6.h,
              backgroundColor: isDark
                  ? tokens.field
                  : const Color(0xFFE8E5EE),
              valueColor: AlwaysStoppedAnimation<Color>(tokens.accent),
            ),
          ),
        ],
      ),
    );
  }
}
