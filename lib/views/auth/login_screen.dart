import 'dart:async';
import 'dart:math' as math;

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
import 'widgets/auth_chrome.dart';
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
              AuthCanvas(tokens: tokens, isDark: isDark),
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
                                AuthStaggeredReveal(
                                  controller: _entranceController,
                                  start: 0.0,
                                  end: 0.45,
                                  disableAnimations: disableAnimations,
                                  child: AuthBrandLockup(tokens: tokens),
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
                                          child: AuthStaggeredReveal(
                                            controller: _entranceController,
                                            start: 0.10,
                                            end: 0.55,
                                            disableAnimations:
                                                disableAnimations,
                                            child: AuthFloatingHabitChips(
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
                                AuthStaggeredReveal(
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
                                AuthStaggeredReveal(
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
                                    child: AuthFrostedCard(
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
                                              AuthFieldLabel(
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
                                              AuthFieldLabel(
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
                                AuthStaggeredReveal(
                                  controller: _entranceController,
                                  start: 0.45,
                                  end: 1.0,
                                  disableAnimations: disableAnimations,
                                  child: Center(
                                    child: AuthFooterLink(
                                      tokens: tokens,
                                      prompt: "Don't have an account?",
                                      actionLabel: 'Create one',
                                      onTap: () =>
                                          context.go(AppRoutes.register),
                                    ),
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
                      child: AuthErrorBanner(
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
