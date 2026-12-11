import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_curves.dart';
import '../../../app/theme/app_durations.dart';
import '../../../app/theme/app_flow_tokens.dart';
import '../../../app/theme/app_radius.dart';
import '../../../app/theme/app_spacing.dart';

/// Hero illustration for the first onboarding slide:
/// custom meditation illustration in a circular focal badge surrounded by
/// 4 tilted floating mini-cards styled with HabitFlow's borderless Dashboard design language.
class OnboardingWelcomeHero extends StatefulWidget {
  final double pageOffset;

  const OnboardingWelcomeHero({
    super.key,
    required this.pageOffset,
  });

  @override
  State<OnboardingWelcomeHero> createState() => _OnboardingWelcomeHeroState();
}

class _OnboardingWelcomeHeroState extends State<OnboardingWelcomeHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _centerScale;
  late final Animation<double> _centerFade;
  late final List<Animation<double>> _cardProgress;
  int? _pressedCardIndex;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    _centerScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.48, curve: AppCurves.emphasized),
      ),
    );
    _centerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.36, curve: AppCurves.standard),
    );

    _cardProgress = List.generate(4, (index) {
      final start = 0.14 + index * 0.10;
      final end = (start + 0.45).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _entranceController,
        curve: Interval(start, end, curve: AppCurves.standard),
      );
    });

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _onCardTapDown(int index) {
    HapticFeedback.selectionClick();
    setState(() => _pressedCardIndex = index);
  }

  void _onCardTapEnd() {
    if (_pressedCardIndex != null) {
      setState(() => _pressedCardIndex = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final offset = widget.pageOffset;

    return LayoutBuilder(
      builder: (context, constraints) {
        return FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 336.w,
            height: 306.h,
            child: AnimatedBuilder(
              animation: _entranceController,
              builder: (context, _) {
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // Crisp radial burst ticks behind the central badge
                    Opacity(
                      opacity: _centerFade.value,
                      child: Transform.scale(
                        scale: 0.9 + 0.1 * _centerFade.value,
                        child: CustomPaint(
                          size: Size(246.w, 246.h),
                          painter: _RadialBurstPainter(
                            color: tokens.mutedText.withValues(alpha: 0.28),
                          ),
                        ),
                      ),
                    ),

                    // Central generated meditation character inside circular badge
                    Transform.translate(
                      offset: Offset(offset * 12, 0),
                      child: FadeTransition(
                        opacity: _centerFade,
                        child: ScaleTransition(
                          scale: _centerScale,
                          child: Container(
                            width: 136.r,
                            height: 136.r,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: isDark
                                  ? Border.all(color: tokens.border, width: 1)
                                  : null,
                              boxShadow: isDark ? null : tokens.cardShadow,
                            ),
                            child: ClipOval(
                              child: Transform.scale(
                                scale: 1.56,
                                child: Image.asset(
                                  'assets/images/onboarding_meditation.jpg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, error, stack) => Container(
                                    color: tokens.tileLavender,
                                    child: Icon(
                                      Icons.self_improvement_rounded,
                                      size: 46.r,
                                      color: tokens.accent,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Top-left card: Lavender "Today's progress" mini-card (borderless 24.r)
                    Positioned(
                      top: 12.h,
                      left: 6.w,
                      child: _AnimatedCardSlot(
                        progress: _cardProgress[0].value,
                        entranceOffset: const Offset(24, 18),
                        parallaxOffset: Offset(offset * 28, 0),
                        baseAngle: -0.08 - offset * 0.03,
                        isPressed: _pressedCardIndex == 0,
                        onTapDown: () => _onCardTapDown(0),
                        onTapEnd: _onCardTapEnd,
                        child: _DashboardMiniCard(
                          backgroundColor: tokens.tileLavender,
                          width: 154.w,
                          isDark: isDark,
                          tokens: tokens,
                          child: Row(
                            children: [
                              SizedBox(
                                width: 38.r,
                                height: 38.r,
                                child: CustomPaint(
                                  painter: _MiniRingPainter(
                                    progress: 0.75,
                                    trackColor: tokens.surface.withValues(
                                      alpha: isDark ? 0.20 : 0.70,
                                    ),
                                    fillColor: tokens.accent,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '75%',
                                      style: AppUrbanist.daysCaption(
                                        color: tokens.text,
                                      ).copyWith(
                                        fontSize: 9.5.sp,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 9.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "Today's progress",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppUrbanist.daysCaption(
                                        color: tokens.mutedText,
                                      ).copyWith(fontSize: 10.sp),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      '3 / 4 done',
                                      style: AppUrbanist.pillButton(
                                        color: tokens.text,
                                      ).copyWith(
                                        fontSize: 13.sp,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Top-right card: Mint "Up next" Reading mini-card (borderless 24.r)
                    Positioned(
                      top: 18.h,
                      right: 6.w,
                      child: _AnimatedCardSlot(
                        progress: _cardProgress[1].value,
                        entranceOffset: const Offset(-24, 18),
                        parallaxOffset: Offset(offset * 22, 0),
                        baseAngle: 0.08 + offset * 0.03,
                        isPressed: _pressedCardIndex == 1,
                        onTapDown: () => _onCardTapDown(1),
                        onTapEnd: _onCardTapEnd,
                        child: _DashboardMiniCard(
                          backgroundColor: tokens.tileMint,
                          width: 152.w,
                          isDark: isDark,
                          tokens: tokens,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Up next',
                                style: AppUrbanist.daysCaption(
                                  color: tokens.mutedText,
                                ).copyWith(fontSize: 10.sp),
                              ),
                              SizedBox(height: 5.h),
                              Row(
                                children: [
                                  Container(
                                    width: 26.r,
                                    height: 26.r,
                                    decoration: BoxDecoration(
                                      color: tokens.surface,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.menu_book_rounded,
                                      size: 14.r,
                                      color: tokens.tileMintIcon,
                                    ),
                                  ),
                                  SizedBox(width: 7.w),
                                  Expanded(
                                    child: Text(
                                      'Reading',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppUrbanist.pillButton(
                                        color: tokens.text,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.ink,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_rounded,
                                      size: 11.r,
                                      color: tokens.onInk,
                                    ),
                                    SizedBox(width: 4.w),
                                    Flexible(
                                      child: Text(
                                        'Mark as done',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppUrbanist.daysCaption(
                                          color: tokens.onInk,
                                        ).copyWith(
                                          fontSize: 9.5.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Bottom-left card: StadiumBorder "Water · Daily" row
                    Positioned(
                      bottom: 18.h,
                      left: 10.w,
                      child: _AnimatedCardSlot(
                        progress: _cardProgress[2].value,
                        entranceOffset: const Offset(20, -18),
                        parallaxOffset: Offset(offset * 18, 0),
                        baseAngle: -0.06 - offset * 0.02,
                        isPressed: _pressedCardIndex == 2,
                        onTapDown: () => _onCardTapDown(2),
                        onTapEnd: _onCardTapEnd,
                        child: Container(
                          width: 154.w,
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 9.h,
                          ),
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
                                width: 28.r,
                                height: 28.r,
                                decoration: BoxDecoration(
                                  color: tokens.tilePink,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.water_drop_rounded,
                                  size: 15.r,
                                  color: tokens.tilePinkIcon,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Water',
                                      style: AppUrbanist.tileLabel(
                                        color: tokens.text,
                                      ),
                                    ),
                                    Text(
                                      'Daily',
                                      style: AppUrbanist.daysCaption(
                                        color: tokens.mutedText,
                                      ).copyWith(fontSize: 10.sp),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 20.r,
                                height: 20.r,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.success,
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 12.r,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Bottom-right card: Butter Streak card (borderless 24.r)
                    Positioned(
                      bottom: 12.h,
                      right: 10.w,
                      child: _AnimatedCardSlot(
                        progress: _cardProgress[3].value,
                        entranceOffset: const Offset(-20, -18),
                        parallaxOffset: Offset(offset * 30, 0),
                        baseAngle: 0.07 + offset * 0.02,
                        isPressed: _pressedCardIndex == 3,
                        onTapDown: () => _onCardTapDown(3),
                        onTapEnd: _onCardTapEnd,
                        child: _DashboardMiniCard(
                          backgroundColor: tokens.tileButter,
                          width: 148.w,
                          isDark: isDark,
                          tokens: tokens,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 15.r,
                                    color: AppColors.warning,
                                  ),
                                  SizedBox(width: 4.w),
                                  Flexible(
                                    child: Text(
                                      '5 day streak',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppUrbanist.pillButton(
                                        color: tokens.text,
                                      ).copyWith(
                                        fontSize: 11.5.sp,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              Row(
                                children: List.generate(7, (index) {
                                  final isFilled = index < 5;
                                  return Container(
                                    width: 9.r,
                                    height: 9.r,
                                    margin: EdgeInsets.only(right: 4.w),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isFilled
                                          ? tokens.accent
                                          : tokens.surface.withValues(
                                              alpha: isDark ? 0.22 : 0.75,
                                            ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedCardSlot extends StatelessWidget {
  final double progress;
  final Offset entranceOffset;
  final Offset parallaxOffset;
  final double baseAngle;
  final bool isPressed;
  final VoidCallback onTapDown;
  final VoidCallback onTapEnd;
  final Widget child;

  const _AnimatedCardSlot({
    required this.progress,
    required this.entranceOffset,
    required this.parallaxOffset,
    required this.baseAngle,
    required this.isPressed,
    required this.onTapDown,
    required this.onTapEnd,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final inv = 1.0 - progress;
    final currentOffset = Offset(
      parallaxOffset.dx + entranceOffset.dx * inv,
      parallaxOffset.dy + entranceOffset.dy * inv,
    );

    return GestureDetector(
      onTapDown: (_) => onTapDown(),
      onTapUp: (_) => onTapEnd(),
      onTapCancel: onTapEnd,
      child: Opacity(
        opacity: progress.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: currentOffset,
          child: Transform.rotate(
            angle: baseAngle,
            child: AnimatedScale(
              scale: isPressed ? 0.94 : (0.86 + 0.14 * progress),
              duration: AppDurations.fast,
              curve: AppCurves.standard,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardMiniCard extends StatelessWidget {
  final Color backgroundColor;
  final double width;
  final bool isDark;
  final HabitFlowTokens tokens;
  final Widget child;

  const _DashboardMiniCard({
    required this.backgroundColor,
    required this.width,
    required this.isDark,
    required this.tokens,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: EdgeInsets.all(AppSpacing.gap12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
        border: isDark ? Border.all(color: tokens.border, width: 1) : null,
        boxShadow: isDark ? null : tokens.cardShadow,
      ),
      child: child,
    );
  }
}

class _MiniRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;

  const _MiniRingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 5) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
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
  bool shouldRepaint(covariant _MiniRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor;
  }
}

class _RadialBurstPainter extends CustomPainter {
  final Color color;

  const _RadialBurstPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    const angles = [-2.55, -2.85, -3.1, 0.2, -0.1, -0.4];
    for (final angle in angles) {
      final inner = Offset(
        center.dx + math.cos(angle) * (size.width * 0.36),
        center.dy + math.sin(angle) * (size.height * 0.36),
      );
      final outer = Offset(
        center.dx + math.cos(angle) * (size.width * 0.44),
        center.dy + math.sin(angle) * (size.height * 0.44),
      );
      canvas.drawLine(inner, outer, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadialBurstPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
