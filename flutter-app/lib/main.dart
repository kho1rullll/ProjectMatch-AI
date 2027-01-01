import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'core/data/mock_projects_data.dart';
import 'core/data/mock_stage4_data.dart';
import 'core/motion/app_scroll_behavior.dart';
import 'core/services/api_service.dart';
import 'core/state/app_session_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/login_page.dart';
import 'features/auth/register_page.dart';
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

class ProjectMatchApp extends StatefulWidget {
  const ProjectMatchApp({super.key});

  @override
  State<ProjectMatchApp> createState() => _ProjectMatchAppState();
}

class _ProjectMatchAppState extends State<ProjectMatchApp> {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  Future<void> _initDeepLinks() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        unawaited(_handleIncomingUri(initialUri));
      }
    } catch (_) {}

    _linkSub = _appLinks.uriLinkStream.listen(
      (uri) => unawaited(_handleIncomingUri(uri)),
      onError: (_) {},
    );
  }

  Future<void> _handleIncomingUri(Uri uri) async {
    if (uri.scheme != 'projectmatch' ||
        uri.host != 'auth' ||
        !uri.path.startsWith('/callback')) {
      return;
    }

    final errorParam = uri.queryParameters['error'];
    final tokenParam = uri.queryParameters['access_token'];
    final provider = (uri.queryParameters['provider'] ?? 'OAuth').toUpperCase();

    if (errorParam != null && errorParam.trim().isNotEmpty) {
      final ctx = rootNavigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        ScaffoldMessenger.of(ctx)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Login $provider gagal: $errorParam'),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      return;
    }

    if (tokenParam == null || tokenParam.trim().isEmpty) return;

    try {
      await ApiService.instance.init();
      final user = await ApiService.instance.completeOAuthSession(tokenParam);
      await AppSessionController.instance.completeLogin(
        githubUsername: user.githubUsername,
      );
      unawaited(MockStage4Controller.instance.loadFromBackend());
      unawaited(MockProjectsController.instance.loadFromBackend());
      rootNavigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const MainShellScreen(
            animateNavbarEntrance: true,
            skipInitialSkeleton: true,
          ),
        ),
        (route) => false,
      );
    } catch (e) {
      final ctx = rootNavigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        ScaffoldMessenger.of(ctx)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    }
  }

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
            '/main': (context) => const MainShellScreen(),
          },
        );
      },
    );
  }
}
