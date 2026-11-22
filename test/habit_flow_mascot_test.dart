import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitflow/app/theme/app_flow_tokens.dart';
import 'package:habitflow/views/dashboard/widgets/all_done_card.dart';
import 'package:habitflow/views/dashboard/widgets/habit_flow_mascot_widget.dart';
import 'package:habitflow/views/shell/app_shell.dart';
import 'package:lottie/lottie.dart';

Widget _wrapWidget(
  Widget child, {
  bool disableAnimations = false,
  void Function(int index)? onSelectTab,
}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      theme: ThemeData(extensions: [HabitFlowTokens.light]),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: disableAnimations,
        ),
        child: Scaffold(
          body: Center(
            child: onSelectTab != null
                ? AppShellScope(
                    selectTab: onSelectTab,
                    child: child,
                  )
                : child,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('HabitFlowMascotWidget Tests', () {
    testWidgets('renders Lottie celebration animation with repeat by default', (tester) async {
      await tester.pumpWidget(_wrapWidget(const HabitFlowMascotWidget(size: 200)));
      await tester.pump();

      final mascotFinder = find.byType(HabitFlowMascotWidget);
      expect(mascotFinder, findsOneWidget);
      final mascotWidget = tester.widget<HabitFlowMascotWidget>(mascotFinder);
      expect(mascotWidget.size, equals(200));
      expect(mascotWidget.assetPath, equals('assets/animations/mascot/mascot_celebration.json'));

      final lottieFinder = find.byType(Lottie);
      expect(lottieFinder, findsOneWidget);

      final lottie = tester.widget<Lottie>(lottieFinder);
      expect(lottie.repeat, isTrue);
      expect(lottie.animate, isTrue);
    });

    testWidgets('supports custom height for tight bottom spacing', (tester) async {
      await tester.pumpWidget(_wrapWidget(const HabitFlowMascotWidget(size: 200, height: 156)));
      await tester.pump();

      final mascotWidget = tester.widget<HabitFlowMascotWidget>(find.byType(HabitFlowMascotWidget));
      expect(mascotWidget.height, equals(156));
    });

    testWidgets('respects disableAnimations accessibility preference', (tester) async {
      await tester.pumpWidget(_wrapWidget(const HabitFlowMascotWidget(size: 200), disableAnimations: true));
      await tester.pump();

      expect(find.byType(HabitFlowMascotWidget), findsOneWidget);
      final lottieFinder = find.byType(Lottie);
      expect(lottieFinder, findsOneWidget);

      final lottie = tester.widget<Lottie>(lottieFinder);
      expect(lottie.animate, isFalse);
    });
  });

  group('AllDoneCard Widget Tests', () {
    testWidgets('renders AllDoneCard with HabitFlowMascotWidget with height 156.r and triggers callback', (tester) async {
      bool statsTapped = false;
      await tester.pumpWidget(
        _wrapWidget(
          AllDoneCard(onViewStats: () => statsTapped = true),
        ),
      );

      // Advance entrance animation
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.byType(AllDoneCard), findsOneWidget);
      final mascotFinder = find.byType(HabitFlowMascotWidget);
      expect(mascotFinder, findsOneWidget);
      final mascot = tester.widget<HabitFlowMascotWidget>(mascotFinder);
      expect(mascot.size, equals(200.r));
      expect(mascot.height, equals(156.r));
      expect(mascot.assetPath, contains('mascot_celebration.json'));

      expect(find.text('All done for today'), findsOneWidget);
      expect(find.text("Every habit is checked off. Rest up, we'll be back tomorrow."), findsOneWidget);
      expect(find.text('View my stats'), findsOneWidget);

      await tester.tap(find.text('View my stats'));
      expect(statsTapped, isTrue);
    });

    testWidgets('triggers AppShellScope.selectTab(2) when onViewStats is null', (tester) async {
      int? switchedToIndex;
      await tester.pumpWidget(
        _wrapWidget(
          const AllDoneCard(),
          onSelectTab: (idx) => switchedToIndex = idx,
        ),
      );

      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(find.text('View my stats'));
      expect(switchedToIndex, equals(2));
    });
  });
}
