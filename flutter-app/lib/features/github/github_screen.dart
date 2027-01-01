import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/data/mock_projects_data.dart';
import '../../core/data/mock_stage4_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/services/api_service.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_skeleton_wrapper.dart';
import '../../core/widgets/social_icons.dart';
import '../profile/manage_skills_screen.dart';

/// Halaman GitHub Sync & Analisis AI — Tab 4 (`07B` & `07C`).
///
/// Reaktif terhadap [AppSessionController.isGithubConnected]:
/// - `true` (`07B`): menampilkan profil GitHub, statistik, distribusi skill dari
///   repo, dan daftar repositori teranalisis.
/// - `false` (`07C`): menampilkan Empty State dengan tombol CTA
///   `"Hubungkan di Kelola Skill AI →"` yang membuka [ManageSkillsScreen] (`12B`).
class GithubScreen extends StatefulWidget {
  const GithubScreen({super.key});

  @override
  State<GithubScreen> createState() => _GithubScreenState();
}

class _GithubScreenState extends State<GithubScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = AppConfig.useMockMode;
  Timer? _loadingTimer;
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    if (AppConfig.useMockMode) {
      _loadingTimer = Timer(const Duration(milliseconds: 580), () {
        if (mounted) setState(() => _isLoading = false);
      });
    }
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    _spinController.dispose();
    super.dispose();
  }

  Future<void> _triggerResync() async {
    _loadingTimer?.cancel();
    if (mounted) setState(() => _isLoading = true);
    _spinController.repeat();
    if (!AppConfig.useMockMode) {
      try {
        final ghUser = AppSessionController.instance.githubUsername;
        await ApiService.instance.syncGitHub(
          githubUsername: ghUser.isNotEmpty ? ghUser : null,
        );
        await Future.wait<void>([
          MockStage4Controller.instance.loadFromBackend(),
          MockProjectsController.instance.loadFromBackend(),
        ]);
        if (!mounted) return;
        _spinController.stop();
        _spinController.reset();
        MockStage4Controller.instance.markGithubSyncedJustNow();
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Repositori @${AppSessionController.instance.githubUsername} berhasil disinkronkan.',
            ),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 96, left: 16, right: 16),
          ),
        );
      } catch (e) {
        if (!mounted) return;
        _spinController.stop();
        _spinController.reset();
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 96, left: 16, right: 16),
          ),
        );
      }
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    _spinController.stop();
    _spinController.reset();
    MockStage4Controller.instance.markGithubSyncedJustNow();
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Repositori @${AppSessionController.instance.githubUsername} berhasil disinkronkan.',
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 96, left: 16, right: 16),
      ),
    );
  }

  void _openManageSkills() {
    Navigator.of(context).push(
      cupertinoRoute<void>(const ManageSkillsScreen()),
    );
  }

  void _showHelpSheet() {
    showAppBottomSheet<void>(
      context: context,
      contentPadding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
      builder: (sheetCtx) {
        final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
        final headingColor =
            isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
        final bodyColor =
            isDark ? AppColors.textBodyDark : AppColors.textBodyLight;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tentang Sinkronisasi GitHub AI',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ProjectMatch AI membaca metadata repositori publik GitHub Anda (bahasa pemrograman, topik, dan frekuensi commit) untuk menghitung skor kecocokan proyek secara otomatis tanpa menyimpan kode sumber privat.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: bodyColor,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.of(sheetCtx).pop(),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: const Text('Mengerti'),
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
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return ListenableBuilder(
      listenable: Listenable.merge([
        AppSessionController.instance,
        MockStage4Controller.instance,
      ]),
      builder: (context, _) {
        final session = AppSessionController.instance;
        final store = MockStage4Controller.instance;
        final isConnected = session.isGithubConnected;
        final username = session.githubUsername.isNotEmpty
            ? session.githubUsername
            : AppSessionController.defaultGithubUsername;

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE CURVED HERO HEADER (07B & 07C)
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
                      padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 20),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'GitHub & Analisis AI',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.4,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Sinkronisasi repo untuk skor kecocokan AI',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        color: const Color(0xFFDBEAFE),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Material(
                                color: Colors.white.withValues(alpha: 0.14),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: isConnected
                                      ? _triggerResync
                                      : _showHelpSheet,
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
                                    child: isConnected
                                        ? RotationTransition(
                                            turns: _spinController,
                                            child: const Icon(
                                              LucideIcons.refreshCw,
                                              size: 18,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            LucideIcons.circleQuestionMark,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Glass GitHub Account Status Card inside Header
                          isConnected
                              ? _buildConnectedHeaderCard(
                                  username: username,
                                  lastSyncLabel: store.lastGithubSyncLabel,
                                )
                              : _buildDisconnectedHeaderCard(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // BODY (07B Connected vs 07C Disconnected Empty State)
              // ===============================================================
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.royalBlue,
                  onRefresh: isConnected
                      ? _triggerResync
                      : () async =>
                          Future<void>.delayed(const Duration(milliseconds: 300)),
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
                        child: isConnected
                            ? _buildConnectedBody(
                                key: const ValueKey('gh_connected'),
                                isDark: isDark,
                              )
                            : _buildDisconnectedBody(
                                key: const ValueKey('gh_disconnected'),
                                isDark: isDark,
                              ),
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

  Widget _buildConnectedHeaderCard({
    required String username,
    required String lastSyncLabel,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const GithubLogoIcon(
                  size: 24,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '@$username',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'github.com/$username',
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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: const Color(0xFF34D399).withValues(alpha: 0.65),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF34D399),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Terhubung',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withValues(alpha: 0.20), height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Sinkron terakhir: $lastSyncLabel',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: const Color(0xFFDBEAFE),
                  ),
                ),
              ),
              Text(
                'AI Engine Ready',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF93C5FD),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDisconnectedHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                alignment: Alignment.center,
                child: const GithubLogoIcon(
                  size: 22,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GitHub Belum Terhubung',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Tautkan akun untuk mulai analisis',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: const Color(0xFFDBEAFE),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: const Color(0xFFFBBF24).withValues(alpha: 0.70),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFBBF24),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Belum Terhubung',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFEF3C7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withValues(alpha: 0.20), height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Belum pernah disinkronkan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: const Color(0xFFDBEAFE),
                  ),
                ),
              ),
              Text(
                'AI Engine Standby',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFFDE68A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 07B: CONNECTED BODY (Stats + Distribusi Skill + Repositori Teranalisis)
  // ===========================================================================
  Widget _buildConnectedBody({
    required Key key,
    required bool isDark,
  }) {
    final store = MockStage4Controller.instance;
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 3-Column Unified Stats Card: 94% | 14 | 248
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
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
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _GithubStatCell(
                    value: '${store.githubScore}%',
                    label: 'Skor GitHub',
                    color: primaryBlue,
                    mutedColor: mutedColor,
                  ),
                ),
                VerticalDivider(color: borderColor, width: 1, thickness: 1),
                Expanded(
                  child: _GithubStatCell(
                    value: '${store.githubRepoCount}',
                    label: 'Repo Publik',
                    color: headingColor,
                    mutedColor: mutedColor,
                  ),
                ),
                VerticalDivider(color: borderColor, width: 1, thickness: 1),
                Expanded(
                  child: _GithubStatCell(
                    value: '${store.githubCommitCount}',
                    label: 'Commit 90 Hari',
                    color: AppColors.success,
                    mutedColor: mutedColor,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Distribusi Skill dari Repo Card
        Container(
          width: double.infinity,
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
                  Expanded(
                    child: Text(
                      'Distribusi Skill dari Repo',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: headingColor,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.royalBlueSoftDark
                          : AppColors.royalBlueSoft,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: primaryBlue.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Text(
                      'AI Synced',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...store.skillDistributions.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.label,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: headingColor,
                              ),
                            ),
                          ),
                          Text(
                            '${item.percent}%',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: item.color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          height: 7,
                          width: double.infinity,
                          color: isDark
                              ? AppColors.surfaceDarkElevated
                              : const Color(0xFFE5EAF3),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (item.percent / 100).clamp(0.05, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: item.color,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 4),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: store.detectedTags.map((tag) {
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
          ),
        ),

        const SizedBox(height: 18),

        // Repositori Teranalisis Header
        Row(
          children: [
            Expanded(
              child: Text(
                'Repositori Teranalisis',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: headingColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: _triggerResync,
              child: Text(
                'Sinkron Ulang',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Repo Cards
        ...store.analyzedRepos.map((repo) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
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
                    children: [
                      Expanded(
                        child: Text(
                          repo.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: headingColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: repo.badgeColor.withValues(
                            alpha: isDark ? 0.22 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: repo.badgeColor.withValues(alpha: 0.40),
                          ),
                        ),
                        child: Text(
                          repo.badgeLabel,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Color.lerp(repo.badgeColor, Colors.white, 0.35)
                                : repo.badgeColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    repo.description,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: bodyColor,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: repo.tags.map((tag) {
                            return Container(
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
                                tag,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: primaryBlue,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '★ ${repo.stars}  •  ${repo.updatedAgo}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: mutedColor,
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
  // 07C: DISCONNECTED EMPTY STATE
  // ===========================================================================
  Widget _buildDisconnectedBody({
    required Key key,
    required bool isDark,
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

    const benefits = [
      'Deteksi otomatis skill & bahasa pemrograman',
      'Dapatkan Skor GitHub untuk rekomendasi proyek',
      'Tampilkan portofolio terverifikasi ke calon tim',
    ];

    return Column(
      key: key,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: AppColors.modalScrim.withValues(
                  alpha: isDark ? 0.16 : 0.04,
                ),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              // Circular Soft Blue Halo + GitHub Logo + Sparkle Badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? AppColors.royalBlueSoftDark
                          : AppColors.royalBlueSoft,
                      border: Border.all(
                        color: primaryBlue.withValues(alpha: 0.22),
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? AppColors.cardDark
                            : Colors.white,
                      ),
                      alignment: Alignment.center,
                      child: GithubLogoIcon(
                        size: 34,
                        color: primaryBlue,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: primaryBlue.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Icon(
                        LucideIcons.sparkles,
                        size: 13,
                        color: primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Text(
                'Hubungkan Akun GitHub Anda',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: headingColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Analisis repositori publik Anda secara otomatis untuk meningkatkan skor kecocokan proyek AI.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: mutedColor,
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 18),

              // 3 Checkmark Benefits Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDarkElevated
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: List.generate(benefits.length, (i) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: i < 2 ? 10 : 0),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.royalBlueSoftDark
                                  : AppColors.royalBlueSoft,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LucideIcons.check,
                              size: 12,
                              color: primaryBlue,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              benefits[i],
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: bodyColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 20),

              // Primary CTA -> ManageSkillsScreen (12B)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _openManageSkills,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(
                    'Hubungkan di Kelola Skill AI →',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              Text(
                'Pengaturan tautan dilakukan melalui halaman Edit Profil & Kelola Skill AI',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: mutedColor,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Info Tip Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.royalBlueSoftDark.withValues(alpha: 0.55)
                : const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: primaryBlue.withValues(alpha: isDark ? 0.35 : 0.25),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                LucideIcons.info,
                size: 16,
                color: primaryBlue,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tip: Pastikan repositori unggulan Anda disetel Publik agar dapat dibaca oleh sistem analisis AI.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.royalBlueLight
                        : AppColors.royalBlueDeep,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GithubStatCell extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final Color mutedColor;

  const _GithubStatCell({
    required this.value,
    required this.label,
    required this.color,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: mutedColor,
          ),
        ),
      ],
    );
  }
}
