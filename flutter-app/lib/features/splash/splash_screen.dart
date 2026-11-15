import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/curved_header_clipper.dart';
import '../auth/login_page.dart';
import '../main/main_layout.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrapSession();
  }

  Future<void> _bootstrapSession() async {
    final results = await Future.wait<bool>([
      ApiService.instance.restoreSessionOnStartup(),
      Future<bool>.delayed(const Duration(milliseconds: 1700), () => true),
    ]);

    if (!mounted) return;
    final hasValidSession = results[0];
    final targetPage = hasValidSession ? const MainLayout() : const LoginPage();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 850),
        pageBuilder: (context, animation, secondaryAnimation) => targetPage,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          );
          return Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.splashGradient,
                ),
              ),
              ClipPath(
                clipper: BottomCircularRevealClipper(progress: curved.value),
                child: child,
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1A0736),
                  Color(0xFF2E1065),
                  Color(0xFF6D28D9),
                  Color(0xFF4D7C0F),
                ],
                stops: [0.0, 0.45, 0.80, 1.0],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentLimeGlow.withValues(alpha: 0.45),
                          width: 1.5,
                        ),
                      ),
                    )
                        .animate(onPlay: (controller) => controller.repeat())
                        .rotate(duration: 6000.ms),
                    const Hero(
                      tag: 'brand_logo_hero',
                      child: BrandLogoIcon(size: BrandSize.xl),
                    )
                        .animate()
                        .fadeIn(duration: 650.ms)
                        .scale(
                          begin: const Offset(0.7, 0.7),
                          end: const Offset(1.0, 1.0),
                          duration: 750.ms,
                          curve: Curves.easeOutBack,
                        ),
                  ],
                ),
                const SizedBox(height: 26),
                const Hero(
                  tag: 'brand_title_hero',
                  child: BrandTitle(
                    isDark: true,
                    size: BrandSize.xl,
                    mainAxisSize: MainAxisSize.min,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 550.ms)
                    .slideY(begin: 0.25, end: 0, curve: Curves.easeOut),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDarkDeep.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.accentLimeGlow.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.sparkles,
                        size: 13,
                        color: AppColors.accentLimeGlow,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'AI Career Automation Platform',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentLimeGlow,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 550.ms, duration: 550.ms)
                    .slideY(begin: 0.25, end: 0, curve: Curves.easeOut),
              ],
            ),
          ),
          Positioned(
            bottom: 48,
            child: Column(
              children: [
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.accentLimeGlow),
                  ),
                ).animate().fadeIn(delay: 650.ms, duration: 400.ms),
                const SizedBox(height: 12),
                Text(
                  'Memeriksa sesi mahasiswa...',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ).animate().fadeIn(delay: 750.ms, duration: 400.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
