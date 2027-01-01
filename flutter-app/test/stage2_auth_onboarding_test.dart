import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projectmatch_ai/core/config/app_config.dart';
import 'package:projectmatch_ai/core/state/app_session_controller.dart';
import 'package:projectmatch_ai/core/theme/app_theme.dart';
import 'package:projectmatch_ai/features/auth/auth_screen.dart';
import 'package:projectmatch_ai/features/main/main_shell_screen.dart';
import 'package:projectmatch_ai/features/onboarding/onboarding_screen.dart';
import 'package:projectmatch_ai/features/splash/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    AppConfig.useMockMode = true;
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AppSessionController.instance.resetForTesting();
    await AppSessionController.instance.init();
  });

  test('AppConfig.useMockMode can be toggled & AppSessionController defaults match spec',
      () {
    expect(AppConfig.useMockMode, isTrue);
    AppConfig.useMockMode = false;
    expect(AppConfig.useMockMode, isFalse);
    AppConfig.useMockMode = true;
    final session = AppSessionController.instance;
    expect(session.isLoggedIn, isFalse);
    expect(session.hasSeenOnboarding, isFalse);
    expect(session.isGithubConnected, isTrue);
    expect(session.githubUsername, equals('rafipratama'));
    expect(session.unreadNotifications, equals(3));
  });

  testWidgets('SplashScreen routes to Onboarding when not logged in & onboarding unseen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );

    expect(find.text('ProjectMatch AI'), findsOneWidget);
    expect(find.text('Pencocokan Proyek Mahasiswa Berbasis AI'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(OnboardingScreen), findsOneWidget);

    // Cleanly unmount so periodic auto-slide timer is disposed
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('SplashScreen routes directly to AuthScreen when hasSeenOnboarding is true',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await AppSessionController.instance.setHasSeenOnboarding(true);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('SplashScreen performs Skeleton Handoff to Beranda when already logged in',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await AppSessionController.instance.setLoggedIn(true);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );

    // Initial splash beat + morph + anti-flicker hold (>= 400ms) + fade
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.byType(MainShellScreen), findsOneWidget);
  });

  testWidgets('OnboardingScreen loops infinitely from Slide 3 to Slide 1 and navigates to AuthScreen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const OnboardingScreen(),
      ),
    );

    expect(find.text('SKILL-TO-PROJECT MATCHING'), findsOneWidget);

    // Auto-slide after 3.5s -> Slide 2
    await tester.pump(const Duration(milliseconds: 3600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('KOLABORASI & REKAN TIM'), findsOneWidget);

    // Auto-slide -> Slide 3
    await tester.pump(const Duration(milliseconds: 3600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('MILESTONE & PORTOFOLIO NYATA'), findsOneWidget);

    // Auto-slide -> Infinite loop back to Slide 1
    await tester.pump(const Duration(milliseconds: 3600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('SKILL-TO-PROJECT MATCHING'), findsOneWidget);

    // Tap CTA -> sets hasSeenOnboarding & opens AuthScreen
    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(AppSessionController.instance.hasSeenOnboarding, isTrue);
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('AuthScreen Login mock submit accepts empty input, sets isLoggedIn, and navigates to Beranda',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const AuthScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Google'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('Backend FastAPI Aktif'), findsNothing);

    await tester.tap(find.text('Masuk'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(AppSessionController.instance.isLoggedIn, isTrue);
    expect(find.byType(MainShellScreen), findsOneWidget);
  });
}
