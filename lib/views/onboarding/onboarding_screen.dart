import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/router/app_routes.dart';
import '../../app/theme/app_curves.dart';
import '../../app/theme/app_durations.dart';
import '../../app/theme/app_flow_tokens.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/constants/app_constants.dart';
import 'onboarding_items.dart';
import 'widgets/onboarding_bottom_bar.dart';
import 'widgets/onboarding_page.dart';
import 'widgets/page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  double _currentPageValue = 0.0;
  int get _currentPage => _currentPageValue.round();
  bool get _isFirstPage => _currentPage == 0;
  bool get _isLastPage => _currentPage == onboardingItems.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPageValue = _pageController.page ?? 0.0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.hasSeenOnboarding, true);

    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  Future<void> _nextPage() async {
    if (_isLastPage) {
      await _completeOnboarding();
      return;
    }

    _pageController.nextPage(
      duration: AppDurations.normal,
      curve: AppCurves.standard,
    );
  }

  void _skip() {
    _pageController.animateToPage(
      onboardingItems.length - 1,
      duration: AppDurations.normal,
      curve: AppCurves.emphasized,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Column(
          children: [
            // Raised stadium-pill Skip action matching DashboardHeader (hidden on last page)
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                4.h,
                AppSpacing.lg,
                0,
              ),
              child: Align(
                alignment: Alignment.topRight,
                child: AnimatedOpacity(
                  opacity: _isLastPage ? 0.0 : 1.0,
                  duration: AppDurations.normal,
                  child: IgnorePointer(
                    ignoring: _isLastPage,
                    child: GestureDetector(
                      onTap: _skip,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 7.h,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.raised,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: Theme.of(context).brightness ==
                                  Brightness.dark
                              ? null
                              : tokens.cardShadow,
                          border: Theme.of(context).brightness ==
                                  Brightness.dark
                              ? Border.all(color: tokens.border, width: 1)
                              : null,
                        ),
                        child: Text(
                          "Skip",
                          style: AppUrbanist.body(
                            color: tokens.text,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // PageView containing onboarding slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingItems.length,
                itemBuilder: (context, index) {
                  final pageOffset = index - _currentPageValue;
                  return OnboardingPage(
                    item: onboardingItems[index],
                    pageOffset: pageOffset,
                  );
                },
              ),
            ),

            // Bottom Controls: Centered Page Indicator, Full-Width Pill CTA, and Login Link
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PageIndicator(
                    pageValue: _currentPageValue,
                    itemCount: onboardingItems.length,
                  ),

                  SizedBox(height: AppSpacing.md),

                  OnboardingBottomBar(
                    isFirstPage: _isFirstPage,
                    isLastPage: _isLastPage,
                    onSkip: _skip,
                    onNext: _nextPage,
                  ),

                  SizedBox(height: AppSpacing.sm),

                  // Fixed-height slot for "Already have an account? Log in" on Slide 1
                  // so the CTA button and indicator do not shift vertically across pages.
                  AnimatedOpacity(
                    opacity: _isFirstPage ? 1.0 : 0.0,
                    duration: AppDurations.fast,
                    child: IgnorePointer(
                      ignoring: !_isFirstPage,
                      child: GestureDetector(
                        onTap: _completeOnboarding,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                          child: Text.rich(
                            TextSpan(
                              text: "Already have an account? ",
                              style: AppUrbanist.body(
                                color: tokens.mutedText,
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                TextSpan(
                                  text: "Log in",
                                  style: AppUrbanist.body(
                                    color: tokens.text,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
