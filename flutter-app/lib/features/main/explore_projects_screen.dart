import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/data/mock_projects_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_skeleton_wrapper.dart';
import '../../core/widgets/figcraft_search_bar.dart';
import '../projects/project_detail_screen.dart';
import '../search/search_screen.dart';

/// Halaman Eksplorasi Proyek (`06 - Eksplorasi Proyek` &
/// `06B - Eksplorasi Proyek (GitHub Belum Terhubung)`).
///
/// Menjalankan simulasi `650 ms` skeleton pada muatan awal, pull-to-refresh,
/// dan klik tombol Refresh di header.
class ExploreProjectsScreen extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;

  const ExploreProjectsScreen({
    super.key,
    required this.onSwitchTab,
  });

  @override
  State<ExploreProjectsScreen> createState() => _ExploreProjectsScreenState();
}

class _ExploreProjectsScreenState extends State<ExploreProjectsScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = AppConfig.useMockMode;
  String _selectedCategory = 'Semua';
  String _sortMode = 'Kecocokan AI';
  Timer? _loadingTimer;
  late final AnimationController _refreshSpinController;

  @override
  void initState() {
    super.initState();
    _refreshSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    if (AppConfig.useMockMode) {
      _triggerMockLoad();
    }
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    _refreshSpinController.dispose();
    super.dispose();
  }

  void _triggerMockLoad() {
    _loadingTimer?.cancel();
    if (mounted) {
      setState(() => _isLoading = true);
    }
    _refreshSpinController.repeat();
    _loadingTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      _refreshSpinController.stop();
      _refreshSpinController.reset();
      setState(() => _isLoading = false);
    });
  }

  Future<void> _handleRefresh() async {
    if (!AppConfig.useMockMode) {
      if (mounted) setState(() => _isLoading = true);
      _refreshSpinController.repeat();
      await MockProjectsController.instance.loadFromBackend(refreshLive: true);
      if (!mounted) return;
      _refreshSpinController.stop();
      _refreshSpinController.reset();
      setState(() => _isLoading = false);
      return;
    }
    _loadingTimer?.cancel();
    if (mounted) {
      setState(() => _isLoading = true);
    }
    _refreshSpinController.repeat();
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    _refreshSpinController.stop();
    _refreshSpinController.reset();
    setState(() => _isLoading = false);
  }

  void _openSearch() {
    Navigator.of(context).push(
      buildSearchHeroRoute<void>(
        SearchScreen(
          heroTag: kExploreSearchBarHeroTag,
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

  void _showSortSheet(bool isGithubConnected) {
    final options = isGithubConnected
        ? ['Kecocokan AI', 'Terbaru', 'Slot Terbanyak']
        : ['Terbaru', 'Populer', 'Slot Terbanyak'];

    showAppBottomSheet<void>(
      context: context,
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        final headingColor =
            isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
        final primaryBlue =
            isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
        final activeSort = !isGithubConnected && _sortMode == 'Kecocokan AI'
            ? 'Terbaru'
            : _sortMode;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Urutkan Proyek',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 10),
            ...options.map((opt) {
              final selected = activeSort == opt;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  opt,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? primaryBlue : headingColor,
                  ),
                ),
                trailing: selected
                    ? Icon(LucideIcons.check, size: 18, color: primaryBlue)
                    : null,
                onTap: () {
                  setState(() => _sortMode = opt);
                  Navigator.of(sheetContext).pop();
                },
              );
            }),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return ListenableBuilder(
      listenable: Listenable.merge([
        AppSessionController.instance,
        MockProjectsController.instance,
      ]),
      builder: (context, _) {
        final isGithubConnected =
            AppSessionController.instance.isGithubConnected;
        final store = MockProjectsController.instance;

        final chips = isGithubConnected
            ? const [
                'Semua',
                'AI/ML',
                'Web',
                'Mobile',
                'IoT',
                'Kecocokan Tertinggi',
              ]
            : const [
                'Semua',
                'AI/ML',
                'Web',
                'Mobile',
                'IoT',
              ];

        final effectiveCategory =
            chips.contains(_selectedCategory) ? _selectedCategory : 'Semua';
        final effectiveSort = !isGithubConnected && _sortMode == 'Kecocokan AI'
            ? 'Terbaru'
            : _sortMode;

        // Filter & sort projects
        var projects = store.exploreProjects;
        if (effectiveCategory == 'Kecocokan Tertinggi') {
          projects = projects.where((p) => p.matchScore >= 88).toList();
        } else if (effectiveCategory != 'Semua') {
          projects = projects
              .where(
                (p) =>
                    p.category == effectiveCategory ||
                    (effectiveCategory == 'Mobile' &&
                        p.skills.contains('Flutter')),
              )
              .toList();
        }

        if (effectiveSort == 'Slot Terbanyak') {
          projects = List<MockProject>.from(projects)
            ..sort((a, b) => b.openSlots.compareTo(a.openSlots));
        } else if (effectiveSort == 'Populer') {
          projects = List<MockProject>.from(projects)
            ..sort((a, b) => b.quotaFilled.compareTo(a.quotaFilled));
        }

        final displayCount = effectiveCategory == 'Semua'
            ? store.exploreTotalCount
            : projects.length;

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE CURVED HERO HEADER (Sesuai FigCraft 06 & 06B)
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
                          // Top Row: Eksplorasi Proyek + Refresh Button
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Eksplorasi Proyek',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.4,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${store.exploreTotalCount} proyek mahasiswa siap kolaborasi',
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
                                message: 'Muat ulang proyek',
                                child: Material(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: _triggerMockLoad,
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
                                      child: RotationTransition(
                                        turns: _refreshSpinController,
                                        child: const Icon(
                                          LucideIcons.refreshCw,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Hero Search Bar -> SearchScreen
                          FigCraftSearchBarTrigger(
                            heroTag: kExploreSearchBarHeroTag,
                            placeholder: 'Cari judul, instansi, atau skill...',
                            onTap: _openSearch,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // BODY: CHIPS + BANNER (06B) + META + PROJECT CARDS (Shimmer -> Fade)
              // ===============================================================
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.royalBlue,
                  onRefresh: _handleRefresh,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.only(bottom: bottomPadding + 114),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category Filter Chips
                        SizedBox(
                          height: 54,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: chips.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final label = chips[index];
                              final isSelected = effectiveCategory == label;
                              final isMatchChip =
                                  label == 'Kecocokan Tertinggi';

                              return InkWell(
                                onTap: () =>
                                    setState(() => _selectedCategory = label),
                                borderRadius: BorderRadius.circular(999),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.royalBlue
                                        : (isMatchChip
                                            ? (isDark
                                                ? AppColors.royalBlueSoftDark
                                                : AppColors.royalBlueSoft)
                                            : cardBg),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.royalBlue
                                          : (isMatchChip
                                              ? (isDark
                                                  ? const Color(0xFF2563EB)
                                                  : const Color(0xFFBFDBFE))
                                              : borderColor),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    label,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : (isMatchChip
                                              ? primaryBlue
                                              : headingColor),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Skeletonized Content Region
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AppSkeletonWrapper(
                            isLoading: _isLoading,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 06B Amber Banner when GitHub is NOT connected
                                if (!isGithubConnected) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 11,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF281F0C)
                                          : const Color(0xFFFFFBEB),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: isDark
                                            ? const Color(0xFF78350F)
                                            : const Color(0xFFFDE68A),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? const Color(0xFF451A03)
                                                : const Color(0xFFFEF3C7),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            LucideIcons.gitBranch,
                                            size: 16,
                                            color: isDark
                                                ? const Color(0xFFFBBF24)
                                                : const Color(0xFFD97706),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            'Skor kecocokan AI belum aktif.\nHubungkan GitHub untuk melihat % cocok.',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                              height: 1.38,
                                              color: isDark
                                                  ? const Color(0xFFFDE68A)
                                                  : const Color(0xFF92400E),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          onPressed: () =>
                                              widget.onSwitchTab(3),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppColors.royalBlue,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 13,
                                              vertical: 8,
                                            ),
                                            minimumSize: const Size(0, 32),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            textStyle:
                                                GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          child: const Text('Hubungkan'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 12),

                                // Meta Row: Menampilkan 18 proyek | Urut: Kecocokan AI / Terbaru
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Menampilkan $displayCount proyek',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          color: mutedColor,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () =>
                                          _showSortSheet(isGithubConnected),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Urut: $effectiveSort',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 12.5,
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
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                // Project Cards List
                                ...projects.map((project) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _ExploreProjectCard(
                                      project: project,
                                      isDark: isDark,
                                      isGithubConnected: isGithubConnected,
                                      isBookmarked:
                                          store.isBookmarked(project.id),
                                      onToggleBookmark: () =>
                                          store.toggleBookmark(project.id),
                                      onTap: () => _openProjectDetail(project),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ],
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
}

class _ExploreProjectCard extends StatelessWidget {
  final MockProject project;
  final bool isDark;
  final bool isGithubConnected;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTap;

  const _ExploreProjectCard({
    required this.project,
    required this.isDark,
    required this.isGithubConnected,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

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
              // Top Row: Title + Org + Match/Status Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: headingColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          project.organization,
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
                  const SizedBox(width: 10),
                  _buildProjectBadge(),
                ],
              ),

              const SizedBox(height: 12),

              // Tech Stack Chips
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: project.skills.take(3).map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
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

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: borderColor),
              ),

              // Footer Row: Quota + Deadline + Bookmark
              Row(
                children: [
                  Icon(LucideIcons.users, size: 14, color: mutedColor),
                  const SizedBox(width: 5),
                  Text(
                    'Kuota ${project.quotaFilled}/${project.quotaTotal}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: bodyColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Icon(LucideIcons.calendar, size: 14, color: mutedColor),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'Deadline ${project.deadline}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: bodyColor,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: onToggleBookmark,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 20,
                        color: isBookmarked ? primaryBlue : mutedColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectBadge() {
    if (isGithubConnected) {
      final isEmerald = project.matchScore >= 88;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isEmerald
              ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5))
              : (isDark
                  ? AppColors.royalBlueSoftDark
                  : AppColors.royalBlueSoft),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isEmerald
                ? (isDark ? const Color(0xFF059669) : const Color(0xFFA7F3D0))
                : (isDark ? const Color(0xFF2563EB) : const Color(0xFFBFDBFE)),
          ),
        ),
        child: Text(
          '${project.matchScore}% Cocok',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: isEmerald
                ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
                : (isDark ? AppColors.royalBlueLight : AppColors.royalBlue),
          ),
        ),
      );
    }

    // State 06B: Populer (blue), Terbaru (emerald), Slot Terbuka (neutral)
    final label = project.nonGithubBadge;
    Color bg;
    Color border;
    Color text;
    if (label == 'Terbaru') {
      bg = isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5);
      border = isDark ? const Color(0xFF059669) : const Color(0xFFA7F3D0);
      text = isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857);
    } else if (label == 'Populer') {
      bg = isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft;
      border = isDark ? const Color(0xFF2563EB) : const Color(0xFFBFDBFE);
      text = isDark ? AppColors.royalBlueLight : AppColors.royalBlue;
    } else {
      bg = isDark ? AppColors.surfaceDarkElevated : const Color(0xFFF1F5F9);
      border = isDark ? AppColors.borderDark : const Color(0xFFCBD5E1);
      text = isDark ? AppColors.textBodyDark : const Color(0xFF475569);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
    );
  }
}
