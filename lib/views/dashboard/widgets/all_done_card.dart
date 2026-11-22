import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_flow_tokens.dart';
import '../../shell/app_shell.dart';
import 'habit_flow_mascot_widget.dart';

/// Celebration card shown in the habits section when every habit is done.
/// Enhanced with delightful entrance bounce and animated HabitFlow mascot.
class AllDoneCard extends StatefulWidget {
  final VoidCallback? onViewStats;

  const AllDoneCard({super.key, this.onViewStats});

  @override
  State<AllDoneCard> createState() => _AllDoneCardState();
}

class _AllDoneCardState extends State<AllDoneCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceCtrl;

  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _scaleAnimation = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceCtrl,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceCtrl,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceCtrl,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entranceCtrl.forward();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(24.r),
        border: isDark ? Border.all(color: tokens.border, width: 1) : null,
        boxShadow: isDark ? null : tokens.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated HabitFlow Mascot
          ScaleTransition(
            scale: _scaleAnimation,
            child: HabitFlowMascotWidget(
              size: 200.r,
              height: 156.r,
            ),
          ),

          SizedBox(height: 10.h),

          // Staggered animated title and texts
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text(
                    'All done for today',
                    style: AppUrbanist.sectionTitle(color: tokens.text).copyWith(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 8.h),

                  // Subtitle
                  Text(
                    "Every habit is checked off. Rest up, we'll be back tomorrow.",
                    style: AppUrbanist.body(color: tokens.mutedText),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 14.h),

                  // "View my stats" link
                  GestureDetector(
                    onTap: () {
                      if (widget.onViewStats != null) {
                        widget.onViewStats!();
                      } else {
                        AppShellScope.of(context)?.selectTab(2);
                      }
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      child: Text(
                        'View my stats',
                        style: AppUrbanist.body(
                          color: tokens.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
