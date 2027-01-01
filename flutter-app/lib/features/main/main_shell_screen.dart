import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/data/mock_projects_data.dart';
import '../../core/data/mock_stage4_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/liquid_glass_container.dart';
import '../community/community_screen.dart';
import '../github/github_screen.dart';
import '../profile/profile_screen.dart';
import 'explore_projects_screen.dart';
import 'home_screen.dart';

class _NavTabSpec {
  final String label;
  final IconData icon;

  const _NavTabSpec({
    required this.label,
    required this.icon,
  });
}

/// Main Navigation Shell (`MainShellScreen`) lengkap 5 tab sesuai FigCraft:
/// - Tab 1: Beranda (`HomeScreen` — `05` / `05B`)
/// - Tab 2: Proyek (`ExploreProjectsScreen` — `06` / `06B`)
/// - Tab 3: Simpan / Komunitas (`CommunityScreen` — `07` / `07D` / `07E`)
/// - Tab 4: GitHub (`GithubScreen` — `07B` / `07C`)
/// - Tab 5: Akun / Profil (`ProfileScreen` — `08` / `08B` / `12A–12F`)
///
/// Fitur utama:
/// - [IndexedStack] menjaga posisi scroll & state setiap tab di memori.
/// - Transisi antar tab memakai Fast Cross-Fade (`160 ms`).
/// - Floating Dark-Navy Bottom Navigation Bar memakai
///   `LiquidGlassContainer(useBlur: true)` statis + animasi sliding pill biru aktif.
class MainShellScreen extends StatefulWidget {
  final int initialIndex;
  final bool animateNavbarEntrance;
  final bool skipInitialSkeleton;

  const MainShellScreen({
    super.key,
    this.initialIndex = 0,
    this.animateNavbarEntrance = false,
    this.skipInitialSkeleton = false,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen>
    with TickerProviderStateMixin {
  static const List<_NavTabSpec> _tabs = [
    _NavTabSpec(label: 'Beranda', icon: LucideIcons.house),
    _NavTabSpec(label: 'Proyek', icon: LucideIcons.briefcase),
    _NavTabSpec(label: 'Simpan', icon: LucideIcons.bookmark),
    _NavTabSpec(label: 'GitHub', icon: LucideIcons.gitBranch),
    _NavTabSpec(label: 'Akun', icon: LucideIcons.user),
  ];

  late int _currentIndex;
  late final AnimationController _tabFadeController;
  late final Animation<double> _tabFadeAnimation;

  late final AnimationController _navbarEntranceController;
  late final Animation<Offset> _navbarSlideAnimation;
  late final Animation<double> _navbarOpacityAnimation;
  bool _isNavbarAnimating = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _tabs.length - 1);
    _isNavbarAnimating = widget.animateNavbarEntrance;

    // Fast Cross-Fade (160 ms) antar tab di atas IndexedStack
    _tabFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      value: 1.0,
    );
    _tabFadeAnimation = CurvedAnimation(
      parent: _tabFadeController,
      curve: Curves.easeOutCubic,
    );

    // Animasi Floating Bottom Navbar meluncur naik saat baru masuk dari AuthScreen
    _navbarEntranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: widget.animateNavbarEntrance ? 0.0 : 1.0,
    );
    _navbarEntranceController.addStatusListener((status) {
      if (status == AnimationStatus.completed && _isNavbarAnimating && mounted) {
        setState(() => _isNavbarAnimating = false);
      }
    });
    _navbarSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 1.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _navbarEntranceController,
        curve: Curves.easeOutCubic,
      ),
    );
    _navbarOpacityAnimation = CurvedAnimation(
      parent: _navbarEntranceController,
      curve: const Interval(0.0, 0.72, curve: Curves.easeOut),
    );

    if (widget.animateNavbarEntrance) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _navbarEntranceController.forward();
        }
      });
    }

    if (!AppConfig.useMockMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        MockStage4Controller.instance.loadFromBackend();
        MockProjectsController.instance.loadFromBackend();
      });
    }
  }

  @override
  void dispose() {
    _tabFadeController.dispose();
    _navbarEntranceController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _currentIndex || index < 0 || index >= _tabs.length) return;
    setState(() => _currentIndex = index);
    _tabFadeController.forward(from: 0.15);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: scaffoldBg,
      extendBody: true,
      body: Stack(
        children: [
          // ===================================================================
          // 5 TAB PAGES: IndexedStack + Fast Cross-Fade (160 ms)
          // ===================================================================
          FadeTransition(
            opacity: _tabFadeAnimation,
            child: IndexedStack(
              index: _currentIndex,
              children: [
                HomeScreen(
                  onSwitchTab: _selectTab,
                  skipInitialSkeleton: widget.skipInitialSkeleton,
                ),
                ExploreProjectsScreen(onSwitchTab: _selectTab),
                CommunityScreen(onSwitchTab: _selectTab),
                const GithubScreen(),
                ProfileScreen(onSwitchTab: _selectTab),
              ],
            ),
          ),

          // ===================================================================
          // SUBTLE BOTTOM SCRIM FADE BEHIND FLOATING NAVBAR
          // ===================================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 98 + bottomInset,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      scaffoldBg.withValues(alpha: 0.0),
                      scaffoldBg.withValues(alpha: 0.86),
                      scaffoldBg,
                    ],
                    stops: const [0.0, 0.58, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // ===================================================================
          // FLOATING DARK-NAVY LIQUID GLASS BOTTOM NAVBAR
          // ===================================================================
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomInset > 0 ? bottomInset + 6 : 14,
            child: RepaintBoundary(
              child: SlideTransition(
                position: _navbarSlideAnimation,
                child: FadeTransition(
                  opacity: _navbarOpacityAnimation,
                  child: _FloatingLiquidGlassNavbar(
                    tabs: _tabs,
                    currentIndex: _currentIndex,
                    onSelectTab: _selectTab,
                    enableBlur: !_isNavbarAnimating,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating Dark-Navy Bottom Navigation Bar dengan
/// `LiquidGlassContainer(useBlur: true)` statis + sliding active blue pill.
class _FloatingLiquidGlassNavbar extends StatelessWidget {
  final List<_NavTabSpec> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final bool enableBlur;

  const _FloatingLiquidGlassNavbar({
    required this.tabs,
    required this.currentIndex,
    required this.onSelectTab,
    this.enableBlur = true,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      useBlur: enableBlur,
      blurSigma: 16,
      height: 68,
      borderRadius: BorderRadius.circular(999),
      backgroundColor: const Color(0xEE16233E),
      borderColor: Colors.white.withValues(alpha: 0.16),
      borderWidth: 1.0,
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF060E1F).withValues(alpha: 0.36),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
      padding: const EdgeInsets.all(6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          final count = tabs.length;

          const double activeWeight = 1.56;
          const double inactiveWeight = 1.0;
          final double totalWeight =
              activeWeight + (count - 1) * inactiveWeight;

          final double activeWidth = totalWidth * (activeWeight / totalWeight);
          final double inactiveWidth =
              totalWidth * (inactiveWeight / totalWeight);
          final double pillLeft = currentIndex * inactiveWidth;

          return Stack(
            children: [
              // Sliding Active Blue Pill
              AnimatedPositioned(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                left: pillLeft,
                top: 2,
                bottom: 2,
                width: activeWidth,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF2B5FD9),
                        Color(0xFF3367E6),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: const Color(0xFF93C5FD).withValues(alpha: 0.50),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.royalBlue.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),

              // 5 Interactive Tab Buttons
              Row(
                children: List.generate(count, (index) {
                  final tab = tabs[index];
                  final isActive = index == currentIndex;
                  final slotWidth = isActive ? activeWidth : inactiveWidth;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    width: slotWidth,
                    height: double.infinity,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => onSelectTab(index),
                        borderRadius: BorderRadius.circular(999),
                        splashColor: Colors.white.withValues(alpha: 0.08),
                        highlightColor: Colors.transparent,
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 160),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: isActive
                                ? Row(
                                    key: ValueKey('nav_active_${tab.label}'),
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        tab.icon,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          tab.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.fade,
                                          softWrap: false,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    key: ValueKey('nav_idle_${tab.label}'),
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        tab.icon,
                                        size: 17,
                                        color: const Color(0xFF94A3B8),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        tab.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
