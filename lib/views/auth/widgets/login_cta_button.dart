import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_flow_tokens.dart';

/// Primary CTA pill button for [LoginScreen], styled with [HabitFlowTokens]
/// to match the dashboard's primary action buttons.
class LoginCtaButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSuccess;
  final String idleLabel;
  final String successLabel;

  const LoginCtaButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.isSuccess = false,
    this.idleLabel = 'Sign in',
    this.successLabel = 'Signed in',
  });

  @override
  State<LoginCtaButton> createState() => _LoginCtaButtonState();
}

class _LoginCtaButtonState extends State<LoginCtaButton> {
  bool _isPressed = false;

  bool get _isDisabled =>
      widget.onPressed == null || widget.isLoading || widget.isSuccess;

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    final bgColor =
        widget.isSuccess ? tokens.tileMint : tokens.centerPlusBg;
    final fgColor =
        widget.isSuccess ? tokens.tileMintIcon : tokens.centerPlusIcon;

    return GestureDetector(
      onTapDown: _isDisabled ? null : (_) => setState(() => _isPressed = true),
      onTapUp: _isDisabled ? null : (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: _isDisabled
          ? null
          : () {
              HapticFeedback.lightImpact();
              widget.onPressed?.call();
            },
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration:
            disableAnimations ? Duration.zero : const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration:
              disableAnimations ? Duration.zero : const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          height: 54.h,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              if (!widget.isSuccess)
                BoxShadow(
                  color: tokens.centerPlusBg.withValues(
                    alpha: _isPressed ? 0.08 : 0.16,
                  ),
                  blurRadius: _isPressed ? 8 : 16,
                  offset: Offset(0, _isPressed ? 3 : 6),
                ),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              child: widget.isLoading
                  ? SizedBox(
                      key: const ValueKey('loading'),
                      width: 21.r,
                      height: 21.r,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation(fgColor),
                      ),
                    )
                  : Row(
                      key: ValueKey(widget.isSuccess ? 'success' : 'idle'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.isSuccess) ...[
                          Icon(
                            Icons.check_rounded,
                            size: 19.r,
                            color: fgColor,
                          ),
                          SizedBox(width: 8.w),
                        ],
                        Text(
                          widget.isSuccess
                              ? widget.successLabel
                              : widget.idleLabel,
                          style: AppUrbanist.saveButton(color: fgColor).copyWith(
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
