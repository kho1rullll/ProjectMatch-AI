import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import 'bookmarks_page.dart';
import 'github_sync_page.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'projects_page.dart';

class MainLayout extends StatefulWidget {
  final int initialIndex;

  const MainLayout({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(
        onNavigateJobs: () => _onTabSelected(1),
        onNavigateGithub: () => _onTabSelected(3),
      ),
      const ProjectsPage(),
      BookmarksPage(
        onExploreJobs: () => _onTabSelected(1),
      ),
      const GithubSyncPage(),
      ProfilePage(
        onNavigateGithub: () => _onTabSelected(3),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: pages,
          ),

          // Floating Liquid Glass Bottom Navigation Bar (5 Mahasiswa tabs)
          Positioned(
            left: 14,
            right: 14,
            bottom: 18,
            child: _buildFloatingLiquidGlassNavBar()
                .animate()
                .fadeIn(delay: 260.ms, duration: 400.ms)
                .slideY(begin: 0.35, end: 0, curve: Curves.easeOutCubic),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingLiquidGlassNavBar() {
    return Container(
      height: 66,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDarkDeep.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1E0B38).withValues(alpha: 0.86),
                  const Color(0xFF2E1065).withValues(alpha: 0.80),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.24),
                width: 1.2,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 24,
                  right: 24,
                  height: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: 0.45),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(index: 0, label: 'Beranda', icon: LucideIcons.home),
                      _buildNavItem(index: 1, label: 'Lowongan', icon: LucideIcons.briefcase),
                      _buildNavItem(index: 2, label: 'Simpan', icon: LucideIcons.bookmark),
                      _buildNavItem(index: 3, label: 'GitHub', icon: LucideIcons.gitBranch),
                      _buildNavItem(index: 4, label: 'Akun', icon: LucideIcons.user),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final bool isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () => _onTabSelected(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 12 : 9,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accentLime.withValues(alpha: 0.20) : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? AppColors.accentLimeGlow.withValues(alpha: 0.55)
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 19,
              color: isSelected ? AppColors.accentLimeGlow : Colors.white70,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: AppColors.accentLimeGlow,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
