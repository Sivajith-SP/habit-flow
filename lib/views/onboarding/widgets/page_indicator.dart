import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_flow_tokens.dart';

class PageIndicator extends StatelessWidget {
  final double pageValue;
  final int itemCount;

  const PageIndicator({
    super.key,
    required this.pageValue,
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final activeColor = tokens.ink;
    final inactiveColor = tokens.mutedText.withValues(alpha: 0.28);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        itemCount,
        (index) {
          // Distance between this dot's index and current continuous scroll position
          final distance = (index - pageValue).abs().clamp(0.0, 1.0);

          // Smooth width interpolation: active pill is 18.w, inactive dot is 6.w
          final double width = (18 - (distance * 12)).w;

          // Smooth color interpolation between active and inactive color
          final color = Color.lerp(
                activeColor,
                inactiveColor,
                distance,
              ) ??
              activeColor;

          return Container(
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            width: width,
            height: 6.w,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3.r),
            ),
          );
        },
      ),
    );
  }
}