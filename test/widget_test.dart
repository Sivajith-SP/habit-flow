import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitflow/app/theme/app_flow_tokens.dart';
import 'package:habitflow/views/statistics/widgets/milestones_card.dart';
import 'package:habitflow/views/statistics/widgets/monthly_progress_card.dart';
import 'package:habitflow/views/statistics/widgets/statistics_overview_card.dart';
import 'package:habitflow/views/statistics/widgets/streak_card.dart';
import 'package:habitflow/views/statistics/widgets/weekly_progress_card.dart';

Widget _buildTestWrapper({
  required Widget child,
  Brightness brightness = Brightness.light,
  Size screenSize = const Size(360, 800),
}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      theme: ThemeData(
        brightness: brightness,
        extensions: [
          brightness == Brightness.dark
              ? HabitFlowTokens.dark
              : HabitFlowTokens.light,
        ],
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: child,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('Statistics Widgets Responsiveness Tests', () {
    testWidgets('MonthlyProgressCard renders without overflow on 320px narrow screen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _buildTestWrapper(
          screenSize: const Size(320, 700),
          child: const MonthlyProgressCard(
            monthlyCompleted: 42,
            monthlyTotal: 50,
            currentStreak: 7,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('monthly progress'), findsOneWidget);
      expect(find.text('7 day streak'), findsOneWidget);
      expect(find.text('84%'), findsOneWidget);
    });

    testWidgets('StatisticsOverviewCard renders without overflow on 320px narrow screen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _buildTestWrapper(
          screenSize: const Size(320, 700),
          child: const StatisticsOverviewCard(
            completedToday: 5,
            totalHabits: 7,
            currentStreak: 3,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text("Today's Rate"), findsOneWidget);
      expect(find.text('71%'), findsOneWidget);
      expect(find.text('Done Today'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('StreakCard renders without overflow on 320px narrow screen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _buildTestWrapper(
          screenSize: const Size(320, 700),
          child: const StreakCard(currentStreak: 14),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Current Streak'), findsOneWidget);
      expect(find.text('14 days'), findsOneWidget);
    });

    testWidgets('Statistics widgets render in dark mode without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _buildTestWrapper(
          brightness: Brightness.dark,
          child: const Column(
            children: [
              MonthlyProgressCard(
                monthlyCompleted: 15,
                monthlyTotal: 20,
                currentStreak: 5,
              ),
              SizedBox(height: 16),
              StatisticsOverviewCard(
                completedToday: 3,
                totalHabits: 4,
                currentStreak: 5,
              ),
              SizedBox(height: 16),
              StreakCard(currentStreak: 5),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('75%'), findsNWidgets(2));
      expect(find.text("Today's Rate"), findsOneWidget);
      expect(find.text('Done Today'), findsOneWidget);
    });

    testWidgets('MilestonesCard renders 3 milestone tiers matching reference mockup',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _buildTestWrapper(
          child: const MilestonesCard(currentStreak: 5),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Milestones'), findsOneWidget);
      expect(find.text('Streak & consistency levels'), findsOneWidget);
      // Streak 5: 3-day and 5-day are completed, 7-day is active
      expect(find.text('Getting Started'), findsOneWidget);
      expect(find.text('3-day streak'), findsOneWidget);
      expect(find.text('Building Momentum'), findsOneWidget);
      expect(find.text('5-day streak'), findsOneWidget);
      expect(find.text('On a Roll'), findsOneWidget);
      expect(find.text('7-day streak · 2 days to go'), findsOneWidget);
    });

    testWidgets('WeeklyProgressCard renders wave line chart without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _buildTestWrapper(
          screenSize: const Size(320, 700),
          child: const WeeklyProgressCard(
            weeklyProgress: [true, true, false, true, true, false, false],
            dailyCompletions: [4, 3, 2, 4, 3, 0, 0],
            dailyTotals: [4, 4, 4, 4, 4, 4, 4],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Weekly activity'), findsOneWidget);
      expect(find.text('Completion trend, Mon–Sun'), findsOneWidget);
      // All day labels present
      expect(find.text('M'), findsOneWidget);
      expect(find.text('W'), findsOneWidget);
      expect(find.text('F'), findsOneWidget);
    });
  });
}
