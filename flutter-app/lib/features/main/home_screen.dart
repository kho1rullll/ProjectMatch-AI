import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/data/mock_projects_data.dart';
import '../../core/data/mock_stage4_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_skeleton_wrapper.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/figcraft_search_bar.dart';
import '../notifications/notification_screen.dart';
import '../projects/project_detail_screen.dart';
import '../projects/workspace_screen.dart';
import '../search/search_screen.dart';

/// Halaman Beranda (`05 - Home Dashboard` & `05B - GitHub Belum Terhubung`).
///
/// Mendengarkan [AppSessionController.isGithubConnected] & `unreadNotifications`,
/// menjalankan simulasi delay `650 ms` pada muatan awal dan pull-to-refresh
/// dengan [AppSkeletonWrapper] (`Shimmer -> Fade`).
class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;
  final bool skipInitialSkeleton;

  const HomeScreen({
    super.key,
    required this.onSwitchTab,
    this.skipInitialSkeleton = false,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late bool _isLoading;
  Timer? _loadingTimer;

  @override
  void initState() {
    super.initState();
    _isLoading = AppConfig.useMockMode && !widget.skipInitialSkeleton;
    if (_isLoading) {
      _triggerMockLoad();
    }
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    super.dispose();
  }

  void _triggerMockLoad() {
    _loadingTimer?.cancel();
    if (!_isLoading && mounted) {
      setState(() => _isLoading = true);
    }
    _loadingTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
    });
  }

  Future<void> _handleRefresh() async {
    if (!AppConfig.useMockMode) {
      if (mounted) setState(() => _isLoading = true);
      await Future.wait<void>([
        MockStage4Controller.instance.loadFromBackend(),
        MockProjectsController.instance.loadFromBackend(refreshLive: true),
      ]);
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    _loadingTimer?.cancel();
    if (mounted) {
      setState(() => _isLoading = true);
    }
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  void _openSearch() {
    Navigator.of(context).push(
      buildSearchHeroRoute<void>(
        SearchScreen(
          heroTag: kHomeSearchBarHeroTag,
          onRequestConnectGithub: () => widget.onSwitchTab(3),
        ),
      ),
    );
  }

  void _openProjectDetail(MockProject project) {
    Navigator.of(context).push(
      cupertinoRoute<void>(
        ProjectDetailScreen(
          project: project,
          onRequestConnectGithub: () => widget.onSwitchTab(3),
        ),
      ),
    );
  }

  void _openWorkspace(String workspaceId) {
    Navigator.of(context).push(
      cupertinoRoute<void>(
        WorkspaceScreen(workspaceId: workspaceId),
      ),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push(
      cupertinoRoute<void>(
        NotificationScreen(onSwitchTab: widget.onSwitchTab),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return ListenableBuilder(
      listenable: Listenable.merge([
        AppSessionController.instance,
        MockProjectsController.instance,
        MockStage4Controller.instance,
      ]),
      builder: (context, _) {
        final session = AppSessionController.instance;
        final store = MockProjectsController.instance;
        final profileStore = MockStage4Controller.instance;
        final isGithubConnected = session.isGithubConnected;
        final unreadCount = session.unreadNotifications;

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE CURVED HERO HEADER (Identik di 05 & 05B)
              // ===============================================================
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: AppColors.figCraftRoyalGradient,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned(
                      right: -48,
                      top: -52,
                      child: IgnorePointer(
                        child: Container(
                          width: 210,
                          height: 210,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                const Color(0xFF60A5FA).withValues(alpha: 0.18),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -62,
                      bottom: -58,
                      child: IgnorePointer(
                        child: Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 20),
                      child: Column(
                        children: [
                          // Top Row: Hero Logo + Greeting + Notification Bell
                          Row(
                            children: [
                              const Hero(
                                tag: kAppLogoHeroTag,
                                flightShuttleBuilder:
                                    appLogoHeroFlightShuttleBuilder,
                                child: AppLogoMark(size: 38, borderRadius: 11),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ProjectMatch AI',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.25,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      'Halo, ${profileStore.fullName} • ${profileStore.prodiShort}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: const Color(0xFFDBEAFE),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Notification Bell with conditional badge
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Material(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      onTap: _openNotifications,
                                      customBorder: const CircleBorder(),
                                      child: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.28),
                                          ),
                                        ),
                                        child: const Icon(
                                          LucideIcons.bell,
                                          size: 19,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (unreadCount > 0)
                                    Positioned(
                                      top: -2,
                                      right: -2,
                                      child: Container(
                                        constraints: const BoxConstraints(
                                          minWidth: 18,
                                          minHeight: 18,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.error,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: const Color(0xFF1D4ED8),
                                            width: 1.5,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          unreadCount > 9
                                              ? '9+'
                                              : '$unreadCount',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 10,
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

                          const SizedBox(height: 16),

                          // Hero Search Bar -> SearchScreen
                          FigCraftSearchBarTrigger(
                            heroTag: kHomeSearchBarHeroTag,
                            placeholder: 'Cari proyek AI, Web, Mobile...',
                            onTap: _openSearch,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // SCROLLABLE DASHBOARD BODY (Shimmer -> Fade via AppSkeletonWrapper)
              // ===============================================================
              Expanded(
                child: RefreshIndicator(
                  color: isDark
                      ? AppColors.royalBlueAdaptive
                      : AppColors.royalBlue,
                  backgroundColor: isDark ? AppColors.cardDark : Colors.white,
                  displacement: 18,
                  edgeOffset: 4,
                  onRefresh: _handleRefresh,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      20,
                      18,
                      20,
                      bottomPadding + 120,
                    ),
                    child: AppSkeletonWrapper(
                      isLoading: _isLoading,
                      child: isGithubConnected
                          ? _buildGithubConnectedBody(
                              isDark: isDark,
                              store: store,
                            )
                          : _buildGithubDisconnectedBody(
                              isDark: isDark,
                              store: store,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Desain `05 - Beranda (Home Dashboard)` saat `isGithubConnected == true`.
  Widget _buildGithubConnectedBody({
    required bool isDark,
    required MockProjectsController store,
  }) {
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final heroProject = store.heroRecommendation;
    final activeWorkspaces = store.activeWorkspaces;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section 1 Header
        Row(
          children: [
            Expanded(
              child: Text(
                'Rekomendasi AI Untukmu',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: headingColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => widget.onSwitchTab(1),
              child: Text(
                'Lihat semua',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Hero Recommendation Glass Card (94% Cocok)
        RepaintBoundary(
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: () => _openProjectDetail(heroProject),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: double.infinity,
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
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.royalBlue.withValues(
                      alpha: isDark ? 0.28 : 0.24,
                    ),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned(
                    right: -36,
                    top: -36,
                    child: IgnorePointer(
                      child: Container(
                        width: 155,
                        height: 155,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF60A5FA).withValues(alpha: 0.22),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badges Row: Rekomendasi #1 | 94% Cocok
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
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.26),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      LucideIcons.sparkles,
                                      size: 12,
                                      color: Colors.white,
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
                                  color: const Color(0xFF10B981)
                                      .withValues(alpha: 0.24),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: const Color(0xFF34D399)
                                        .withValues(alpha: 0.65),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6.5,
                                      height: 6.5,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF34D399),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '${heroProject.matchScore}% Cocok',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFFECFDF5),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          heroProject.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 19.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.35,
                            height: 1.24,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          heroProject.organization,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: const Color(0xFFDBEAFE),
                          ),
                        ),
                        const SizedBox(height: 13),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: heroProject.skills.take(4).map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.24),
                                ),
                              ),
                              child: Text(
                                skill,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Kuota ${heroProject.quotaFilled}/${heroProject.quotaTotal}  •  Tutup ${heroProject.deadline}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: const Color(0xFFDBEAFE),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Buka',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.royalBlue,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  const Icon(
                                    LucideIcons.arrowRight,
                                    size: 14,
                                    color: AppColors.royalBlue,
                                  ),
                                ],
                              ),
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
        ),
        ),

        const SizedBox(height: 14),

        // Quick Stats Row: Cocok Tinggi | Proyek Aktif | Skor GitHub
        Row(
          children: [
            Expanded(
              child: _QuickStatCard(
                value: AppConfig.useMockMode
                    ? '12'
                    : '${store.allProjects.where((p) => p.matchScore >= 60).length}',
                label: 'Cocok Tinggi',
                valueColor: primaryBlue,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickStatCard(
                value: '${activeWorkspaces.length}',
                label: 'Proyek Aktif',
                valueColor: AppColors.success,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickStatCard(
                value: '${MockStage4Controller.instance.githubScore}%',
                label: 'Skor GitHub',
                valueColor: headingColor,
                isDark: isDark,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Section 2 Header: Proyek & Milestone Aktif | 2 berjalan
        Row(
          children: [
            Expanded(
              child: Text(
                'Proyek & Milestone Aktif',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: headingColor,
                ),
              ),
            ),
            Text(
              '${activeWorkspaces.length} berjalan',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: mutedColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Active Workspace Cards (Chatbot Akademik RAG 68% & Smart Parking IoT Kampus 82%)
        ...activeWorkspaces.map((ws) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ActiveMilestoneCard(
              workspace: ws,
              isDark: isDark,
              onTap: () => _openWorkspace(ws.id),
            ),
          );
        }),
      ],
    );
  }

  /// Desain `05B - Beranda (GitHub Belum Terhubung)` saat `isGithubConnected == false`.
  Widget _buildGithubDisconnectedBody({
    required bool isDark,
    required MockProjectsController store,
  }) {
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final popularProjects = store.homePopularProjects;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section 1 Header
        Row(
          children: [
            Expanded(
              child: Text(
                'Rekomendasi AI Untukmu',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: headingColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => widget.onSwitchTab(1),
              child: Text(
                'Lihat semua',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Hero Sync Invitation Card (05B)
        RepaintBoundary(
          child: Container(
            width: double.infinity,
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
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.royalBlue.withValues(
                  alpha: isDark ? 0.28 : 0.24,
                ),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                right: -36,
                top: -36,
                child: IgnorePointer(
                  child: Container(
                    width: 155,
                    height: 155,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF60A5FA).withValues(alpha: 0.22),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color:
                              const Color(0xFFFBBF24).withValues(alpha: 0.60),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.sparkles,
                            size: 12,
                            color: Color(0xFFFCD34D),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Aktifkan AI Matching',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Hubungkan GitHub untuk Rekomendasi Proyek Akurat',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.35,
                        height: 1.28,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sinkronkan repositori publik Anda agar AI dapat menghitung skor kecocokan proyek secara otomatis.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        height: 1.45,
                        color: const Color(0xFFDBEAFE),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => widget.onSwitchTab(3),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.royalBlue,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Hubungkan GitHub',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.royalBlue,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            LucideIcons.arrowRight,
                            size: 15,
                            color: AppColors.royalBlue,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),

        const SizedBox(height: 14),

        // Quick Stats Row (05B): — Cocok Tinggi | 0 Proyek Aktif | Belum Sync Skor GitHub
        Row(
          children: [
            Expanded(
              child: _QuickStatCard(
                value: '—',
                label: 'Cocok Tinggi',
                valueColor: mutedColor,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickStatCard(
                value: '0',
                label: 'Proyek Aktif',
                valueColor: headingColor,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickStatCard(
                value: 'Belum Sync',
                label: 'Skor GitHub',
                valueColor: isDark
                    ? const Color(0xFFFBBF24)
                    : const Color(0xFFD97706),
                valueFontSize: 15,
                isDark: isDark,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Section 2 Header: Proyek Populer Minggu Ini | Lihat semua
        Row(
          children: [
            Expanded(
              child: Text(
                'Proyek Populer Minggu Ini',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: headingColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => widget.onSwitchTab(1),
              child: Text(
                'Lihat semua',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Popular Project Cards (05B)
        ...popularProjects.map((project) {
          final badge = project.homePopularBadge ?? project.nonGithubBadge;
          final isNewBadge = badge == 'Baru' || badge == 'Terbaru';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PopularCompactProjectCard(
              project: project,
              badgeText: badge,
              isEmeraldBadge: isNewBadge,
              isDark: isDark,
              onTap: () => _openProjectDetail(project),
            ),
          );
        }),
      ],
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;
  final double valueFontSize;
  final bool isDark;

  const _QuickStatCard({
    required this.value,
    required this.label,
    required this.valueColor,
    this.valueFontSize = 19,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.modalScrim.withValues(
              alpha: isDark ? 0.16 : 0.04,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: GoogleFonts.plusJakartaSans(
                fontSize: valueFontSize,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveMilestoneCard extends StatelessWidget {
  final MockActiveWorkspace workspace;
  final bool isDark;
  final VoidCallback onTap;

  const _ActiveMilestoneCard({
    required this.workspace,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    final isEmerald = workspace.isEmeraldAccent;
    final accentColor = isEmerald
        ? AppColors.success
        : (isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue);
    final softBg = isEmerald
        ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5))
        : (isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft);
    final pillText = isEmerald
        ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
        : (isDark ? AppColors.royalBlueLight : AppColors.royalBlue);

    return RepaintBoundary(
      child: Material(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            constraints: const BoxConstraints(minHeight: 122),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: AppColors.modalScrim.withValues(
                    alpha: isDark ? 0.16 : 0.04,
                  ),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: softBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isEmerald ? LucideIcons.hash : LucideIcons.codeXml,
                      size: 19,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workspace.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: headingColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          workspace.milestoneSummary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: mutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4.5,
                    ),
                    decoration: BoxDecoration(
                      color: softBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${workspace.dynamicProgressPercent}%',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: pillText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 6,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDarkElevated
                      : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor:
                      (workspace.dynamicProgressPercent / 100.0).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      workspace.deadlineLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: mutedColor,
                      ),
                    ),
                  ),
                  Text(
                    workspace.teamLabel,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: mutedColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

class _PopularCompactProjectCard extends StatelessWidget {
  final MockProject project;
  final String badgeText;
  final bool isEmeraldBadge;
  final bool isDark;
  final VoidCallback onTap;

  const _PopularCompactProjectCard({
    required this.project,
    required this.badgeText,
    required this.isEmeraldBadge,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: AppColors.modalScrim.withValues(
                  alpha: isDark ? 0.16 : 0.04,
                ),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: headingColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          project.shortOrganization,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: mutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 4.5,
                    ),
                    decoration: BoxDecoration(
                      color: isEmeraldBadge
                          ? (isDark
                              ? const Color(0xFF064E3B)
                              : const Color(0xFFECFDF5))
                          : (isDark
                              ? AppColors.royalBlueSoftDark
                              : AppColors.royalBlueSoft),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isEmeraldBadge
                            ? (isDark
                                ? const Color(0xFF059669)
                                : const Color(0xFFA7F3D0))
                            : (isDark
                                ? const Color(0xFF2563EB)
                                : const Color(0xFFBFDBFE)),
                      ),
                    ),
                    child: Text(
                      badgeText,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isEmeraldBadge
                            ? (isDark
                                ? const Color(0xFF6EE7B7)
                                : const Color(0xFF047857))
                            : (isDark
                                ? AppColors.royalBlueLight
                                : AppColors.royalBlue),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: project.skills.take(2).map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.royalBlueSoftDark
                          : AppColors.royalBlueSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      skill,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.royalBlueLight
                            : AppColors.royalBlue,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


