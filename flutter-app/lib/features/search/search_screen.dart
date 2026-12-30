import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/data/mock_projects_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_skeleton_wrapper.dart';
import '../../core/widgets/figcraft_search_bar.dart';
import '../projects/project_detail_screen.dart';

/// Halaman Pencarian Proyek (`13 - Fokus & Saran` dan `14 - Hasil Pencarian`).
///
/// Mendukung transisi `Hero` ringan (`250 ms`) dari Search Bar di Beranda /
/// Eksplorasi Proyek serta simulasi `Shimmer -> Fade` singkat saat query berubah.
class SearchScreen extends StatefulWidget {
  final String heroTag;
  final String initialQuery;
  final VoidCallback? onRequestConnectGithub;

  const SearchScreen({
    super.key,
    this.heroTag = kHomeSearchBarHeroTag,
    this.initialQuery = '',
    this.onRequestConnectGithub,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _queryController;
  final FocusNode _focusNode = FocusNode();

  String _activeQuery = '';
  String _selectedScope = 'Semua';
  String _sortMode = 'Kecocokan AI';
  bool _isSearchingShimmer = false;
  Timer? _debounceTimer;
  Timer? _shimmerTimer;

  static const List<String> _scopes = [
    'Semua',
    'Proyek',
    'Skill',
    'Lab/Instansi',
  ];

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.initialQuery);
    _activeQuery = widget.initialQuery.trim();
    if (!AppSessionController.instance.isGithubConnected) {
      _sortMode = 'Terbaru';
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _activeQuery.isEmpty) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _shimmerTimer?.cancel();
    _queryController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String raw) {
    final cleaned = raw.trim();
    _debounceTimer?.cancel();
    if (cleaned.isEmpty) {
      _shimmerTimer?.cancel();
      setState(() {
        _activeQuery = '';
        _isSearchingShimmer = false;
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      _runSearchWithShimmer(cleaned, recordRecent: false);
    });
  }

  void _runSearchWithShimmer(String query, {bool recordRecent = true}) {
    final cleaned = query.trim();
    if (cleaned.isEmpty) return;

    if (recordRecent) {
      MockProjectsController.instance.addRecentSearch(cleaned);
    }

    _shimmerTimer?.cancel();
    setState(() {
      _activeQuery = cleaned;
      _isSearchingShimmer = true;
    });

    _shimmerTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _isSearchingShimmer = false);
    });
  }

  void _selectSuggestionQuery(String text) {
    _queryController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _focusNode.unfocus();
    _runSearchWithShimmer(text, recordRecent: true);
  }

  void _clearQuery() {
    _debounceTimer?.cancel();
    _shimmerTimer?.cancel();
    _queryController.clear();
    setState(() {
      _activeQuery = '';
      _selectedScope = 'Semua';
      _isSearchingShimmer = false;
    });
    _focusNode.requestFocus();
  }

  void _openProjectDetail(MockProject project) {
    Navigator.of(context).push(
      cupertinoRoute<void>(
        ProjectDetailScreen(
          project: project,
          onRequestConnectGithub: widget.onRequestConnectGithub,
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

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Urutkan Hasil Pencarian',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 10),
            ...options.map((opt) {
              final selected = _sortMode == opt;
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
    final topPadding = MediaQuery.of(context).padding.top;
    final hasQuery = _activeQuery.isNotEmpty;

    return ListenableBuilder(
      listenable: Listenable.merge([
        AppSessionController.instance,
        MockProjectsController.instance,
      ]),
      builder: (context, _) {
        final isGithubConnected =
            AppSessionController.instance.isGithubConnected;
        final store = MockProjectsController.instance;
        final effectiveSort = !isGithubConnected && _sortMode == 'Kecocokan AI'
            ? 'Terbaru'
            : _sortMode;

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE CURVED SEARCH HEADER (Sesuai FigCraft 13 & 14)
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
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                const Color(0xFF60A5FA).withValues(alpha: 0.18),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, topPadding + 14, 16, 18),
                      child: Row(
                        children: [
                          // Back Glass Circle Button
                          Material(
                            color: Colors.white.withValues(alpha: 0.14),
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => Navigator.of(context).maybePop(),
                              customBorder: const CircleBorder(),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.28),
                                  ),
                                ),
                                child: const Icon(
                                  LucideIcons.chevronLeft,
                                  size: 19,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Hero Active Search Bar
                          Expanded(
                            child: Hero(
                              tag: widget.heroTag,
                              child: Material(
                                color: Colors.transparent,
                                child: Container(
                                  height: 48,
                                  padding: const EdgeInsets.only(
                                    left: 14,
                                    right: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.cardDark
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.royalBlueLight
                                              .withValues(alpha: 0.45)
                                          : const Color(0xFFBFDBFE),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF0B2569)
                                            .withValues(alpha: 0.18),
                                        blurRadius: 14,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        LucideIcons.search,
                                        size: 18,
                                        color: hasQuery
                                            ? (isDark
                                                ? AppColors.textMutedDark
                                                : const Color(0xFF475569))
                                            : (isDark
                                                ? AppColors.royalBlueLight
                                                : AppColors.royalBlue),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: TextField(
                                          controller: _queryController,
                                          focusNode: _focusNode,
                                          onChanged: _onQueryChanged,
                                          onSubmitted: (value) =>
                                              _runSearchWithShimmer(
                                            value,
                                            recordRecent: true,
                                          ),
                                          textInputAction:
                                              TextInputAction.search,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: isDark
                                                ? AppColors.textHeadingDark
                                                : AppColors.textHeadingLight,
                                          ),
                                          decoration: InputDecoration(
                                            isDense: true,
                                            filled: false,
                                            border: InputBorder.none,
                                            enabledBorder: InputBorder.none,
                                            focusedBorder: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                            hintText:
                                                'Cari proyek, skill, atau lab...',
                                            hintStyle:
                                                GoogleFonts.plusJakartaSans(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w400,
                                              color: isDark
                                                  ? AppColors.textMutedDark
                                                  : const Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (_queryController.text.isNotEmpty) ...[
                                        InkWell(
                                          onTap: _clearQuery,
                                          customBorder: const CircleBorder(),
                                          child: Container(
                                            width: 26,
                                            height: 26,
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? AppColors.surfaceDarkElevated
                                                  : const Color(0xFFE2E8F0),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              LucideIcons.x,
                                              size: 14,
                                              color: isDark
                                                  ? AppColors.textBodyDark
                                                  : const Color(0xFF475569),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      // Filter Button with active blue dot when query present
                                      InkWell(
                                        onTap: () =>
                                            _showSortSheet(isGithubConnected),
                                        customBorder: const CircleBorder(),
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Container(
                                              width: 34,
                                              height: 34,
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? AppColors
                                                        .royalBlueSoftDark
                                                    : AppColors.royalBlueSoft,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                LucideIcons.slidersHorizontal,
                                                size: 15,
                                                color: isDark
                                                    ? AppColors.royalBlueLight
                                                    : AppColors.royalBlue,
                                              ),
                                            ),
                                            if (hasQuery)
                                              Positioned(
                                                top: -1,
                                                right: -1,
                                                child: Container(
                                                  width: 9,
                                                  height: 9,
                                                  decoration: BoxDecoration(
                                                    color: AppColors.royalBlue,
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      color: isDark
                                                          ? AppColors.cardDark
                                                          : Colors.white,
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                ),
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
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // BODY: STATE 13 (FOKUS & SARAN) vs STATE 14 (HASIL PENCARIAN)
              // ===============================================================
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  child: !hasQuery
                      ? SizedBox.expand(
                          key: const ValueKey('search_state_13'),
                          child: _buildFocusAndSuggestionsBody(
                            isDark: isDark,
                            isGithubConnected: isGithubConnected,
                            store: store,
                          ),
                        )
                      : SizedBox.expand(
                          key: const ValueKey('search_state_14'),
                          child: _buildSearchResultsBody(
                            isDark: isDark,
                            isGithubConnected: isGithubConnected,
                            store: store,
                            effectiveSort: effectiveSort,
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

  /// State `13 - Pencarian (Fokus & Saran)`
  Widget _buildFocusAndSuggestionsBody({
    required bool isDark,
    required bool isGithubConnected,
    required MockProjectsController store,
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
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    final recents = store.recentSearches;
    final aiPicks = store.aiQuickSuggestions;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(20, 18, 20, bottomPadding + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. PENCARIAN TERAKHIR
          if (recents.isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pencarian Terakhir',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: headingColor,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: store.clearRecentSearches,
                  child: Text(
                    'Hapus semua',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: List.generate(recents.length, (i) {
                  final term = recents[i];
                  return Column(
                    children: [
                      InkWell(
                        onTap: () => _selectSuggestionQuery(term),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.clock3,
                                size: 16,
                                color: mutedColor,
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Text(
                                  term,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: headingColor,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () => store.removeRecentSearch(term),
                                borderRadius: BorderRadius.circular(999),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    LucideIcons.x,
                                    size: 15,
                                    color: mutedColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (i < recents.length - 1)
                        Divider(
                          height: 1,
                          indent: 14,
                          endIndent: 14,
                          color: borderColor,
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // 2. SKILL & TOPIK POPULER
          Text(
            'Skill & Topik Populer',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: headingColor,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(MockProjectsController.popularTopics.length,
                (index) {
              final topic = MockProjectsController.popularTopics[index];
              final isHighlighted = index == 0;
              return InkWell(
                onTap: () => _selectSuggestionQuery(
                  index == 0 ? 'AI Python' : topic,
                ),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8.5,
                  ),
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? (isDark
                            ? AppColors.royalBlueSoftDark
                            : AppColors.royalBlueSoft)
                        : cardBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isHighlighted
                          ? (isDark
                              ? const Color(0xFF2563EB)
                              : const Color(0xFF93C5FD))
                          : borderColor,
                    ),
                  ),
                  child: Text(
                    topic,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isHighlighted ? primaryBlue : headingColor,
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 22),

          // 3. SARAN CEPAT AI UNTUKMU
          Row(
            children: [
              Expanded(
                child: Text(
                  'Saran Cepat AI Untukmu',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: headingColor,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.royalBlueSoftDark
                      : AppColors.royalBlueSoft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF2563EB)
                        : const Color(0xFFBFDBFE),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.sparkles,
                      size: 12,
                      color: primaryBlue,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'AI Pick',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(aiPicks.length, (i) {
            final project = aiPicks[i];
            final isEmerald = i == 1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: () => _openProjectDetail(project),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: isEmerald
                                ? (isDark
                                    ? const Color(0xFF064E3B)
                                    : const Color(0xFFECFDF5))
                                : (isDark
                                    ? AppColors.royalBlueSoftDark
                                    : AppColors.royalBlueSoft),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            isEmerald ? LucideIcons.eye : LucideIcons.sparkles,
                            size: 19,
                            color: isEmerald ? AppColors.success : primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.id == 'anomali-trafik'
                                    ? 'Sistem Deteksi Anomali Trafik'
                                    : project.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: headingColor,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      '${project.shortOrganization} • ',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: mutedColor,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    isGithubConnected
                                        ? '${project.matchScore}% Cocok'
                                        : project.nonGithubBadge,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isGithubConnected
                                          ? AppColors.success
                                          : primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 17,
                          color: mutedColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 18),

          // 4. BOTTOM AI TIP CARD
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF121E36) : const Color(0xFFF1F7FF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color:
                    isDark ? const Color(0xFF1E3A8A) : const Color(0xFFBFDBFE),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.royalBlueSoftDark
                        : const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    LucideIcons.lightbulb,
                    size: 17,
                    color: primaryBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Tip: Cari berdasarkan stack seperti 'Python + FastAPI' untuk hasil lebih akurat.",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.2,
                      height: 1.4,
                      color: bodyColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// State `14 - Pencarian (Hasil Pencarian)`
  Widget _buildSearchResultsBody({
    required bool isDark,
    required bool isGithubConnected,
    required MockProjectsController store,
    required String effectiveSort,
  }) {
    final allMatches = store.searchProjects(_activeQuery, scope: 'Semua');
    final projectOnlyMatches =
        store.searchProjects(_activeQuery, scope: 'Proyek');
    var results = store.searchProjects(_activeQuery, scope: _selectedScope);

    // Terapkan pengurutan
    if (effectiveSort == 'Slot Terbanyak') {
      results = List<MockProject>.from(results)
        ..sort((a, b) => b.openSlots.compareTo(a.openSlots));
    } else if (effectiveSort == 'Terbaru') {
      results = List<MockProject>.from(results)
        ..sort((a, b) => b.deadline.compareTo(a.deadline));
    }

    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    final queryTokens = _activeQuery
        .toLowerCase()
        .split(RegExp(r'[\s+,/]+'))
        .where((t) => t.trim().isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Scope Filter Chips Row (Sesuai FigCraft 14)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Row(
            children: List.generate(_scopes.length, (index) {
              final scope = _scopes[index];
              final isSelected = _selectedScope == scope;
              String label = scope;
              if (scope == 'Semua') {
                label = 'Semua (${allMatches.length})';
              } else if (scope == 'Proyek') {
                label = 'Proyek (${projectOnlyMatches.length})';
              }

              return Padding(
                padding: EdgeInsets.only(
                  right: index < _scopes.length - 1 ? 8 : 0,
                ),
                child: InkWell(
                  onTap: () => setState(() => _selectedScope = scope),
                  borderRadius: BorderRadius.circular(999),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.royalBlue : cardBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isSelected ? AppColors.royalBlue : borderColor,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : headingColor,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        // Results Meta Row
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: mutedColor,
                    ),
                    children: [
                      TextSpan(text: 'Ditemukan ${results.length} hasil untuk '),
                      TextSpan(
                        text: "'$_activeQuery'",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: headingColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _showSortSheet(isGithubConnected),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Urut: $effectiveSort',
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
              ),
            ],
          ),
        ),

        // Results List wrapped in AppSkeletonWrapper (Shimmer -> Fade)
        Expanded(
          child: AppSkeletonWrapper(
            isLoading: _isSearchingShimmer,
            duration: const Duration(milliseconds: 220),
            child: results.isEmpty && !_isSearchingShimmer
                ? _buildEmptySearchState(isDark: isDark)
                : ListView.separated(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      20,
                      4,
                      20,
                      bottomPadding + 28,
                    ),
                    itemCount: _isSearchingShimmer
                        ? 3
                        : results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final project = _isSearchingShimmer
                          ? store.allProjects[index % store.allProjects.length]
                          : results[index];
                      return _SearchResultProjectCard(
                        project: project,
                        queryTokens: queryTokens,
                        isDark: isDark,
                        isGithubConnected: isGithubConnected,
                        isBookmarked: store.isBookmarked(project.id),
                        onToggleBookmark: () =>
                            store.toggleBookmark(project.id),
                        onTap: () => _openProjectDetail(project),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySearchState({required bool isDark}) {
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.royalBlueSoftDark
                    : AppColors.royalBlueSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.searchX,
                size: 26,
                color: isDark ? AppColors.royalBlueLight : AppColors.royalBlue,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Proyek tidak ditemukan',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Coba kata kunci lain seperti "AI Python", "Flutter", atau "FastAPI".',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: mutedColor,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _clearQuery,
              icon: const Icon(LucideIcons.rotateCcw, size: 15),
              label: const Text('Reset Pencarian'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultProjectCard extends StatelessWidget {
  final MockProject project;
  final List<String> queryTokens;
  final bool isDark;
  final bool isGithubConnected;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTap;

  const _SearchResultProjectCard({
    required this.project,
    required this.queryTokens,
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

    final isHighMatch = project.matchScore >= 88;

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
              // Top Row: Title + Match Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHighlightedTitle(
                          title: project.title,
                          headingColor: headingColor,
                          primaryBlue: primaryBlue,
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
                  _buildBadge(isHighMatch: isHighMatch),
                ],
              ),

              const SizedBox(height: 10),

              // Snippet
              Text(
                project.shortSnippet,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  height: 1.45,
                  color: bodyColor,
                ),
              ),

              const SizedBox(height: 12),

              // Skill Tags Row (highlight matched skill like FigCraft 14)
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: project.skills.take(3).map((skill) {
                  final matched = queryTokens.any(
                    (token) => skill.toLowerCase().contains(token),
                  );
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 4.5,
                    ),
                    decoration: BoxDecoration(
                      color: matched
                          ? (isDark
                              ? const Color(0xFF1E3A8A)
                              : const Color(0xFFDBEAFE))
                          : (isDark
                              ? AppColors.royalBlueSoftDark
                              : AppColors.royalBlueSoft),
                      borderRadius: BorderRadius.circular(999),
                      border: matched
                          ? Border.all(
                              color: isDark
                                  ? AppColors.royalBlueLight
                                  : const Color(0xFF93C5FD),
                            )
                          : null,
                    ),
                    child: Text(
                      skill,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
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

  Widget _buildHighlightedTitle({
    required String title,
    required Color headingColor,
    required Color primaryBlue,
  }) {
    final words = title.split(' ');
    final spans = <InlineSpan>[];

    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      final lower = word.toLowerCase();
      final isMatch = queryTokens.any(
        (token) => token.length >= 2 && lower == token,
      );

      if (isMatch) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E3A8A)
                    : const Color(0xFFDBEAFE),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                word,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: primaryBlue,
                ),
              ),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: i < words.length - 1 ? '$word ' : word,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: headingColor,
              height: 1.25,
            ),
          ),
        );
      }
    }

    return RichText(
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(children: spans),
    );
  }

  Widget _buildBadge({required bool isHighMatch}) {
    if (!isGithubConnected) {
      final isNew = project.nonGithubBadge == 'Terbaru';
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isNew
              ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5))
              : (isDark
                  ? AppColors.royalBlueSoftDark
                  : AppColors.royalBlueSoft),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isNew
                ? (isDark ? const Color(0xFF059669) : const Color(0xFFA7F3D0))
                : (isDark
                    ? const Color(0xFF2563EB)
                    : const Color(0xFFBFDBFE)),
          ),
        ),
        child: Text(
          project.nonGithubBadge,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: isNew
                ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
                : (isDark ? AppColors.royalBlueLight : AppColors.royalBlue),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isHighMatch
            ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5))
            : (isDark
                ? AppColors.royalBlueSoftDark
                : AppColors.royalBlueSoft),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isHighMatch
              ? (isDark ? const Color(0xFF059669) : const Color(0xFFA7F3D0))
              : (isDark ? const Color(0xFF2563EB) : const Color(0xFFBFDBFE)),
        ),
      ),
      child: Text(
        '${project.matchScore}% Cocok',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: isHighMatch
              ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
              : (isDark ? AppColors.royalBlueLight : AppColors.royalBlue),
        ),
      ),
    );
  }
}
