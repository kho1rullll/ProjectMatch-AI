import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/data/mock_stage4_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_skeleton_wrapper.dart';
import '../../core/widgets/liquid_glass_segmented_tabs.dart';
import '../projects/workspace_screen.dart';

/// Halaman Riwayat Proyek (`12C`, `12D`, `12E`).
///
/// Memiliki Segmented Tab Bar Liquid Glass:
/// - `Semua (7)` (`12C`)
/// - `Berjalan (2)` (`12D`)
/// - `Selesai (5)` (`12E`)
class ProjectHistoryScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const ProjectHistoryScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<ProjectHistoryScreen> createState() => _ProjectHistoryScreenState();
}

class _ProjectHistoryScreenState extends State<ProjectHistoryScreen> {
  int _selectedTab = 0; // 0: Semua (7), 1: Berjalan (2), 2: Selesai (5)
  bool _sortNewestFirst = true;
  bool _isLoading = AppConfig.useMockMode;
  Timer? _loadingTimer;

  @override
  void initState() {
    super.initState();
    if (AppConfig.useMockMode) {
      _loadingTimer = Timer(const Duration(milliseconds: 420), () {
        if (mounted) setState(() => _isLoading = false);
      });
    }
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    super.dispose();
  }

  void _openWorkspace(String workspaceId) {
    Navigator.of(context).push(
      cupertinoRoute<void>(
        WorkspaceScreen(workspaceId: workspaceId),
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

    final store = MockStage4Controller.instance;
    final allProjects = store.allHistoryProjects;
    final ongoingProjects = store.ongoingHistoryProjects;
    final completedProjects = List<MockHistoryProject>.from(
      store.completedHistoryProjects,
    );
    if (!_sortNewestFirst) {
      completedProjects.sort((a, b) => a.yearOrder.compareTo(b.yearOrder));
    } else {
      completedProjects.sort((a, b) => b.yearOrder.compareTo(a.yearOrder));
    }

    final tabLabels = [
      'Semua (${allProjects.length})',
      'Berjalan (${ongoingProjects.length})',
      'Selesai (${completedProjects.length})',
    ];

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Column(
        children: [
          // ===================================================================
          // BLUE CURVED HEADER + LIQUID GLASS SEGMENTED TABS
          // ===================================================================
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
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF60A5FA).withValues(alpha: 0.18),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 18),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 40,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Material(
                                color: Colors.white.withValues(alpha: 0.14),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: () => Navigator.of(context).maybePop(),
                                  customBorder: const CircleBorder(),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.28),
                                      ),
                                    ),
                                    child: const Icon(
                                      LucideIcons.chevronLeft,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              'Riwayat Proyek',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                '${allProjects.length} Total',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.90),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      LiquidGlassSegmentedTabs(
                        labels: tabLabels,
                        selectedIndex: _selectedTab,
                        onChanged: (idx) => setState(() => _selectedTab = idx),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ===================================================================
          // SCROLLABLE BODY (12C / 12D / 12E)
          // ===================================================================
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                bottomPadding + 28,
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
                  transitionBuilder: (child, anim) =>
                      FadeTransition(opacity: anim, child: child),
                  child: switch (_selectedTab) {
                    0 => _buildAllTab(
                        key: const ValueKey('hist_tab_all'),
                        isDark: isDark,
                        ongoing: ongoingProjects,
                        completed: completedProjects,
                      ),
                    1 => _buildOngoingTab(
                        key: const ValueKey('hist_tab_ongoing'),
                        isDark: isDark,
                        ongoing: ongoingProjects,
                      ),
                    _ => _buildCompletedTab(
                        key: ValueKey('hist_tab_done_$_sortNewestFirst'),
                        isDark: isDark,
                        completed: completedProjects,
                      ),
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 12C: SEMUA (7)
  // ===========================================================================
  Widget _buildAllTab({
    required Key key,
    required bool isDark,
    required List<MockHistoryProject> ongoing,
    required List<MockHistoryProject> completed,
  }) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    return Column(
      key: key,
      children: [
        // 2 Summary Stat Cards
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    Text(
                      '${ongoing.length}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Sedang Berjalan',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    Text(
                      '${completed.length}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Proyek Selesai',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Ongoing Compact Cards
        ...List.generate(ongoing.length, (idx) {
          final proj = ongoing[idx];
          final barColor = proj.isEmeraldBar ? AppColors.success : primaryBlue;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                onTap: proj.workspaceId != null
                    ? () => _openWorkspace(proj.workspaceId!)
                    : null,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderColor),
                  ),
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
                                  proj.title,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: headingColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  proj.organizationMeta,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: mutedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _OngoingPill(
                            percent: proj.progressPercent,
                            isDark: isDark,
                          ),
                        ],
                      ),
                      const SizedBox(height: 11),
                      _ProgressBar(
                        percent: proj.progressPercent,
                        color: barColor,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Role: ${proj.roleLabel}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                color: mutedColor,
                              ),
                            ),
                          ),
                          if (idx == 0)
                            Text(
                              'Buka Workspace →',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: primaryBlue,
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
        }),

        // Completed Cards
        ...completed.map(
          (proj) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CompletedHistoryCard(project: proj, isDark: isDark),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 12D: BERJALAN (2)
  // ===========================================================================
  Widget _buildOngoingTab({
    required Key key,
    required bool isDark,
    required List<MockHistoryProject> ongoing,
  }) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${ongoing.length} proyek sedang aktif',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: headingColor,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.royalBlueSoftDark
                    : AppColors.royalBlueSoft,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: primaryBlue.withValues(alpha: 0.28),
                ),
              ),
              child: Text(
                'Terurut: Deadline terdekat',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        ...List.generate(ongoing.length, (idx) {
          final proj = ongoing[idx];
          final barColor = proj.isEmeraldBar ? AppColors.success : primaryBlue;
          final isPrimaryCta = idx == 0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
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
                              proj.title,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: headingColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              proj.organizationMeta,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _OngoingPill(
                        percent: proj.progressPercent,
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ProgressBar(
                    percent: proj.progressPercent,
                    color: barColor,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 10),
                  if (proj.milestoneSummary != null)
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: barColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            proj.milestoneSummary!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: headingColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 4),
                  Text(
                    'Role: ${proj.roleLabel}  •  ${proj.deadlineLabel ?? ''}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: mutedColor,
                    ),
                  ),
                  const SizedBox(height: 13),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: isPrimaryCta
                        ? ElevatedButton(
                            onPressed: proj.workspaceId != null
                                ? () => _openWorkspace(proj.workspaceId!)
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                            child: Text(
                              'Buka Workspace →',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : OutlinedButton(
                            onPressed: proj.workspaceId != null
                                ? () => _openWorkspace(proj.workspaceId!)
                                : null,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: isDark
                                  ? AppColors.royalBlueSoftDark
                                      .withValues(alpha: 0.45)
                                  : AppColors.royalBlueSoft,
                              foregroundColor: primaryBlue,
                              side: BorderSide(
                                color: primaryBlue.withValues(alpha: 0.30),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                            child: Text(
                              'Buka Workspace →',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: primaryBlue,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        }),

        // Explore More Promo Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.royalBlueSoftDark.withValues(alpha: 0.55)
                : const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: primaryBlue.withValues(alpha: isDark ? 0.35 : 0.25),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.royalBlueSoftDark
                      : const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  LucideIcons.sparkles,
                  size: 17,
                  color: primaryBlue,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  'Masih ada waktu luang? Cari proyek baru sesuai skill AI-mu',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.royalBlueLight
                        : AppColors.royalBlueDeep,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 34,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onSwitchTab?.call(1);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(
                    'Eksplorasi →',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 12E: SELESAI (5)
  // ===========================================================================
  Widget _buildCompletedTab({
    required Key key,
    required bool isDark,
    required List<MockHistoryProject> completed,
  }) {
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${completed.length} proyek selesai • Portofolio terverifikasi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: headingColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _sortNewestFirst = !_sortNewestFirst),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _sortNewestFirst ? 'Terbaru' : 'Terlama',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(LucideIcons.chevronDown, size: 14, color: primaryBlue),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        ...completed.map(
          (proj) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CompletedHistoryCard(project: proj, isDark: isDark),
          ),
        ),
      ],
    );
  }
}

class _OngoingPill extends StatelessWidget {
  final int percent;
  final bool isDark;

  const _OngoingPill({required this.percent, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: primaryBlue.withValues(alpha: 0.30)),
      ),
      child: Text(
        'Berjalan • $percent%',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: primaryBlue,
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int percent;
  final Color color;
  final bool isDark;

  const _ProgressBar({
    required this.percent,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 6.5,
        width: double.infinity,
        color: isDark ? AppColors.surfaceDarkElevated : const Color(0xFFE5EAF3),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: (percent / 100).clamp(0.05, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompletedHistoryCard extends StatelessWidget {
  final MockHistoryProject project;
  final bool isDark;

  const _CompletedHistoryCard({
    required this.project,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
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
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: headingColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      project.organizationMeta,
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF064E3B)
                      : const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.38),
                  ),
                ),
                child: Text(
                  'Selesai',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFF047857),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Role: ${project.roleLabel}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: mutedColor,
            ),
          ),
          if (project.tags.isNotEmpty) ...[
            const SizedBox(height: 9),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: project.tags.map((tag) {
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
                    tag,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: primaryBlue,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (project.shownOnPublicProfile) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: borderColor),
            const SizedBox(height: 9),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Ditampilkan di Profil Publik',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFF047857),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
