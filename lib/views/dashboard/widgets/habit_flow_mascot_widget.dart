import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class HabitFlowMascotWidget extends StatelessWidget {
  final double size;
  final double? height;
  final String assetPath;

  const HabitFlowMascotWidget({
    super.key,
    this.size = 200,
    this.height,
    this.assetPath = 'assets/animations/mascot/mascot_celebration.json',
  });

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? size;
    final isCustomHeight = height != null;

    // Respects system accessibility reduced-motion preference
    if (MediaQuery.of(context).disableAnimations) {
      return SizedBox(
        width: size,
        height: effectiveHeight,
        child: ClipRect(
          child: Lottie.asset(
            assetPath,
            animate: false,
            fit: isCustomHeight ? BoxFit.fitWidth : BoxFit.contain,
            alignment: Alignment.topCenter,
          ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: effectiveHeight,
      child: ClipRect(
        child: Lottie.asset(
          assetPath,
          fit: isCustomHeight ? BoxFit.fitWidth : BoxFit.contain,
          alignment: Alignment.topCenter,
          repeat: true,
        ),
      ),
    );
  }
}
