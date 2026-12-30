import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/curved_header_clipper.dart';
import '../auth/auth_screen.dart';
import '../splash/splash_screen.dart';

/// Placeholder Beranda sementara untuk Tahap 2 saat `AppConfig.useMockMode` aktif
/// sebelum Main Shell & Beranda penuh dibangun di tahap selanjutnya.
///
/// Menyediakan:
/// - Header Royal Blue melengkung dengan `Hero(tag: 'app-logo')` di kiri atas
///   sebagai target transisi dari `AuthScreen`.
/// - Kartu Hero "Rekomendasi #1" yang selaras dengan posisi morph
///   `Skeleton Handoff` dari `SplashScreen`.
/// - Panel uji cepat sesi lokal (Logout, Reset Onboarding, Toggle Tema)
///   agar seluruh skenario Tahap 2 mudah diverifikasi tanpa backend.
class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPadding = MediaQuery.of(context).padding.top;
    final scaffoldBg =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;

    return ListenableBuilder(
      listenable: Listenable.merge([
        AppSessionController.instance,
        ThemeController.instance,
      ]),
      builder: (context, _) {
        final session = AppSessionController.instance;

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Stack(
            children: [
              // Royal Blue Curved Header Backdrop
              SizedBox(
                height: topPadding + 168,
                width: double.infinity,
                child: Stack(
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        gradient: AppColors.figCraftRoyalGradient,
                      ),
                    ),
                    Positioned(
                      right: -60,
                      top: -70,
                      child: Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF60A5FA).withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -1,
                      height: 36,
                      child: ClipPath(
                        clipper: WhiteSheetCurveClipper(curveDepth: 28),
                        child: Container(color: scaffoldBg),
                      ),
                    ),
                  ],
                ),
              ),

              // Main Content
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Bar with Hero Logo at Top-Left
                      Row(
                        children: [
                          const Hero(
                            tag: kAppLogoHeroTag,
                            child: AppLogoMark(size: 34, borderRadius: 9),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ProjectMatch AI',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '@${session.githubUsername} • ${session.isGithubConnected ? 'GitHub Aktif' : 'Belum Sinkron'}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: const Color(0xFFDBEAFE),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _HeaderActionPill(
                            icon: isDark ? LucideIcons.sun : LucideIcons.moon,
                            onTap: () => ThemeController.instance.cycleThemeMode(),
                          ),
                          const SizedBox(width: 8),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _HeaderActionPill(
                                icon: LucideIcons.bell,
                                onTap: () {},
                              ),
                              if (session.unreadNotifications > 0)
                                Positioned(
                                  top: -3,
                                  right: -3,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.error,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: const Color(0xFF1D4ED8),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      '${session.unreadNotifications}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // Hero Recommendation Card #1 (aligned with Splash Skeleton Handoff)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AppColors.figCraftRoyalGradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.royalBlue.withValues(
                                alpha: isDark ? 0.25 : 0.22,
                              ),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.26),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          LucideIcons.sparkles,
                                          size: 12,
                                          color: Color(0xFFBAE6FD),
                                        ),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            'Rekomendasi #1',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECFDF5),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '94% Cocok',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF065F46),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Mobile Flutter & UI/UX Intern',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'PT Teknologi Nusantara  •  Remote  •  4 Bulan',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                color: const Color(0xFFDBEAFE),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _HeroTag('Flutter'),
                                _HeroTag('GitHub Sync'),
                                _HeroTag('UI Design'),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Placeholder info + Mock Session test panel
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  LucideIcons.flaskConical,
                                  size: 18,
                                  color: isDark
                                      ? AppColors.royalBlueLight
                                      : AppColors.royalBlue,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Beranda Placeholder (Tahap 2 Mock Mode)',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: headingColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Mock Mode: ${AppConfig.useMockMode ? 'AKTIF' : 'NONAKTIF'} • '
                              'isLoggedIn: ${session.isLoggedIn} • '
                              'hasSeenOnboarding: ${session.hasSeenOnboarding} • '
                              'GitHub: @${session.githubUsername}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: bodyColor,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).pushReplacement(
                                      PageRouteBuilder(
                                        transitionDuration:
                                            const Duration(milliseconds: 360),
                                        pageBuilder: (_, __, ___) =>
                                            const SplashScreen(),
                                        transitionsBuilder:
                                            (_, animation, __, child) =>
                                                FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(LucideIcons.play, size: 15),
                                  label: const Text('Tes Splash (Sudah Login)'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    await session.logout();
                                    if (!context.mounted) return;
                                    Navigator.of(context).pushReplacement(
                                      PageRouteBuilder(
                                        transitionDuration:
                                            const Duration(milliseconds: 420),
                                        pageBuilder: (_, __, ___) =>
                                            const AuthScreen(
                                          initialIsRegister: false,
                                        ),
                                        transitionsBuilder:
                                            (_, animation, __, child) =>
                                                FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(LucideIcons.logOut, size: 15),
                                  label: const Text('Keluar ke Login'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    await session.resetForTesting();
                                    if (!context.mounted) return;
                                    Navigator.of(context).pushReplacement(
                                      PageRouteBuilder(
                                        transitionDuration:
                                            const Duration(milliseconds: 360),
                                        pageBuilder: (_, __, ___) =>
                                            const SplashScreen(),
                                        transitionsBuilder:
                                            (_, animation, __, child) =>
                                                FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    LucideIcons.rotateCcw,
                                    size: 15,
                                  ),
                                  label: const Text('Reset Onboarding & Splash'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderActionPill extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderActionPill({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.24),
            ),
          ),
          child: Icon(icon, size: 17, color: Colors.white),
        ),
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  final String label;

  const _HeroTag(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
