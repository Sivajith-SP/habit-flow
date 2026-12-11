import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_durations.dart';
import '../../../app/theme/app_flow_tokens.dart';
import '../../../app/theme/app_radius.dart';
import '../../../app/theme/app_spacing.dart';

class OnboardingBottomBar extends StatefulWidget {
  final bool isFirstPage;
  final bool isLastPage;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const OnboardingBottomBar({
    super.key,
    this.isFirstPage = false,
    required this.isLastPage,
    required this.onSkip,
    required this.onNext,
  });

  @override
  State<OnboardingBottomBar> createState() => _OnboardingBottomBarState();
}

class _OnboardingBottomBarState extends State<OnboardingBottomBar> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final buttonLabel =
        (widget.isFirstPage || widget.isLastPage) ? "Get Started" : "Continue";

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        HapticFeedback.lightImpact();
        widget.onNext();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: AppDurations.fast,
        curve: Curves.easeOut,
        child: Container(
          height: AppSpacing.buttonHeight,
          width: double.infinity,
          padding: EdgeInsets.all(AppSpacing.buttonPadding),
          decoration: BoxDecoration(
            color: tokens.ink,
            borderRadius: BorderRadius.circular(AppRadius.pill.r),
            boxShadow: tokens.cardShadow,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Centered CTA Text with clean cross-fade + scale micro-animation
              Positioned.fill(
                child: Center(
                  child: AnimatedSwitcher(
                    duration: AppDurations.xFast,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.94, end: 1.0)
                              .animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      buttonLabel,
                      key: ValueKey<String>(buttonLabel),
                      style: AppUrbanist.saveButton(color: tokens.onInk).copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),

              // Trailing circular icon badge with arrow_forward nudge on press
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: AppSpacing.badgeSize,
                  height: AppSpacing.badgeSize,
                  decoration: BoxDecoration(
                    color: tokens.onInk,
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedSlide(
                    offset: _isPressed ? const Offset(0.12, 0) : Offset.zero,
                    duration: AppDurations.fast,
                    curve: Curves.easeOut,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: tokens.ink,
                      size: 20.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}