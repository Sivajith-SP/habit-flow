import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habitflow/app/router/app_routes.dart';
import 'package:habitflow/controllers/auth/auth_bloc.dart';
import 'package:habitflow/repositories/auth/auth_repository.dart';
import 'package:habitflow/views/auth/register_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  String? lastRegisterEmail;
  String? lastRegisterPassword;
  bool shouldFail = false;

  @override
  Future<void> login({required String email, required String password}) async {}

  @override
  Future<void> register({required String email, required String password}) async {
    lastRegisterEmail = email;
    lastRegisterPassword = password;
    if (shouldFail) {
      throw Exception('Email already in use');
    }
  }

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
    initialLocation: AppRoutes.register,
    routes: [
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Dashboard Screen')),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Login Screen')),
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

  group('RegisterScreen UI Tests', () {
    testWidgets('renders HabitFlow header and frosted signup card',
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
      expect(find.text('Create account'), findsNWidgets(2));
      expect(find.text('Start building your daily rhythm.'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Your name'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'you@example.com'),
          findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Create a password'),
          findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Re-enter your password'),
          findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('collapses subtitle smoothly when keyboard opens',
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

      expect(find.text('Start building your daily rhythm.'), findsOneWidget);

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Start building your daily rhythm.'), findsNothing);
      expect(find.text('HabitFlow'), findsOneWidget);
    });

    testWidgets('submits valid registration and navigates to dashboard on success',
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
        find.widgetWithText(TextFormField, 'Your name'),
        'Sivajith',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'you@example.com'),
        'sivajith@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Create a password'),
        'password123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'password123',
      );
      await tester.pump();

      final submitButton = find.text('Create account').last;
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pump();

      expect(repo.lastRegisterEmail, equals('sivajith@example.com'));
      expect(repo.lastRegisterPassword, equals('password123'));

      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Account created'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.text('Dashboard Screen'), findsOneWidget);
    });

    testWidgets('shows validation error on password mismatch and error banner on AuthFailure',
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
        find.widgetWithText(TextFormField, 'Your name'),
        'Sivajith',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'you@example.com'),
        'sivajith@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Create a password'),
        'password123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'different123',
      );
      await tester.pump();

      final submitButton = find.text('Create account').last;
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pump();

      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(repo.lastRegisterEmail, isNull);

      // Now fix confirm password and trigger AuthFailure
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Re-enter your password'),
        'password123',
      );
      await tester.pump();

      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Something went wrong. Please try again.'), findsOneWidget);

      // Drain 3s auto-dismiss timer cleanly
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
