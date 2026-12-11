import 'package:flutter/material.dart';

/// Visual layout type for each onboarding slide.
enum OnboardingSlideType {
  welcome,
  insights,
  buildHabits,
}

/// Model representing one onboarding page.
class OnboardingItem {
  final String title;
  final String subtitle;
  final String animation;
  final OnboardingSlideType slideType;
  final String? badgeLabel;
  final IconData? badgeIcon;

  const OnboardingItem({
    required this.title,
    required this.subtitle,
    required this.animation,
    this.slideType = OnboardingSlideType.welcome,
    this.badgeLabel,
    this.badgeIcon,
  });
}

const onboardingItems = [
  OnboardingItem(
    title: "Welcome to HabitFlow",
    subtitle: "Small habits lead to big transformations.",
    animation: "assets/lottie/welcome.json",
    slideType: OnboardingSlideType.welcome,
  ),
  OnboardingItem(
    title: "Track Every Day",
    subtitle: "Build consistency with simple daily habits.",
    animation: "assets/lottie/tracking.json",
    slideType: OnboardingSlideType.insights,
    badgeLabel: "Insights",
    badgeIcon: Icons.bar_chart_rounded,
  ),
  OnboardingItem(
    title: "Stay Motivated",
    subtitle: "Celebrate every milestone and never lose your streak.",
    animation: "assets/lottie/success.json",
    slideType: OnboardingSlideType.buildHabits,
    badgeLabel: "Build Habits",
    badgeIcon: Icons.track_changes_rounded,
  ),
];
