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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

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
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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

  void _register() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      _shakeController.forward(from: 0);
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      HapticFeedback.heavyImpact();
      _showErrorToast('Passwords do not match');
      return;
    }

    context.read<AuthBloc>().add(
          RegisterRequested(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          ),
        );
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
                                  height: isKeyboardOpen ? 14.h : 16.h,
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
                                        'Create account',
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
                                                  'Start building your daily rhythm.',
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
                                  height: isKeyboardOpen ? 12.h : 16.h,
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
                                                text: 'Full name',
                                                tokens: tokens,
                                              ),
                                              SizedBox(height: 8.h),
                                              LoginTextField(
                                                controller: _nameController,
                                                focusNode: _nameFocusNode,
                                                hintText: 'Your name',
                                                prefixIcon:
                                                    Icons.person_outline,
                                                autofillHints: const [
                                                  AutofillHints.name,
                                                ],
                                                validator:
                                                    Validators.requiredField,
                                                enabled:
                                                    !isLoading && !_isSuccess,
                                                onFieldSubmitted: (_) {
                                                  _emailFocusNode
                                                      .requestFocus();
                                                },
                                              ),
                                              SizedBox(height: 12.h),
                                              AuthFieldLabel(
                                                text: 'Email',
                                                tokens: tokens,
                                              ),
                                              SizedBox(height: 6.h),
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
                                              SizedBox(height: 12.h),
                                              AuthFieldLabel(
                                                text: 'Password',
                                                tokens: tokens,
                                              ),
                                              SizedBox(height: 6.h),
                                              LoginTextField(
                                                controller: _passwordController,
                                                focusNode: _passwordFocusNode,
                                                hintText: 'Create a password',
                                                prefixIcon: Icons.lock_outline,
                                                isPassword: true,
                                                autofillHints: const [
                                                  AutofillHints.newPassword,
                                                ],
                                                validator: Validators.password,
                                                enabled:
                                                    !isLoading && !_isSuccess,
                                                onFieldSubmitted: (_) {
                                                  _confirmPasswordFocusNode
                                                      .requestFocus();
                                                },
                                              ),
                                              SizedBox(height: 12.h),
                                              AuthFieldLabel(
                                                text: 'Confirm password',
                                                tokens: tokens,
                                              ),
                                              SizedBox(height: 6.h),
                                              LoginTextField(
                                                controller:
                                                    _confirmPasswordController,
                                                focusNode:
                                                    _confirmPasswordFocusNode,
                                                hintText:
                                                    'Re-enter your password',
                                                prefixIcon: Icons.lock_outline,
                                                isPassword: true,
                                                textInputAction:
                                                    TextInputAction.done,
                                                autofillHints: const [
                                                  AutofillHints.newPassword,
                                                ],
                                                onFieldSubmitted: (_) =>
                                                    _register(),
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return 'Please confirm your password';
                                                  }
                                                  if (value !=
                                                      _passwordController
                                                          .text) {
                                                    return 'Passwords do not match';
                                                  }
                                                  return null;
                                                },
                                                enabled:
                                                    !isLoading && !_isSuccess,
                                              ),
                                              SizedBox(height: 16.h),
                                              LoginCtaButton(
                                                idleLabel: 'Create account',
                                                successLabel: 'Account created',
                                                isLoading: isLoading,
                                                isSuccess: _isSuccess,
                                                onPressed: _register,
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
                                      prompt: 'Already have an account?',
                                      actionLabel: 'Sign in',
                                      onTap: () => context.go(AppRoutes.login),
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
