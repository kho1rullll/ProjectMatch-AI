import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/data/mock_stage4_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_skeleton_wrapper.dart';
import 'public_profile_screen.dart';

/// Halaman Cari & Tambah Rekan Mahasiswa (`07G - Cari & Tambah Rekan Mahasiswa`).
///
/// Dibuka dari ikon `Profil +` di kanan atas [CommunityScreen] lewat [cupertinoRoute].
class FindPeersScreen extends StatefulWidget {
  const FindPeersScreen({super.key});

  @override
  State<FindPeersScreen> createState() => _FindPeersScreenState();
}

class _FindPeersScreenState extends State<FindPeersScreen> {
  static const List<String> _filters = [
    'Semua',
    'Satu Kampus',
    'AI/ML',
    'Mobile',
    'UI/UX',
    'Backend',
  ];

  final _searchController = TextEditingController();
  String _selectedFilter = 'Semua';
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
    _searchController.dispose();
    super.dispose();
  }

  List<MockPeer> _filteredPeers(MockStage4Controller store) {
    final query = _searchController.text.trim().toLowerCase();
    // Saat kosong & filter Semua, tampilkan roster utama 07G (Fajar, Sinta, Reza)
    // plus rekan lainnya agar daftar lengkap dan konsisten dengan desain 07G.
    final baseList = query.isEmpty && _selectedFilter == 'Semua'
        ? [...store.findPeersList, ...store.recommendedPeers]
        : store.allPeers;

    return baseList.where((peer) {
      if (_selectedFilter == 'Satu Kampus' && !peer.isSameCampus) return false;
      if (_selectedFilter != 'Semua' &&
          _selectedFilter != 'Satu Kampus' &&
          peer.category.toLowerCase() != _selectedFilter.toLowerCase()) {
        return false;
      }
      if (query.isEmpty) return true;
      return peer.name.toLowerCase().contains(query) ||
          peer.shortMeta.toLowerCase().contains(query) ||
          peer.githubUsername.toLowerCase().contains(query) ||
          peer.skills.any((s) => s.toLowerCase().contains(query));
    }).toList();
  }

  void _showInviteLinkSheet() {
    final gh = AppSessionController.instance.githubUsername.isNotEmpty
        ? AppSessionController.instance.githubUsername
        : AppSessionController.defaultGithubUsername;
    final link = 'projectmatch.ai/invite/$gh';

    showAppBottomSheet<void>(
      context: context,
      contentPadding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
      builder: (sheetCtx) {
        final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
        final headingColor =
            isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
        final bodyColor =
            isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
        final primaryBlue =
            isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
        final borderColor =
            isDark ? AppColors.borderDark : AppColors.borderLightSubtle;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Undang Teman Lewat Tautan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: headingColor,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                  icon: Icon(LucideIcons.x, size: 18, color: bodyColor),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.royalBlueSoftDark
                    : AppColors.royalBlueSoft,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: primaryBlue.withValues(alpha: 0.25),
                ),
              ),
              child: Icon(
                LucideIcons.qrCode,
                size: 64,
                color: primaryBlue,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Bagikan tautan atau kode QR ini ke rekan satu kelas untuk langsung berkolaborasi di ProjectMatch AI.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: bodyColor,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceDarkElevated
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.link2, size: 15, color: primaryBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      link,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: headingColor,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: 'https://$link'));
                      Navigator.of(sheetCtx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tautan undangan disalin ke clipboard.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: const Text('Salin'),
                  ),
                ],
              ),
            ),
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
        MockStage4Controller.instance,
        AppSessionController.instance,
      ]),
      builder: (context, _) {
        final store = MockStage4Controller.instance;
        final isGithubConnected = AppSessionController.instance.isGithubConnected;
        final peers = _filteredPeers(store);

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE CURVED HEADER + SEARCH INPUT (07G)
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
                          width: 190,
                          height: 190,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                const Color(0xFF60A5FA).withValues(alpha: 0.18),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 20),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Material(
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
                              Expanded(
                                child: Text(
                                  'Cari Rekan Tim',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Material(
                                color: Colors.white.withValues(alpha: 0.14),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: _showInviteLinkSheet,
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
                                      LucideIcons.qrCode,
                                      size: 17,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // White Search Pill
                          Container(
                            height: 46,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.cardDark : Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              textAlignVertical: TextAlignVertical.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: headingColor,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Cari nama, prodi, atau @github...',
                                hintStyle: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: mutedColor,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                  horizontal: 4,
                                ),
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.only(
                                    left: 14,
                                    right: 10,
                                  ),
                                  child: Icon(
                                    LucideIcons.search,
                                    size: 18,
                                    color: primaryBlue,
                                  ),
                                ),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 42,
                                  minHeight: 46,
                                ),
                                suffixIcon: Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: _searchController.text.isNotEmpty
                                      ? GestureDetector(
                                          onTap: () {
                                            _searchController.clear();
                                            setState(() {});
                                          },
                                          child: SizedBox(
                                            width: 30,
                                            height: 30,
                                            child: Icon(
                                              LucideIcons.x,
                                              size: 16,
                                              color: mutedColor,
                                            ),
                                          ),
                                        )
                                      : Container(
                                          width: 30,
                                          height: 30,
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? AppColors.royalBlueSoftDark
                                                : AppColors.royalBlueSoft,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            LucideIcons.slidersHorizontal,
                                            size: 14,
                                            color: primaryBlue,
                                          ),
                                        ),
                                ),
                                suffixIconConstraints: const BoxConstraints(
                                  minWidth: 38,
                                  minHeight: 30,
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
              // BODY
              // ===============================================================
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    20,
                    14,
                    20,
                    bottomPadding + 28,
                  ),
                  child: AppSkeletonWrapper(
                    isLoading: _isLoading,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Filter Pills
                        SizedBox(
                          height: 34,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _filters.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final label = _filters[index];
                              final active = label == _selectedFilter;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedFilter = label),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active ? primaryBlue : cardBg,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color:
                                          active ? primaryBlue : borderColor,
                                    ),
                                  ),
                                  child: Text(
                                    label,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: active
                                          ? Colors.white
                                          : headingColor,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Invite Friends via Link Banner
                        Material(
                          color: isDark
                              ? AppColors.royalBlueSoftDark.withValues(alpha: 0.6)
                              : const Color(0xFFF0F6FF),
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            onTap: _showInviteLinkSheet,
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: primaryBlue.withValues(
                                    alpha: isDark ? 0.35 : 0.22,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.royalBlueSoftDark
                                          : const Color(0xFFDBEAFE),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      LucideIcons.qrCode,
                                      size: 19,
                                      color: primaryBlue,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Undang Teman Lewat Tautan',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: headingColor,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Bagikan profil atau kode QR ke rekan satu kelas',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            color: mutedColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    LucideIcons.chevronRight,
                                    size: 18,
                                    color: primaryBlue,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Section Header
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Rekomendasi Mahasiswa Aktif',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: headingColor,
                                ),
                              ),
                            ),
                            Text(
                              _searchController.text.isEmpty &&
                                      _selectedFilter == 'Semua'
                                  ? '142 mahasiswa'
                                  : '${peers.length} ditemukan',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: primaryBlue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        if (peers.isEmpty)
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
                                Icon(
                                  LucideIcons.userSearch,
                                  size: 32,
                                  color: mutedColor,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Rekan tidak ditemukan',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: headingColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Coba kata kunci nama, prodi, atau filter skill lain.',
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
                          ...peers.map((peer) {
                            final isInvited = store.isPeerInvited(peer.id);
                            final isHighMatch = peer.matchScore >= 90;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Container(
                                padding: const EdgeInsets.all(15),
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
                                        CircleAvatar(
                                          radius: 22,
                                          backgroundColor: peer.avatarColor,
                                          child: Text(
                                            peer.initials,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                peer.name,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: headingColor,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                peer.shortMeta,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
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
                                            color: !isGithubConnected
                                                ? (isDark
                                                    ? AppColors
                                                        .surfaceDarkElevated
                                                    : const Color(0xFFF1F5F9))
                                                : isHighMatch
                                                    ? (isDark
                                                        ? const Color(
                                                            0xFF064E3B)
                                                        : const Color(
                                                            0xFFECFDF5))
                                                    : (isDark
                                                        ? AppColors
                                                            .royalBlueSoftDark
                                                        : AppColors
                                                            .royalBlueSoft),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: !isGithubConnected
                                                  ? borderColor
                                                  : isHighMatch
                                                      ? AppColors.success
                                                          .withValues(
                                                              alpha: 0.35)
                                                      : primaryBlue.withValues(
                                                          alpha: 0.30),
                                            ),
                                          ),
                                          child: Text(
                                            isGithubConnected
                                                ? '${peer.matchScore}% Cocok'
                                                : 'Aktif',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: !isGithubConnected
                                                  ? mutedColor
                                                  : isHighMatch
                                                      ? (isDark
                                                          ? const Color(
                                                              0xFF6EE7B7)
                                                          : const Color(
                                                              0xFF047857))
                                                      : primaryBlue,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: peer.skills.map((skill) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? AppColors.royalBlueSoftDark
                                                : AppColors.royalBlueSoft,
                                            borderRadius:
                                                BorderRadius.circular(999),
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
                                          child: SizedBox(
                                            height: 38,
                                            child: ElevatedButton(
                                              onPressed: isInvited
                                                  ? null
                                                  : () {
                                                      store
                                                          .sendCollabInviteToPeer(
                                                              peer);
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'Undangan dikirim ke ${peer.name}.',
                                                          ),
                                                          behavior:
                                                              SnackBarBehavior
                                                                  .floating,
                                                        ),
                                                      );
                                                    },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: primaryBlue,
                                                disabledBackgroundColor: isDark
                                                    ? const Color(0xFF064E3B)
                                                    : const Color(0xFFECFDF5),
                                                disabledForegroundColor:
                                                    AppColors.success,
                                                padding: EdgeInsets.zero,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: Text(
                                                isInvited
                                                    ? 'Diundang ✓'
                                                    : '+ Undang',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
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
                                                Navigator.of(context).push(
                                                  cupertinoRoute<void>(
                                                    PublicProfileScreen(
                                                      peer: peer,
                                                    ),
                                                  ),
                                                );
                                              },
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: headingColor,
                                                side: BorderSide(
                                                  color: borderColor,
                                                ),
                                                padding: EdgeInsets.zero,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: Text(
                                                'Profil',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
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
