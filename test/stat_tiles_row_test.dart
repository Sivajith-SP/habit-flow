import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitflow/app/theme/app_flow_tokens.dart';
import 'package:habitflow/controllers/habits/habits_state.dart';
import 'package:habitflow/views/dashboard/widgets/main_progress_card.dart';

void main() {
  testWidgets(
      'MainProgressCard renders without overflow on 360px small screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final notifier = ValueNotifier<DateTime>(today);

    // Build a realistic HabitsLoaded state
    const state = HabitsLoaded(
      habits: [],
      completedToday: 3,
      totalHabits: 4,
      weekProgress: [true, true, false, true, false, false, true],
      currentStreak: 1,
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => MaterialApp(
          theme: ThemeData(
            extensions: [HabitFlowTokens.light],
          ),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: MainProgressCard(
                habitsState: state,
                selectedDayNotifier: notifier,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    // Header
    expect(find.text("Today's progress"), findsOneWidget);

    // Streak pill
    expect(find.text('1 day streak'), findsOneWidget);

    // "habits done" label
    expect(find.text('habits done'), findsOneWidget);

    notifier.dispose();
  });

  testWidgets('StreakPill shows "Start a streak" when streak is 0',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final notifier = ValueNotifier<DateTime>(DateTime(2026, 9, 20));

    const state = HabitsLoaded(
      habits: [],
      completedToday: 0,
      totalHabits: 4,
      weekProgress: [false, false, false, false, false, false, false],
      currentStreak: 0,
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => MaterialApp(
          theme: ThemeData(extensions: [HabitFlowTokens.light]),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: MainProgressCard(
                habitsState: state,
                selectedDayNotifier: notifier,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Start a streak'), findsOneWidget);

    notifier.dispose();
  });

  testWidgets(
      'MainProgressCard renders in dark theme without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final notifier = ValueNotifier<DateTime>(DateTime(2026, 9, 20));

    const state = HabitsLoaded(
      habits: [],
      completedToday: 4,
      totalHabits: 4,
      weekProgress: [true, true, true, true, true, true, true],
      currentStreak: 7,
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            extensions: [HabitFlowTokens.dark],
          ),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: MainProgressCard(
                habitsState: state,
                selectedDayNotifier: notifier,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('7 day streak'), findsOneWidget);
    expect(find.text('Perfect day'), findsOneWidget);

    notifier.dispose();
  });

  testWidgets(
      'MainProgressCard displays accurate completion counts for selected past day',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
    final notifier = ValueNotifier<DateTime>(yesterday);

    final state = HabitsLoaded(
      habits: const [],
      completedToday: 6,
      totalHabits: 6,
      weekProgress: const [true, true, true, true, true, true, true],
      currentStreak: 2,
      weekDailyCompletions: const [5, 5, 5, 5, 5, 5, 5],
      weekDailyTotals: const [6, 6, 6, 6, 6, 6, 6],
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => MaterialApp(
          theme: ThemeData(
            extensions: [HabitFlowTokens.light],
          ),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: MainProgressCard(
                habitsState: state,
                selectedDayNotifier: notifier,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text("Yesterday's progress"), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text(' / 6 '), findsOneWidget);
    expect(find.text('1 missed'), findsOneWidget);

    notifier.dispose();
  });

  testWidgets(
      'MainProgressCard renders Perfect Day and Start a Streak side-by-side on same line without overflow on 360px screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    // Monday of the current week (or a past day)
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final notifier = ValueNotifier<DateTime>(monday);

    final state = HabitsLoaded(
      habits: const [],
      completedToday: 5,
      totalHabits: 5,
      weekProgress: const [true, false, false, false, false, false, false],
      currentStreak: 0,
      weekDailyCompletions: const [5, 0, 0, 0, 0, 0, 0],
      weekDailyTotals: const [5, 4, 4, 4, 4, 4, 4],
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => MaterialApp(
          theme: ThemeData(
            extensions: [HabitFlowTokens.light],
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: MainProgressCard(
                  habitsState: state,
                  selectedDayNotifier: notifier,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify no yellow ribbon overflow exception occurred
    expect(tester.takeException(), isNull);
    expect(find.text('Perfect day'), findsOneWidget);
    expect(find.text('Start a streak'), findsOneWidget);

    // Verify both pills are horizontally aligned on the same row, not stacked vertically
    final perfectDayCenter = tester.getCenter(find.text('Perfect day'));
    final streakCenter = tester.getCenter(find.text('Start a streak'));
    expect((perfectDayCenter.dy - streakCenter.dy).abs() < 2.5, isTrue,
        reason: 'Pills must sit side-by-side on the same line, not pushed down');

    notifier.dispose();
  });

  testWidgets(
      'MainProgressCard renders without overflow on 320px narrow screen for past day',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final notifier = ValueNotifier<DateTime>(monday);

    final state = HabitsLoaded(
      habits: const [],
      completedToday: 5,
      totalHabits: 5,
      weekProgress: const [true, false, false, false, false, false, false],
      currentStreak: 0,
      weekDailyCompletions: const [5, 0, 0, 0, 0, 0, 0],
      weekDailyTotals: const [5, 4, 4, 4, 4, 4, 4],
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => MaterialApp(
          theme: ThemeData(
            extensions: [HabitFlowTokens.light],
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: MainProgressCard(
                  habitsState: state,
                  selectedDayNotifier: notifier,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    notifier.dispose();
  });
}
