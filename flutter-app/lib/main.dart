import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'core/config/app_config.dart';
import 'core/motion/app_scroll_behavior.dart';
import 'core/services/api_service.dart';
import 'core/state/app_session_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/login_page.dart';
import 'features/auth/register_page.dart';
import 'features/main/main_layout.dart';
import 'features/main/main_shell_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/splash/splash_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> _initServicesSafely() async {
  try {
    await Future.wait<void>([
      ThemeController.instance.init().catchError((_) {}),
      AppSessionController.instance.init().catchError((_) {}),
      ApiService.instance.init().catchError((_) {}),
    ]);
  } catch (_) {
    // Fallback aman agar proses inisialisasi tidak pernah menggantung aplikasi.
  }
}

void main() {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  ApiService.instance.onUnauthorized = () {
    AppSessionController.instance.setLoggedIn(false);
    rootNavigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/login',
      (route) => false,
    );
  };

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const ProjectMatchApp());

  // Lepaskan native splash segera setelah frame pertama Flutter ter-render
  // tanpa menunggu proses async yang berisiko menggantung.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    FlutterNativeSplash.remove();
  });

  unawaited(_initServicesSafely());
}

class ProjectMatchApp extends StatelessWidget {
  const ProjectMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: rootNavigatorKey,
          title: 'ProjectMatch AI',
          debugShowCheckedModeBanner: false,
          scrollBehavior: const AppScrollBehavior(),
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeController.instance.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 250),
          themeAnimationCurve: Curves.easeInOut,
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/onboarding': (context) => const OnboardingScreen(),
            '/login': (context) => const LoginPage(),
            '/register': (context) => const RegisterPage(),
            '/main': (context) => AppConfig.useMockMode
                ? const MainShellScreen()
                : const MainLayout(),
          },
        );
      },
    );
  }
}
