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
import '../../core/widgets/liquid_glass_segmented_tabs.dart';
import '../projects/project_detail_screen.dart';
import 'find_peers_screen.dart';
import 'public_profile_screen.dart';

/// Halaman Komunitas & Kolaborasi — Tab 3 (`07`, `07D`, `07E`).
///
/// - Segmented Tab Bar Liquid Glass 3 tab (`Rekomendasi Tim`, `Undangan`, `Tersimpan`)
///   dengan animasi sliding pill (`190 ms`) + fade tipis pada daftar kartu.
/// - Tombol `Lihat Profil` membuka [PublicProfileScreen] (`07F`) via [cupertinoRoute].
/// - Ikon `Profil +` di kanan atas membuka [FindPeersScreen] (`07G`) via [cupertinoRoute].
class CommunityScreen extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;

  const CommunityScreen({
    super.key,
    required this.onSwitchTab,
  });

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _selectedSegment = 0; // 0: Rekomendasi Tim, 1: Undangan, 2: Tersimpan
  int _savedFilterIndex = 0; // 0: Semua, 1: Proyek, 2: Rekan Tim
  bool _sortSavedByMatch = false;
  bool _isLoading = AppConfig.useMockMode;
  Timer? _loadingTimer;

  @override
  void initState() {
    super.initState();
    if (AppConfig.useMockMode) {
      _loadingTimer = Timer(const Duration(milliseconds: 580), () {
        if (mounted) setState(() => _isLoading = false);
      });
    }
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (!AppConfig.useMockMode) return;
    _loadingTimer?.cancel();
    if (mounted) setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 580));
    if (mounted) setState(() => _isLoading = false);
  }

  void _openPublicProfile(MockPeer peer) {
    Navigator.of(context).push(
      cupertinoRoute<void>(PublicProfileScreen(peer: peer)),
    );
  }

  void _openFindPeers() {
    Navigator.of(context).push(
      cupertinoRoute<void>(const FindPeersScreen()),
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return ListenableBuilder(
      listenable: Listenable.merge([
        MockStage4Controller.instance,
        MockProjectsController.instance,
        AppSessionController.instance,
      ]),
      builder: (context, _) {
        final store = MockStage4Controller.instance;
        final projectsStore = MockProjectsController.instance;
        final isGithubConnected =
            AppSessionController.instance.isGithubConnected;
        final pendingCount = store.pendingInvitationsCount;

        final tabLabels = [
          'Rekomendasi Tim',
          pendingCount > 0 ? 'Undangan ($pendingCount)' : 'Undangan',
          'Tersimpan',
        ];

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE CURVED HEADER + LIQUID GLASS SEGMENTED TAB BAR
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
                      right: -46,
                      top: -54,
                      child: IgnorePointer(
                        child: Container(
                          width: 200,
                          height: 200,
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
                      bottom: -62,
                      child: IgnorePointer(
                        child: Container(
                          width: 165,
                          height: 165,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Komunitas & Kolaborasi',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.4,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Temukan rekan tim AI & pantau undangan',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        color: const Color(0xFFDBEAFE),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Tooltip(
                                message: 'Cari & Tambah Rekan',
                                child: Material(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: _openFindPeers,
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
                                        LucideIcons.userPlus,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Segmented Tab Bar Liquid Glass (190 ms sliding pill)
                          LiquidGlassSegmentedTabs(
                            labels: tabLabels,
                            selectedIndex: _selectedSegment,
                            onChanged: (idx) {
                              if (idx == _selectedSegment) return;
                              setState(() => _selectedSegment = idx);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // BODY WITH SKELETON + SUBTLE FADE ON TAB SWITCH
              // ===============================================================
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.royalBlue,
                  onRefresh: _handleRefresh,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      bottomPadding + 114,
                    ),
                    child: AppSkeletonWrapper(
                      isLoading: _isLoading,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        reverseDuration: const Duration(milliseconds: 220),
                        switchInCurve: const Interval(
                          0.35,
                          1.0,
                          curve: Curves.easeOutCubic,
                        ),
                        switchOutCurve: const Interval(
                          0.0,
                          0.35,
                          curve: Curves.easeInCubic,
                        ),
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              ...previousChildren,
                              if (currentChild != null) currentChild,
                            ],
                          );
                        },
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: child,
                        ),
                        child: switch (_selectedSegment) {
                          0 => _buildRecommendationsTab(
                              key: const ValueKey('comm_tab_0'),
                              isDark: isDark,
                              store: store,
                              isGithubConnected: isGithubConnected,
                            ),
                          1 => _buildInvitationsTab(
                              key: const ValueKey('comm_tab_1'),
                              isDark: isDark,
                              store: store,
                              isGithubConnected: isGithubConnected,
                            ),
                          _ => _buildSavedTab(
                              key: const ValueKey('comm_tab_2'),
                              isDark: isDark,
                              store: store,
                              projectsStore: projectsStore,
                              isGithubConnected: isGithubConnected,
                            ),
                        },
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

  // ===========================================================================
  // TAB 0: 07 - Rekomendasi Tim
  // ===========================================================================
  Widget _buildRecommendationsTab({
    required Key key,
    required bool isDark,
    required MockStage4Controller store,
    required bool isGithubConnected,
  }) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    final statuses = store.applicationStatuses.take(2).toList();
    final peers = store.recommendedPeers;

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status Undangan & Lamaran Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.royalBlueSoftDark.withValues(alpha: 0.45)
                : const Color(0xFFF6F9FF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: primaryBlue.withValues(alpha: isDark ? 0.35 : 0.24),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Status Undangan & Lamaran',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.royalBlueLight
                            : AppColors.royalBlueDeep,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: primaryBlue,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${store.applicationStatuses.length} aktif',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...List.generate(statuses.length, (i) {
                final item = statuses[i];
                final isAccepted = item.status == InvitationStatus.accepted;
                return Column(
                  children: [
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Divider(
                          height: 1,
                          color: primaryBlue.withValues(alpha: 0.14),
                        ),
                      ),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isAccepted
                                ? AppColors.success
                                : AppColors.warning,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: headingColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusPill(
                          label: isAccepted ? 'Diterima' : 'Menunggu',
                          isSuccess: isAccepted,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Section Header: Rekomendasi Rekan Tim | Kecocokan AI
        Row(
          children: [
            Expanded(
              child: Text(
                'Rekomendasi Rekan Tim',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: headingColor,
                ),
              ),
            ),
            Text(
              isGithubConnected ? 'Kecocokan AI' : 'Aktif Kampus',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Recommended Peer Cards
        ...peers.map((peer) {
          final isInvited = store.isPeerInvited(peer.id);
          final isHighMatch = peer.matchScore >= 90;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.modalScrim.withValues(
                      alpha: isDark ? 0.16 : 0.04,
                    ),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 23,
                        backgroundColor: peer.avatarColor,
                        child: Text(
                          peer.initials,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              peer.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: headingColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              peer.shortMeta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _MatchPill(
                        score: peer.matchScore,
                        isGithubConnected: isGithubConnected,
                        isHighMatch: isHighMatch,
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: peer.skills.map((skill) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4.5,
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
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: primaryBlue,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: ElevatedButton(
                            onPressed: isInvited
                                ? null
                                : () {
                                    store.sendCollabInviteToPeer(peer);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Ajakan kolaborasi dikirim ke ${peer.name}.',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                        margin: const EdgeInsets.only(
                                          bottom: 96,
                                          left: 16,
                                          right: 16,
                                        ),
                                      ),
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBlue,
                              disabledBackgroundColor: isDark
                                  ? const Color(0xFF064E3B)
                                  : const Color(0xFFECFDF5),
                              disabledForegroundColor: AppColors.success,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              isInvited ? 'Terkirim ✓' : 'Ajak Kolaborasi',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: OutlinedButton(
                            onPressed: () => _openPublicProfile(peer),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: headingColor,
                              side: BorderSide(color: borderColor),
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Lihat Profil',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ===========================================================================
  // TAB 1: 07D - Undangan
  // ===========================================================================
  Widget _buildInvitationsTab({
    required Key key,
    required bool isDark,
    required MockStage4Controller store,
    required bool isGithubConnected,
  }) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    final pending = store.pendingInvitations;
    final sent = store.applicationStatuses;

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Undangan Masuk',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: headingColor,
                ),
              ),
            ),
            if (pending.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: primaryBlue,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${pending.length} baru',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        if (pending.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                const Icon(LucideIcons.mailCheck, size: 28, color: AppColors.success),
                const SizedBox(height: 8),
                Text(
                  'Semua undangan telah ditanggapi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Undangan kolaborasi baru dari rekan mahasiswa akan tampil di sini.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: mutedColor,
                  ),
                ),
              ],
            ),
          )
        else
          ...List.generate(pending.length, (idx) {
            final inv = pending[idx];
            final isHighlighted = idx == 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isHighlighted
                        ? primaryBlue.withValues(alpha: isDark ? 0.55 : 0.38)
                        : borderColor,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 21,
                          backgroundColor: inv.avatarColor,
                          child: Text(
                            inv.senderInitials,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${inv.senderName} mengundangmu',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: headingColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${inv.projectTitle} • Role: ${inv.roleLabel}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: mutedColor,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        _MatchPill(
                          score: inv.matchScore,
                          isGithubConnected: isGithubConnected,
                          isHighMatch: true,
                          isDark: isDark,
                        ),
                      ],
                    ),
                    if (inv.message != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceDarkElevated
                              : const Color(0xFFF3F6FC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: Text(
                          inv.message!,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontStyle: FontStyle.italic,
                            color: bodyColor,
                          ),
                        ),
                      ),
                    ],
                    if (inv.timeAgo != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            inv.timeAgo!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 38,
                            child: ElevatedButton(
                              onPressed: () {
                                store.respondToInvitation(inv.id, accept: true);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Undangan dari ${inv.senderName} diterima!',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    margin: const EdgeInsets.only(
                                      bottom: 96,
                                      left: 16,
                                      right: 16,
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Terima',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: 38,
                            child: OutlinedButton(
                              onPressed: () {
                                store.respondToInvitation(
                                  inv.id,
                                  accept: false,
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Undangan dari ${inv.senderName} ditolak.',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    margin: const EdgeInsets.only(
                                      bottom: 96,
                                      left: 16,
                                      right: 16,
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: isHighlighted
                                    ? (isDark
                                        ? const Color(0xFF450A0A)
                                            .withValues(alpha: 0.45)
                                        : const Color(0xFFFEF2F2))
                                    : Colors.transparent,
                                foregroundColor: isHighlighted
                                    ? AppColors.error
                                    : headingColor,
                                side: BorderSide(
                                  color: isHighlighted
                                      ? AppColors.error.withValues(alpha: 0.35)
                                      : borderColor,
                                ),
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Tolak',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

        const SizedBox(height: 10),

        Text(
          'Lamaran & Ajakan Terkirim',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: headingColor,
          ),
        ),
        const SizedBox(height: 10),

        ...sent.map((item) {
          final isAccepted = item.status == InvitationStatus.accepted;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: headingColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: mutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _StatusPill(
                    label: isAccepted ? 'Diterima' : 'Menunggu',
                    isSuccess: isAccepted,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ===========================================================================
  // TAB 2: 07E - Tersimpan
  // ===========================================================================
  Widget _buildSavedTab({
    required Key key,
    required bool isDark,
    required MockStage4Controller store,
    required MockProjectsController projectsStore,
    required bool isGithubConnected,
  }) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    final savedProjects = List<MockProject>.from(
      projectsStore.bookmarkedProjects,
    );
    final savedPeers = List<MockPeer>.from(store.savedPeers);

    if (_sortSavedByMatch) {
      savedProjects.sort((a, b) => b.matchScore.compareTo(a.matchScore));
      savedPeers.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    }

    final totalSaved = savedProjects.length + savedPeers.length;
    final showProjects = _savedFilterIndex == 0 || _savedFilterIndex == 1;
    final showPeers = _savedFilterIndex == 0 || _savedFilterIndex == 2;
    final visibleCount = (showProjects ? savedProjects.length : 0) +
        (showPeers ? savedPeers.length : 0);

    final filterLabels = [
      'Semua ($totalSaved)',
      'Proyek (${savedProjects.length})',
      'Rekan Tim (${savedPeers.length})',
    ];

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filter Chips Row: Semua | Proyek | Rekan Tim
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(filterLabels.length, (idx) {
              final active = idx == _savedFilterIndex;
              return Padding(
                padding: EdgeInsets.only(right: idx < 2 ? 8 : 0),
                child: GestureDetector(
                  onTap: () => setState(() => _savedFilterIndex = idx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7.5,
                    ),
                    decoration: BoxDecoration(
                      color: active ? primaryBlue : cardBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: active ? primaryBlue : borderColor,
                      ),
                    ),
                    child: Text(
                      filterLabels[idx],
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : headingColor,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        const SizedBox(height: 12),

        // Count & Sort Row
        Row(
          children: [
            Expanded(
              child: Text(
                '$visibleCount item tersimpan',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: mutedColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: () =>
                  setState(() => _sortSavedByMatch = !_sortSavedByMatch),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _sortSavedByMatch
                        ? 'Urut: Kecocokan AI'
                        : 'Urut: Terbaru',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 14,
                    color: primaryBlue,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (visibleCount == 0)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                Icon(LucideIcons.bookmark, size: 32, color: mutedColor),
                const SizedBox(height: 10),
                Text(
                  'Belum ada item tersimpan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Simpan proyek dari Eksplorasi atau profil rekan tim agar mudah diakses kembali.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: mutedColor,
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => widget.onSwitchTab(1),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: const Text('Jelajahi Proyek'),
                ),
              ],
            ),
          )
        else ...[
          // Saved Projects
          if (showProjects)
            ...List.generate(savedProjects.length, (i) {
              final project = savedProjects[i];
              final isFirst = i == 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: () => _openProjectDetail(project),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.royalBlueSoftDark
                                      : AppColors.royalBlueSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'PROYEK',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                    color: primaryBlue,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              InkWell(
                                onTap: () =>
                                    projectsStore.toggleBookmark(project.id),
                                borderRadius: BorderRadius.circular(999),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.bookmark_rounded,
                                    size: 19,
                                    color: primaryBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      project.title,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: headingColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      project.organization,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        color: mutedColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              _MatchPill(
                                score: project.matchScore,
                                isGithubConnected: isGithubConnected,
                                isHighMatch: project.matchScore >= 89,
                                isDark: isDark,
                                fallbackLabel: project.nonGithubBadge,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: project.skills.take(3).map((skill) {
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
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: primaryBlue,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Kuota ${project.quotaFilled}/${project.quotaTotal} • Deadline ${project.deadline}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: mutedColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (isFirst)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primaryBlue,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Buka Proyek',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              else
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Detail',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: primaryBlue,
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    Icon(
                                      LucideIcons.arrowRight,
                                      size: 13,
                                      color: primaryBlue,
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

          // Saved Peers
          if (showPeers)
            ...savedPeers.map((peer) {
              final isInvited = store.isPeerInvited(peer.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: () => _openPublicProfile(peer),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF064E3B)
                                      : const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'REKAN TIM',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                    color: isDark
                                        ? const Color(0xFF6EE7B7)
                                        : const Color(0xFF047857),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              InkWell(
                                onTap: () => store.toggleSavePeer(peer.id),
                                borderRadius: BorderRadius.circular(999),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.bookmark_rounded,
                                    size: 19,
                                    color: primaryBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 21,
                                backgroundColor: peer.avatarColor,
                                child: Text(
                                  peer.initials,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      peer.name,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: headingColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      peer.roleHeadline,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        color: mutedColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _MatchPill(
                                score: peer.matchScore,
                                isGithubConnected: isGithubConnected,
                                isHighMatch: peer.matchScore >= 90,
                                isDark: isDark,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 38,
                            child: ElevatedButton(
                              onPressed: isInvited
                                  ? null
                                  : () {
                                      store.sendCollabInviteToPeer(peer);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Ajakan kolaborasi dikirim ke ${peer.name}.',
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                          margin: const EdgeInsets.only(
                                            bottom: 96,
                                            left: 16,
                                            right: 16,
                                          ),
                                        ),
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                disabledBackgroundColor: isDark
                                    ? const Color(0xFF064E3B)
                                    : const Color(0xFFECFDF5),
                                disabledForegroundColor: AppColors.success,
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                isInvited
                                    ? 'Ajakan Terkirim ✓'
                                    : 'Ajak Kolaborasi',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final bool isSuccess;
  final bool isDark;

  const _StatusPill({
    required this.label,
    required this.isSuccess,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isSuccess
        ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5))
        : (isDark ? const Color(0xFF451A03) : const Color(0xFFFFFBEB));
    final fg = isSuccess
        ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
        : (isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309));
    final border = isSuccess
        ? AppColors.success.withValues(alpha: 0.40)
        : AppColors.warning.withValues(alpha: 0.45);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _MatchPill extends StatelessWidget {
  final int score;
  final bool isGithubConnected;
  final bool isHighMatch;
  final bool isDark;
  final String fallbackLabel;

  const _MatchPill({
    required this.score,
    required this.isGithubConnected,
    required this.isHighMatch,
    required this.isDark,
    this.fallbackLabel = 'Aktif',
  });

  @override
  Widget build(BuildContext context) {
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    if (!isGithubConnected) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: primaryBlue.withValues(alpha: 0.28)),
        ),
        child: Text(
          fallbackLabel,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: primaryBlue,
          ),
        ),
      );
    }

    final bg = isHighMatch
        ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5))
        : (isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft);
    final fg = isHighMatch
        ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
        : primaryBlue;
    final border = isHighMatch
        ? AppColors.success.withValues(alpha: 0.35)
        : primaryBlue.withValues(alpha: 0.30);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        '$score% Cocok',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
