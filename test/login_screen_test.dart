import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitflow/app/router/app_routes.dart';
import 'package:habitflow/controllers/auth/auth_bloc.dart';
import 'package:habitflow/repositories/auth/auth_repository.dart';
import 'package:habitflow/views/auth/login_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  String? lastLoginEmail;
  String? lastLoginPassword;
  bool shouldFail = false;

  @override
  Future<void> login({required String email, required String password}) async {
    lastLoginEmail = email;
    lastLoginPassword = password;
    if (shouldFail) {
      throw Exception('Invalid email or password');
    }
  }

  @override
  Future<void> register({required String email, required String password}) async {}

  @override
  Future<void> logout() async {}

  @override
  Future<void> updateUserName(String name) async {}

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<void> deleteAccount({required String password}) async {}

  @override
  bool get isLoggedIn => false;

  @override
  String? get currentUserEmail => null;

  @override
  String? get currentUserId => null;

  @override
  String? get currentUserDisplayName => 'Sivajith';
}

Widget _buildTestApp(AuthBloc authBloc) {
  final router = GoRouter(
    initialLocation: AppRoutes.login,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Dashboard Screen')),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Register Screen')),
        ),
      ),
    ],
  );

  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (context, _) => BlocProvider.value(
      value: authBloc,
      child: MaterialApp.router(
        routerConfig: router,
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('LoginScreen UI Tests', () {
    testWidgets('renders HabitFlow header, cadence strip, and credentials form',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _FakeAuthRepository();
      final bloc = AuthBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(_buildTestApp(bloc));
      await tester.pump(const Duration(milliseconds: 750));

      expect(find.text('HabitFlow'), findsOneWidget);
      expect(find.text('Meditate'), findsOneWidget);
      expect(find.text('Hydrate'), findsOneWidget);
      expect(find.text('Read 10m'), findsOneWidget);
      expect(find.text('Journal'), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign in to pick up your daily rhythm.'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'you@example.com'),
          findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Enter your password'),
          findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Create one'), findsOneWidget);
    });

    testWidgets('automatically loops chip completion with confetti one after another',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _FakeAuthRepository();
      final bloc = AuthBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(_buildTestApp(bloc));
      await tester.pump(const Duration(milliseconds: 750));

      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);

      // First auto-loop step completes chip 0
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

      // Second auto-loop step completes chip 1
      await tester.pump(const Duration(milliseconds: 1150));
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));

      // Drain confetti animation cleanly
      await tester.pump(const Duration(milliseconds: 700));
    });

    testWidgets('collapses floating chips and subtitle smoothly when keyboard opens',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      final repo = _FakeAuthRepository();
      final bloc = AuthBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(_buildTestApp(bloc));
      await tester.pump(const Duration(milliseconds: 750));

      expect(find.text('Meditate'), findsOneWidget);
      expect(find.text('Journal'), findsOneWidget);
      expect(find.text('Sign in to pick up your daily rhythm.'), findsOneWidget);

      // Simulate keyboard appearing
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Meditate'), findsNothing);
      expect(find.text('Journal'), findsNothing);
      expect(find.text('Sign in to pick up your daily rhythm.'), findsNothing);
      expect(find.text('HabitFlow'), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('submits valid credentials and navigates to dashboard on success',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _FakeAuthRepository();
      final bloc = AuthBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(_buildTestApp(bloc));
      await tester.pump(const Duration(milliseconds: 750));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'you@example.com'),
        'sivajith@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your password'),
        'password123',
      );
      await tester.pump();

      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(repo.lastLoginEmail, equals('sivajith@example.com'));
      expect(repo.lastLoginPassword, equals('password123'));

      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Signed in'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.text('Dashboard Screen'), findsOneWidget);
    });

    testWidgets('shows error toast banner when AuthFailure is emitted',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _FakeAuthRepository()..shouldFail = true;
      final bloc = AuthBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(_buildTestApp(bloc));
      await tester.pump(const Duration(milliseconds: 750));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'you@example.com'),
        'sivajith@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your password'),
        'wrongpass1',
      );
      await tester.pump();

      await tester.tap(find.text('Sign in'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Something went wrong. Please try again.'), findsOneWidget);

      // Drain 3s auto-dismiss timer cleanly
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
