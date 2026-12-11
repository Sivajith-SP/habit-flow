import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitflow/app/router/app_routes.dart';
import 'package:habitflow/app/theme/app_flow_tokens.dart';
import 'package:habitflow/views/onboarding/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildSubject({Brightness brightness = Brightness.light}) {
    final router = GoRouter(
      initialLocation: AppRoutes.onboarding,
      routes: [
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (_, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, state) => const Scaffold(body: Text('Login Placeholder')),
        ),
      ],
    );

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (_, child) => MaterialApp.router(
        theme: ThemeData(
          brightness: brightness,
          extensions: [
            brightness == Brightness.dark
                ? HabitFlowTokens.dark
                : HabitFlowTokens.light,
          ],
        ),
        routerConfig: router,
      ),
    );
  }

  testWidgets(
    'OnboardingScreen renders HabitFlow Dashboard/Statistics UI and completes to login',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      // Slide 1: Welcome + meditation asset + Dashboard mini-cards
      expect(find.text('Welcome to HabitFlow'), findsOneWidget);
      expect(find.text("Today's progress"), findsOneWidget);
      expect(find.text('3 / 4 done'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      // Advance to Slide 2: Statistics spline wave chart
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('Track Every Day'), findsOneWidget);
      expect(find.text('Weekly activity'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      // Interactive period switch on Slide 2
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly activity'), findsOneWidget);
      expect(find.text('88%'), findsOneWidget);

      // Advance to Slide 3: Dashboard MainProgressCard + UpNextCard + StadiumBorder rows
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Stay Motivated'), findsOneWidget);
      expect(find.text('33%'), findsOneWidget);
      expect(find.text('Mark as done'), findsOneWidget);

      // Interactive "Mark as done" toggle on Slide 3 updates progress ring to 67%
      await tester.tap(find.text('Mark as done'));
      await tester.pumpAndSettle();
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('67%'), findsOneWidget);

      // Complete onboarding -> navigates to login
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      expect(find.text('Login Placeholder'), findsOneWidget);
    },
  );
}
