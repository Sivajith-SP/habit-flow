import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/router/app_routes.dart';
import '../../app/theme/app_flow_tokens.dart';
import '../../controllers/auth/auth_bloc.dart';
import '../../controllers/auth/auth_event.dart';
import '../../controllers/auth/auth_state.dart';
import '../../core/utils/validators.dart';
import 'widgets/login_cta_button.dart';
import 'widgets/login_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  late final AnimationController _entranceController;
  late final AnimationController _shakeController;
  Timer? _errorTimer;

  bool _isSuccess = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    )..forward();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _errorTimer?.cancel();
    _entranceController.dispose();
    _shakeController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showErrorToast(String message) {
    _errorTimer?.cancel();
    setState(() => _errorMessage = message);
    _shakeController.forward(from: 0);
    _errorTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _errorMessage = null);
      }
    });
  }

  void _login() {
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            LoginRequested(
              email: _emailController.text.trim(),
              password: _passwordController.text.trim(),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    final transitionDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 260);

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          final router = GoRouter.of(context);
          HapticFeedback.mediumImpact();
          setState(() {
            _errorMessage = null;
            _isSuccess = true;
          });
          Future.delayed(const Duration(milliseconds: 650), () {
            if (mounted) {
              router.go(AppRoutes.dashboard);
            }
          });
        }

        if (state is AuthFailure) {
          HapticFeedback.heavyImpact();
          _showErrorToast(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: tokens.background,
          body: Stack(
            children: [
              _AtmosphericCanvas(tokens: tokens, isDark: isDark),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(22.w, 18.h, 22.w, 22.h),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: (constraints.maxHeight - 40.h)
                                .clamp(0.0, double.infinity),
                            maxWidth: 420,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 6.h),
                                _StaggeredReveal(
                                  controller: _entranceController,
                                  start: 0.0,
                                  end: 0.45,
                                  disableAnimations: disableAnimations,
                                  child: _BrandLockup(tokens: tokens),
                                ),
                                if (!isKeyboardOpen) const Spacer(flex: 1),
                                AnimatedContainer(
                                  duration: transitionDuration,
                                  curve: Curves.easeOutCubic,
                                  height: isKeyboardOpen ? 14.h : 12.h,
                                ),
                                AnimatedSwitcher(
                                  duration: transitionDuration,
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  transitionBuilder: (child, animation) {
                                    return SizeTransition(
                                      sizeFactor: animation,
                                      axisAlignment: -1.0,
                                      child: FadeTransition(
                                        opacity: animation,
                                        child: ScaleTransition(
                                          scale: Tween<double>(
                                            begin: 0.92,
                                            end: 1.0,
                                          ).animate(animation),
                                          child: child,
                                        ),
                                      ),
                                    );
                                  },
                                  child: isKeyboardOpen
                                      ? const SizedBox.shrink(
                                          key: ValueKey('chips_hidden'),
                                        )
                                      : KeyedSubtree(
                                          key: const ValueKey('chips_visible'),
                                          child: _StaggeredReveal(
                                            controller: _entranceController,
                                            start: 0.10,
                                            end: 0.55,
                                            disableAnimations:
                                                disableAnimations,
                                            child: _FloatingHabitChips(
                                              tokens: tokens,
                                              disableAnimations:
                                                  disableAnimations,
                                            ),
                                          ),
                                        ),
                                ),
                                if (!isKeyboardOpen) const Spacer(flex: 1),
                                AnimatedContainer(
                                  duration: transitionDuration,
                                  curve: Curves.easeOutCubic,
                                  height: isKeyboardOpen ? 0 : 12.h,
                                ),
                                _StaggeredReveal(
                                  controller: _entranceController,
                                  start: 0.18,
                                  end: 0.65,
                                  disableAnimations: disableAnimations,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Welcome back',
                                        style: GoogleFonts.urbanist(
                                          fontSize: 36.sp,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.8,
                                          height: 1.08,
                                          color: tokens.text,
                                        ),
                                      ),
                                      AnimatedSwitcher(
                                        duration: transitionDuration,
                                        switchInCurve: Curves.easeOutCubic,
                                        switchOutCurve: Curves.easeInCubic,
                                        transitionBuilder: (child, animation) {
                                          return SizeTransition(
                                            sizeFactor: animation,
                                            axisAlignment: -1.0,
                                            child: FadeTransition(
                                              opacity: animation,
                                              child: child,
                                            ),
                                          );
                                        },
                                        child: isKeyboardOpen
                                            ? const SizedBox.shrink(
                                                key: ValueKey('sub_hidden'),
                                              )
                                            : Padding(
                                                key: const ValueKey(
                                                  'sub_visible',
                                                ),
                                                padding: EdgeInsets.only(
                                                  top: 8.h,
                                                ),
                                                child: Text(
                                                  'Sign in to pick up your daily rhythm.',
                                                  style: AppUrbanist.body(
                                                    color: tokens.mutedText,
                                                    fontSize: 15.5.sp,
                                                  ).copyWith(height: 1.4),
                                                ),
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                                AnimatedContainer(
                                  duration: transitionDuration,
                                  curve: Curves.easeOutCubic,
                                  height: isKeyboardOpen ? 14.h : 22.h,
                                ),
                                _StaggeredReveal(
                                  controller: _entranceController,
                                  start: 0.28,
                                  end: 0.85,
                                  disableAnimations: disableAnimations,
                                  child: AnimatedBuilder(
                                    animation: _shakeController,
                                    builder: (context, child) {
                                      final dx = disableAnimations
                                          ? 0.0
                                          : math.sin(
                                                  _shakeController.value *
                                                      math.pi *
                                                      4) *
                                              (1 - _shakeController.value) *
                                              9.0;
                                      return Transform.translate(
                                        offset: Offset(dx, 0),
                                        child: child,
                                      );
                                    },
                                    child: _FrostedFormCard(
                                      tokens: tokens,
                                      isDark: isDark,
                                      child: AutofillGroup(
                                        child: Form(
                                          key: _formKey,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _FieldLabel(
                                                text: 'Email',
                                                tokens: tokens,
                                              ),
                                              SizedBox(height: 8.h),
                                              LoginTextField(
                                                controller: _emailController,
                                                focusNode: _emailFocusNode,
                                                hintText: 'you@example.com',
                                                prefixIcon:
                                                    Icons.email_outlined,
                                                keyboardType:
                                                    TextInputType.emailAddress,
                                                autofillHints: const [
                                                  AutofillHints.email,
                                                ],
                                                validator: Validators.email,
                                                enabled:
                                                    !isLoading && !_isSuccess,
                                                onFieldSubmitted: (_) {
                                                  _passwordFocusNode
                                                      .requestFocus();
                                                },
                                              ),
                                              SizedBox(height: 18.h),
                                              _FieldLabel(
                                                text: 'Password',
                                                tokens: tokens,
                                              ),
                                              SizedBox(height: 8.h),
                                              LoginTextField(
                                                controller: _passwordController,
                                                focusNode: _passwordFocusNode,
                                                hintText: 'Enter your password',
                                                prefixIcon: Icons.lock_outline,
                                                isPassword: true,
                                                textInputAction:
                                                    TextInputAction.done,
                                                autofillHints: const [
                                                  AutofillHints.password,
                                                ],
                                                onFieldSubmitted: (_) =>
                                                    _login(),
                                                validator: Validators.password,
                                                enabled:
                                                    !isLoading && !_isSuccess,
                                              ),
                                              SizedBox(height: 8.h),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: TextButton(
                                                  onPressed: () {
                                                    // TODO: Forgot password
                                                  },
                                                  style: TextButton.styleFrom(
                                                    foregroundColor:
                                                        tokens.accent,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 4.w,
                                                      vertical: 4.h,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'Forgot password?',
                                                    style: GoogleFonts.urbanist(
                                                      fontSize: 13.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: tokens.accent,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(height: 14.h),
                                              LoginCtaButton(
                                                isLoading: isLoading,
                                                isSuccess: _isSuccess,
                                                onPressed: _login,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (!isKeyboardOpen)
                                  const Spacer(flex: 2)
                                else
                                  SizedBox(height: 18.h),
                                SizedBox(height: isKeyboardOpen ? 0 : 18.h),
                                _StaggeredReveal(
                                  controller: _entranceController,
                                  start: 0.45,
                                  end: 1.0,
                                  disableAnimations: disableAnimations,
                                  child: Center(
                                    child: _CreateAccountFooter(tokens: tokens),
                                  ),
                                ),
                                SizedBox(height: 6.h),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: MediaQuery.paddingOf(context).top + 8.h,
                left: 20.w,
                right: 20.w,
                child: IgnorePointer(
                  ignoring: _errorMessage == null,
                  child: AnimatedSlide(
                    duration: disableAnimations
                        ? Duration.zero
                        : const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    offset: _errorMessage == null
                        ? const Offset(0, -1.2)
                        : Offset.zero,
                    child: AnimatedOpacity(
                      duration: disableAnimations
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      opacity: _errorMessage == null ? 0.0 : 1.0,
                      child: _ErrorToastBanner(
                        message: _errorMessage ?? '',
                        tokens: tokens,
                        isDark: isDark,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AtmosphericCanvas extends StatelessWidget {
  final HabitFlowTokens tokens;
  final bool isDark;

  const _AtmosphericCanvas({
    required this.tokens,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final topTint =
        isDark ? const Color(0xFF1A1826) : const Color(0xFFEDE8F7);

    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [topTint, tokens.background],
            stops: const [0.0, 0.55],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              bottom: 150.h,
              left: -60.w,
              child: _SoftTintWash(
                size: 260.r,
                color: tokens.tileLavender.withValues(
                  alpha: isDark ? 0.22 : 0.65,
                ),
              ),
            ),
            Positioned(
              bottom: 110.h,
              right: -50.w,
              child: _SoftTintWash(
                size: 240.r,
                color: tokens.tileMint.withValues(
                  alpha: isDark ? 0.18 : 0.55,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftTintWash extends StatelessWidget {
  final double size;
  final Color color;

  const _SoftTintWash({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

class _StaggeredReveal extends StatelessWidget {
  final AnimationController controller;
  final double start;
  final double end;
  final bool disableAnimations;
  final Widget child;

  const _StaggeredReveal({
    required this.controller,
    required this.start,
    required this.end,
    required this.disableAnimations,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (disableAnimations) return child;

    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Transform.translate(
          offset: Offset(0, (1 - t) * 14),
          child: Opacity(opacity: t, child: child),
        );
      },
      child: child,
    );
  }
}

class _BrandLockup extends StatelessWidget {
  final HabitFlowTokens tokens;

  const _BrandLockup({required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40.r,
          height: 40.r,
          decoration: BoxDecoration(
            color: tokens.accent,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: tokens.accent.withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _FlowWavePainter(color: tokens.onAccent),
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          'HabitFlow',
          style: GoogleFonts.urbanist(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: tokens.text,
          ),
        ),
      ],
    );
  }
}

class _FlowWavePainter extends CustomPainter {
  final Color color;

  const _FlowWavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.24, size.height * 0.56)
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.42,
        size.width * 0.46,
        size.height * 0.58,
      )
      ..quadraticBezierTo(
        size.width * 0.58,
        size.height * 0.72,
        size.width * 0.76,
        size.height * 0.34,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_FlowWavePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _HabitChipSpec {
  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;
  final double phase;
  final double tiltAngle;

  const _HabitChipSpec({
    required this.label,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.phase,
    required this.tiltAngle,
  });
}

class _FloatingHabitChips extends StatefulWidget {
  final HabitFlowTokens tokens;
  final bool disableAnimations;

  const _FloatingHabitChips({
    required this.tokens,
    required this.disableAnimations,
  });

  @override
  State<_FloatingHabitChips> createState() => _FloatingHabitChipsState();
}

class _FloatingHabitChipsState extends State<_FloatingHabitChips>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  final Set<int> _completed = {};
  Timer? _loopTimer;
  int _activeStep = -1;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    if (!widget.disableAnimations) {
      _floatController.repeat();
      _loopTimer = Timer.periodic(
        const Duration(milliseconds: 1150),
        (_) => _advanceLoop(),
      );
    }
  }

  void _advanceLoop() {
    if (!mounted) return;
    setState(() {
      _activeStep = (_activeStep + 1) % 5;
      if (_activeStep == 4) {
        _completed.clear();
      } else {
        _completed.add(_activeStep);
      }
    });
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _floatController.dispose();
    super.dispose();
  }

  void _toggleChip(int index) {
    HapticFeedback.lightImpact();
    setState(() {
      if (_completed.contains(index)) {
        _completed.remove(index);
      } else {
        _completed.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = widget.tokens;
    final specs = [
      _HabitChipSpec(
        label: 'Meditate',
        icon: Icons.self_improvement_rounded,
        bg: tokens.tileLavender,
        fg: tokens.tileLavenderIcon,
        phase: 0.0,
        tiltAngle: -0.12,
      ),
      _HabitChipSpec(
        label: 'Hydrate',
        icon: Icons.water_drop_rounded,
        bg: tokens.tileMint,
        fg: tokens.tileMintIcon,
        phase: 0.25,
        tiltAngle: 0.08,
      ),
      _HabitChipSpec(
        label: 'Read 10m',
        icon: Icons.menu_book_rounded,
        bg: tokens.tileButter,
        fg: tokens.tileButterIcon,
        phase: 0.50,
        tiltAngle: 0.06,
      ),
      _HabitChipSpec(
        label: 'Journal',
        icon: Icons.edit_note_rounded,
        bg: tokens.tilePink,
        fg: tokens.tilePinkIcon,
        phase: 0.75,
        tiltAngle: -0.07,
      ),
    ];

    final placements = [
      (index: 0, alignment: const Alignment(-0.96, -0.78)),
      (index: 1, alignment: const Alignment(0.32, -0.86)),
      (index: 3, alignment: const Alignment(0.98, 0.30)),
      (index: 2, alignment: const Alignment(-0.42, 0.86)),
    ];

    bool isFaded(int index) =>
        _completed.contains(index) && _activeStep != index;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: SizedBox(
        width: double.infinity,
        height: 128.h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final item in placements)
              Align(
                alignment: item.alignment,
                child: _HabitChipItem(
                  spec: specs[item.index],
                  tokens: tokens,
                  isCompleted: _completed.contains(item.index),
                  isFaded: isFaded(item.index),
                  floatAnimation: _floatController,
                  disableAnimations: widget.disableAnimations,
                  onTap: () => _toggleChip(item.index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HabitChipItem extends StatefulWidget {
  final _HabitChipSpec spec;
  final HabitFlowTokens tokens;
  final bool isCompleted;
  final bool isFaded;
  final Animation<double> floatAnimation;
  final bool disableAnimations;
  final VoidCallback onTap;

  const _HabitChipItem({
    required this.spec,
    required this.tokens,
    required this.isCompleted,
    required this.isFaded,
    required this.floatAnimation,
    required this.disableAnimations,
    required this.onTap,
  });

  @override
  State<_HabitChipItem> createState() => _HabitChipItemState();
}

class _HabitChipItemState extends State<_HabitChipItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confettiController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void didUpdateWidget(_HabitChipItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isCompleted &&
        widget.isCompleted &&
        !widget.disableAnimations) {
      _confettiController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = widget.tokens;
    final spec = widget.spec;
    final completed = widget.isCompleted;

    final chip = GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.94 : 1.0,
        duration: widget.disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: widget.disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
          decoration: BoxDecoration(
            color: completed ? spec.bg : tokens.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: completed
                  ? spec.fg.withValues(alpha: 0.45)
                  : tokens.hairline,
              width: 1.2,
            ),
            boxShadow: tokens.cardShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: widget.disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                child: Icon(
                  completed ? Icons.check_circle_rounded : spec.icon,
                  key: ValueKey(completed),
                  size: 16.r,
                  color: spec.fg,
                ),
              ),
              SizedBox(width: 7.w),
              Text(
                spec.label,
                style: GoogleFonts.urbanist(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: completed ? spec.fg : tokens.text,
                  decoration:
                      completed ? TextDecoration.lineThrough : null,
                  decorationColor: spec.fg.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final withConfetti = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        chip,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _confettiController,
              builder: (context, _) {
                if (!_confettiController.isAnimating &&
                    _confettiController.value == 0) {
                  return const SizedBox.shrink();
                }
                if (_confettiController.isCompleted) {
                  return const SizedBox.shrink();
                }
                return CustomPaint(
                  painter: _ChipConfettiPainter(
                    progress: _confettiController.value,
                    colors: [
                      tokens.tileLavenderIcon,
                      tokens.tileMintIcon,
                      tokens.tileButterIcon,
                      tokens.tilePinkIcon,
                      tokens.accent,
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );

    final faded = AnimatedOpacity(
      duration: widget.disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      opacity: widget.isFaded ? 0.48 : 1.0,
      child: withConfetti,
    );

    final tilted = Transform.rotate(
      angle: spec.tiltAngle,
      child: faded,
    );

    if (widget.disableAnimations) return tilted;

    return AnimatedBuilder(
      animation: widget.floatAnimation,
      builder: (context, child) {
        final dy = math.sin(
              (widget.floatAnimation.value + spec.phase) * 2 * math.pi,
            ) *
            3.5.h;
        return Transform.translate(
          offset: Offset(0, dy),
          child: child,
        );
      },
      child: tilted,
    );
  }
}

class _ChipConfettiPainter extends CustomPainter {
  final double progress;
  final List<Color> colors;

  const _ChipConfettiPainter({
    required this.progress,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final center = Offset(size.width / 2, size.height / 2);
    final eased = Curves.easeOutCubic.transform(progress);
    final opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    const count = 14;

    for (var i = 0; i < count; i++) {
      final angle = (i / count) * 2 * math.pi + (i.isEven ? 0.15 : -0.15);
      final distance = (18.0 + (i % 3) * 10.0) * eased;
      final gravity = 8.0 * progress * progress;
      final pos = Offset(
        center.dx + math.cos(angle) * distance,
        center.dy + math.sin(angle) * distance + gravity,
      );
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      final radius = (2.8 - progress * 1.1).clamp(1.0, 3.0);
      if (i % 3 == 0) {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(progress * 4 + i);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 5, height: 3),
            const Radius.circular(1),
          ),
          paint,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(pos, radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ChipConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _FrostedFormCard extends StatelessWidget {
  final HabitFlowTokens tokens;
  final bool isDark;
  final Widget child;

  const _FrostedFormCard({
    required this.tokens,
    required this.isDark,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark
        ? tokens.surface.withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.74);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.88);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.36)
                : const Color(0x185B43B5),
            blurRadius: 32,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: EdgeInsets.fromLTRB(22.w, 26.h, 22.w, 24.h),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(color: borderColor, width: 1.2),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final HabitFlowTokens tokens;

  const _FieldLabel({
    required this.text,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.urbanist(
        fontSize: 13.sp,
        fontWeight: FontWeight.w700,
        color: tokens.text,
      ),
    );
  }
}

class _CreateAccountFooter extends StatelessWidget {
  final HabitFlowTokens tokens;

  const _CreateAccountFooter({required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6.w,
      runSpacing: 4.h,
      children: [
        Text(
          "Don't have an account?",
          style: AppUrbanist.body(color: tokens.mutedText),
        ),
        GestureDetector(
          onTap: () => context.go(AppRoutes.register),
          child: Container(
            padding: EdgeInsets.only(bottom: 1.5.h),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: tokens.accent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              'Create one',
              style: GoogleFonts.urbanist(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                color: tokens.text,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorToastBanner extends StatelessWidget {
  final String message;
  final HabitFlowTokens tokens;
  final bool isDark;

  const _ErrorToastBanner({
    required this.message,
    required this.tokens,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final errorColor =
        isDark ? const Color(0xFFF28B82) : const Color(0xFFD94F4F);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: isDark ? tokens.raised : tokens.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: errorColor.withValues(alpha: 0.45),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18.r,
            color: errorColor,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.urbanist(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: errorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
