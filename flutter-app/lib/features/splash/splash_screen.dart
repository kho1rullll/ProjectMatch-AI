import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../core/config/app_config.dart';
import '../../core/services/api_service.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_logo.dart';
import '../auth/auth_screen.dart';
import '../main/main_layout.dart';
import '../main/main_shell_screen.dart';
import '../onboarding/onboarding_screen.dart';

/// Splash Screen sesuai desain FigCraft `01 - Splash Screen`.
///
/// Menangani seluruh cabang sesi secara aman (dengan `try-catch` & fallback):
/// 1. `!hasSeenOnboarding && !isLoggedIn`: transisi Shared Element nyata
///    (`PageRouteBuilder`, `550 ms`, `Curves.easeInOutCubic`) dengan
///    `Hero(tag: 'app-logo')` meluncur mulus ke [OnboardingScreen].
/// 2. `hasSeenOnboarding && !isLoggedIn`: transisi Shared Element nyata
///    (`PageRouteBuilder`, `550 ms`, `Curves.easeInOutCubic`) dengan
///    `Hero(tag: 'app-logo')` langsung ke [AuthScreen] (Login) tanpa kedipan putih.
/// 3. `isLoggedIn`: transisi Skeleton Handoff nyata (`450 ms`) di mana kotak
///    logo biru meluncur berubah menjadi kerangka skeleton Kartu Hero di
///    Beranda tanpa layar putih.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _ringsScaleAnimation;
  late final Animation<double> _ringsOpacityAnimation;
  late final Animation<double> _copyOpacityAnimation;

  late final AnimationController _progressController;
  late final AnimationController _morphController;
  late final Animation<double> _morphAnimation;

  bool _isSkeletonHandoff = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    // Pastikan native splash langsung dilepas segera setelah frame pertama
    // Flutter ter-render agar tidak pernah menahan layar / terasa lambat.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();

    _ringsScaleAnimation = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _ringsOpacityAnimation = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.72, curve: Curves.easeOut),
    );
    _copyOpacityAnimation = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.22, 1.0, curve: Curves.easeOutCubic),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1220),
    )..forward();

    _morphController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _morphAnimation = CurvedAnimation(
      parent: _morphController,
      curve: Curves.easeInOutCubic,
    );

    _bootstrapSession();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _progressController.dispose();
    _morphController.dispose();
    super.dispose();
  }

  Future<void> _bootstrapSession() async {
    final stopwatch = Stopwatch()..start();
    bool hasSeenOnboarding = false;
    bool isLoggedIn = false;

    try {
      final session = AppSessionController.instance;
      if (!session.isInitialized) {
        await session.init().timeout(
              const Duration(seconds: 2),
              onTimeout: () {},
            );
      }

      hasSeenOnboarding = session.hasSeenOnboarding;
      isLoggedIn = session.isLoggedIn;

      if (!AppConfig.useMockMode) {
        try {
          final restored = await ApiService.instance
              .restoreSessionOnStartup()
              .timeout(
                const Duration(seconds: 3),
                onTimeout: () => false,
              );
          isLoggedIn = restored;
          if (restored != session.isLoggedIn) {
            await session.setLoggedIn(restored);
          }
        } catch (_) {
          isLoggedIn = false;
        }
      }
    } catch (_) {
      // Fallback aman agar tidak pernah freeze di Splash (misal pasca logout).
      hasSeenOnboarding = AppSessionController.instance.hasSeenOnboarding;
      isLoggedIn = false;
    }

    if (!mounted || _hasNavigated) return;

    // -------------------------------------------------------------------------
    // CABANG 1 & 2: BELUM LOGIN -> Shared Element Hero Transition
    // - !hasSeenOnboarding -> OnboardingScreen
    // - hasSeenOnboarding && !isLoggedIn -> AuthScreen (Login)
    // -------------------------------------------------------------------------
    if (!isLoggedIn) {
      final remainingMs = (1260 - stopwatch.elapsedMilliseconds).clamp(0, 1260);
      if (remainingMs > 0) {
        await Future<void>.delayed(Duration(milliseconds: remainingMs));
      }
      if (!mounted || _hasNavigated) return;

      final Widget targetPage = !hasSeenOnboarding
          ? const OnboardingScreen()
          : const AuthScreen(initialIsRegister: false);

      _navigateReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 550),
          reverseTransitionDuration: const Duration(milliseconds: 420),
          pageBuilder: (_, __, ___) => targetPage,
          transitionsBuilder: (_, animation, __, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: child,
            );
          },
        ),
      );
      return;
    }

    // -------------------------------------------------------------------------
    // CABANG 3: SUDAH LOGIN -> Skeleton Handoff Nyata (450 ms) ke Beranda
    // -------------------------------------------------------------------------
    final preMorphRemainingMs =
        (600 - stopwatch.elapsedMilliseconds).clamp(0, 600);
    if (preMorphRemainingMs > 0) {
      await Future<void>.delayed(Duration(milliseconds: preMorphRemainingMs));
    }
    if (!mounted || _hasNavigated) return;

    setState(() => _isSkeletonHandoff = true);
    await _morphController.forward();
    if (!mounted || _hasNavigated) return;

    // Jeda singkat anti-flicker sebelum cross-fade mulus ke Beranda
    await Future<void>.delayed(const Duration(milliseconds: 360));
    if (!mounted || _hasNavigated) return;

    const Widget homePage = AppConfig.useMockMode
        ? MainShellScreen(skipInitialSkeleton: true)
        : MainLayout();

    _navigateReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => homePage,
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: child,
          );
        },
      ),
    );
  }

  void _navigateReplacement(Route<void> route) {
    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;
    try {
      Navigator.of(context).pushReplacement(route);
    } catch (_) {
      // Fallback aman apabila konteks navigator belum siap.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushReplacement(route);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final scaffoldBg =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;

    return Scaffold(
      // Gunakan Royal Blue selama fase splash agar tidak pernah berkedip putih.
      backgroundColor:
          _isSkeletonHandoff ? scaffoldBg : const Color(0xFF1D4ED8),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          // Posisi awal logo biru di tengah layar (selaras FigCraft 01)
          const double logoSize = 96;
          final double logoCenterY = height * 0.37;
          final Rect startLogoRect = Rect.fromCenter(
            center: Offset(width / 2, logoCenterY),
            width: logoSize,
            height: logoSize,
          );

          // Posisi akhir blok skeleton Kartu Hero "Rekomendasi #1" di Beranda
          // (sejajar langsung di bawah curved header + search bar + judul section)
          final double headerHeight = topPadding + 152;
          final double heroTop = headerHeight + 50;
          final Rect targetHeroCardRect = Rect.fromLTWH(
            20,
            heroTop,
            (width - 40).clamp(240.0, double.infinity),
            212,
          );

          return AnimatedBuilder(
            animation: _morphAnimation,
            builder: (context, _) {
              final t = _morphAnimation.value;
              final splashOpacity = (1.0 - (t * 2.2)).clamp(0.0, 1.0);
              final skeletonBgOpacity = ((t - 0.10) / 0.90).clamp(0.0, 1.0);
              final heroSkeletonInnerOpacity =
                  ((t - 0.38) / 0.62).clamp(0.0, 1.0);
              final logoArtOpacity = (1.0 - (t * 2.4)).clamp(0.0, 1.0);

              final Rect currentRect =
                  Rect.lerp(startLogoRect, targetHeroCardRect, t) ??
                      startLogoRect;
              final double currentRadius = lerpDouble(24, 24, t) ?? 24;

              return Stack(
                children: [
                  // ===========================================================
                  // LAYER 1: BERANDA SKELETON BACKDROP (Muncul saat Skeleton Handoff)
                  // ===========================================================
                  if (_isSkeletonHandoff)
                    RepaintBoundary(
                      child: Opacity(
                        opacity: skeletonBgOpacity,
                        child: _BerandaSkeletonBackdrop(
                          isDark: isDark,
                          topPadding: topPadding,
                          bottomPadding: bottomPadding,
                          headerHeight: headerHeight,
                          heroCardTop: heroTop,
                          heroCardHeight: targetHeroCardRect.height,
                        ),
                      ),
                    ),

                  // ===========================================================
                  // LAYER 2: ROYAL BLUE DIAGONAL SPLASH BACKGROUND
                  // (#0B3BC2 -> #1D4ED8 -> #2563EB + 2 lingkaran besar lembut)
                  // ===========================================================
                  IgnorePointer(
                    child: Opacity(
                      opacity: (1.0 - t).clamp(0.0, 1.0),
                      child: RepaintBoundary(
                        child: Container(
                          width: double.infinity,
                          height: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: AppColors.splashRoyalGradient,
                          ),
                          child: Stack(
                            children: [
                              // Aksen lingkaran besar lembut pojok kanan atas
                              Positioned(
                                right: -88,
                                top: -78,
                                child: Container(
                                  width: 310,
                                  height: 310,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFF60A5FA)
                                        .withValues(alpha: 0.16),
                                  ),
                                ),
                              ),
                              // Aksen lingkaran besar lembut pojok kiri bawah
                              Positioned(
                                left: -98,
                                bottom: -56,
                                child: Container(
                                  width: 280,
                                  height: 280,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.08),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ===========================================================
                  // LAYER 3: CINCIN KONSENTRIS + BINGKAI + TEKS + PROGRESS BAR
                  // (TANPA BackdropFilter — 100% GPU-friendly 60fps)
                  // ===========================================================
                  if (splashOpacity > 0.01)
                    IgnorePointer(
                      child: Opacity(
                        opacity: splashOpacity,
                        child: Stack(
                          children: [
                            // 2 Cincin Lingkaran Konsentris + Bingkai Kotak (r=28)
                            Positioned(
                              left: width / 2 - 120,
                              top: logoCenterY - 120,
                              child: RepaintBoundary(
                                child: AnimatedBuilder(
                                  animation: _entryController,
                                  builder: (context, child) {
                                    return Opacity(
                                      opacity: _ringsOpacityAnimation.value,
                                      child: Transform.scale(
                                        scale: _ringsScaleAnimation.value,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: SizedBox(
                                    width: 240,
                                    height: 240,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        // Cincin konsentris luar (240x240)
                                        Container(
                                          width: 240,
                                          height: 240,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white
                                                .withValues(alpha: 0.03),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.14),
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                        // Cincin konsentris dalam (176x176)
                                        Container(
                                          width: 176,
                                          height: 176,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white
                                                .withValues(alpha: 0.055),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.20),
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                        // Bingkai kotak membulat semi-transparan (borderRadius: 28)
                                        Container(
                                          width: 128,
                                          height: 128,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(28),
                                            gradient: LinearGradient(
                                              colors: [
                                                Colors.white
                                                    .withValues(alpha: 0.18),
                                                Colors.white
                                                    .withValues(alpha: 0.08),
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.34),
                                              width: 1,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF071B54)
                                                    .withValues(alpha: 0.24),
                                                blurRadius: 26,
                                                offset: const Offset(0, 12),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Brand Title + Glass Pill Badge + 2-Line Subtitle
                            Positioned(
                              left: 24,
                              right: 24,
                              top: logoCenterY + 92,
                              child: RepaintBoundary(
                                child: FadeTransition(
                                  opacity: _copyOpacityAnimation,
                                  child: Column(
                                    children: [
                                      Text(
                                        'ProjectMatch AI',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.5,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 15,
                                          vertical: 7.5,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.white
                                                  .withValues(alpha: 0.16),
                                              Colors.white
                                                  .withValues(alpha: 0.09),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.28),
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              LucideIcons.sparkles,
                                              size: 13,
                                              color: Color(0xFFBAE6FD),
                                            ),
                                            const SizedBox(width: 7),
                                            Flexible(
                                              child: Text(
                                                'Pencocokan Proyek Mahasiswa Berbasis AI',
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 15),
                                      Text(
                                        'Hubungkan portofolio GitHub Anda dengan\nproyek riset dan industri yang paling relevan',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13.2,
                                          height: 1.5,
                                          color: const Color(0xFFE0EEFF),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Bottom Progress Bar + Status + Footer
                            Positioned(
                              left: 24,
                              right: 24,
                              bottom: bottomPadding + 34,
                              child: RepaintBoundary(
                                child: FadeTransition(
                                  opacity: _copyOpacityAnimation,
                                  child: Column(
                                    children: [
                                      AnimatedBuilder(
                                        animation: _progressController,
                                        builder: (context, _) {
                                          final progress = Curves.easeInOutCubic
                                              .transform(
                                                  _progressController.value);
                                          return Container(
                                            width: 152,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: 0.24),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            alignment: Alignment.centerLeft,
                                            child: FractionallySizedBox(
                                              widthFactor:
                                                  (0.18 + progress * 0.82)
                                                      .clamp(0.0, 1.0),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          999),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Memeriksa sesi mahasiswa',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFFE0EEFF),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'Versi 1.0 • Untuk Mahasiswa',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          color: const Color(0xFFDBEAFE)
                                              .withValues(alpha: 0.82),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ===========================================================
                  // LAYER 4: LOGO APP MARK
                  // - Belum Login: Hero(tag: 'app-logo') untuk Shared Element nyata
                  // - Sudah Login: Morphing ke Skeleton Kartu Hero di Beranda
                  // ===========================================================
                  Positioned.fromRect(
                    rect: currentRect,
                    child: RepaintBoundary(
                      child: _isSkeletonHandoff
                          ? _MorphingHeroSkeletonCard(
                              borderRadius: currentRadius,
                              logoOpacity: logoArtOpacity,
                              skeletonOpacity: heroSkeletonInnerOpacity,
                            )
                          : const Hero(
                              tag: kAppLogoHeroTag,
                              flightShuttleBuilder:
                                  appLogoHeroFlightShuttleBuilder,
                              child: AppLogoMark(
                                size: 96,
                                borderRadius: 24,
                              ),
                            ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Wadah biru yang melebar dari logo tengah menjadi blok skeleton Kartu Hero
/// "Rekomendasi #1" saat transisi `Skeleton Handoff` (`450 ms`).
class _MorphingHeroSkeletonCard extends StatelessWidget {
  final double borderRadius;
  final double logoOpacity;
  final double skeletonOpacity;

  const _MorphingHeroSkeletonCard({
    required this.borderRadius,
    required this.logoOpacity,
    required this.skeletonOpacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF133EA8),
            Color(0xFF1D4ED8),
            Color(0xFF2563EB),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: const Color(0xFF60A5FA).withValues(alpha: 0.42),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.royalBlue.withValues(alpha: 0.24),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (logoOpacity > 0.01)
            Opacity(
              opacity: logoOpacity,
              child: const AppLogoMark(
                size: 96,
                borderRadius: 24,
                showShadow: false,
              ),
            ),
          if (skeletonOpacity > 0.01)
            Opacity(
              opacity: skeletonOpacity,
              child: Skeletonizer(
                enabled: true,
                effect: ShimmerEffect(
                  baseColor: Colors.white.withValues(alpha: 0.20),
                  highlightColor: Colors.white.withValues(alpha: 0.45),
                  duration: const Duration(milliseconds: 1100),
                ),
                containersColor: Colors.white.withValues(alpha: 0.16),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 116,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          Container(
                            width: 82,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 230,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 170,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            width: 64,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 84,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 140,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          Container(
                            width: 72,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.30),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Elemen skeleton Beranda di sekeliling Kartu Hero "Rekomendasi #1" selama
/// transisi `Skeleton Handoff` agar menyatu langsung ke layout `HomeScreen`.
class _BerandaSkeletonBackdrop extends StatelessWidget {
  final bool isDark;
  final double topPadding;
  final double bottomPadding;
  final double headerHeight;
  final double heroCardTop;
  final double heroCardHeight;

  const _BerandaSkeletonBackdrop({
    required this.isDark,
    required this.topPadding,
    required this.bottomPadding,
    required this.headerHeight,
    required this.heroCardTop,
    required this.heroCardHeight,
  });

  @override
  Widget build(BuildContext context) {
    final scaffoldBg =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final shimmerEffect = ShimmerEffect(
      baseColor:
          isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBaseLight,
      highlightColor: isDark
          ? AppColors.shimmerHighlightDark
          : AppColors.shimmerHighlightLight,
      duration: const Duration(milliseconds: 1150),
    );

    return Container(
      color: scaffoldBg,
      child: Stack(
        children: [
          // Curved Royal Blue Top Header selaras dengan HomeScreen
          Container(
            height: headerHeight,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppColors.figCraftRoyalGradient,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
            ),
            padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 20),
            child: Skeletonizer(
              enabled: true,
              effect: ShimmerEffect(
                baseColor: Colors.white.withValues(alpha: 0.20),
                highlightColor: Colors.white.withValues(alpha: 0.45),
                duration: const Duration(milliseconds: 1150),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.26),
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 124,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 150,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    height: 48,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Section 1 Title Skeleton above Hero Card slot
          Positioned(
            top: headerHeight + 18,
            left: 20,
            right: 20,
            child: Skeletonizer(
              enabled: true,
              effect: shimmerEffect,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 170,
                    height: 16,
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  Container(
                    width: 68,
                    height: 13,
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Surrounding Skeleton Cards below Hero Card slot
          Positioned(
            top: heroCardTop + heroCardHeight + 14,
            left: 20,
            right: 20,
            bottom: bottomPadding + 92,
            child: Skeletonizer(
              enabled: true,
              effect: shimmerEffect,
              containersColor: cardBg,
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _SkeletonMiniCard(
                            cardBg: cardBg,
                            borderColor: borderColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SkeletonMiniCard(
                            cardBg: cardBg,
                            borderColor: borderColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SkeletonMiniCard(
                            cardBg: cardBg,
                            borderColor: borderColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: 175,
                      height: 16,
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SkeletonProjectRowCard(
                      cardBg: cardBg,
                      borderColor: borderColor,
                    ),
                    const SizedBox(height: 12),
                    _SkeletonProjectRowCard(
                      cardBg: cardBg,
                      borderColor: borderColor,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Floating Bottom Navbar Skeleton Pill
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomPadding > 0 ? bottomPadding + 6 : 14,
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: const Color(0xEA16233E),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonMiniCard extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;

  const _SkeletonMiniCard({
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 18,
            decoration: BoxDecoration(
              color: borderColor,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 64,
            height: 10,
            decoration: BoxDecoration(
              color: borderColor,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonProjectRowCard extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;

  const _SkeletonProjectRowCard({
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 170,
                      height: 14,
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 120,
                      height: 10,
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: borderColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}
