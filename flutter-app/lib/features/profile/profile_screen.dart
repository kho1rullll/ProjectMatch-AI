import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/data/mock_stage4_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/app_skeleton_wrapper.dart';
import '../auth/auth_screen.dart';
import 'edit_profile_screen.dart';
import 'manage_skills_screen.dart';
import 'project_history_screen.dart';

/// Halaman Profil Mahasiswa — Tab 5 (`08 - Profil Mahasiswa`) lengkap dengan:
/// - Bottom Sheet Pilihan Tema (`08B`) via [showAppBottomSheet] (`AnimatedTheme 250 ms`).
/// - Menu `Edit Profil` -> [EditProfileScreen] (`12A`).
/// - Menu `Kelola Skill AI` -> [ManageSkillsScreen] (`12B`).
/// - Menu `Riwayat Proyek` -> [ProjectHistoryScreen] (`12C`, `12D`, `12E`).
/// - Menu `Keluar` -> Center Alert Dialog (`12F`) via [showAppDialog] yang
///   mengatur `isLoggedIn = false` dan mengarahkan kembali ke [AuthScreen].
class ProfileScreen extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;

  const ProfileScreen({
    super.key,
    required this.onSwitchTab,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = AppConfig.useMockMode;
  Timer? _loadingTimer;

  @override
  void initState() {
    super.initState();
    if (AppConfig.useMockMode) {
      _loadingTimer = Timer(const Duration(milliseconds: 520), () {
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
    await Future<void>.delayed(const Duration(milliseconds: 520));
    if (mounted) setState(() => _isLoading = false);
  }

  // ===========================================================================
  // 08B - PILIH TEMA (BOTTOM SHEET)
  // ===========================================================================
  void _showThemeBottomSheet() {
    showAppBottomSheet<void>(
      context: context,
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      builder: (sheetCtx) {
        return ListenableBuilder(
          listenable: ThemeController.instance,
          builder: (ctx, _) {
            final theme = Theme.of(ctx);
            final isDark = theme.brightness == Brightness.dark;
            final headingColor = theme.colorScheme.onSurface;
            final mutedColor =
                isDark ? AppColors.textMutedDark : AppColors.textMuted;
            final currentMode = ThemeController.instance.themeMode;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: headingColor,
                        ),
                        child: const Text('Tampilan Aplikasi'),
                      ),
                    ),
                    Material(
                      color: isDark
                          ? AppColors.surfaceDarkElevated
                          : const Color(0xFFF1F5F9),
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => Navigator.of(ctx).pop(),
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(
                            LucideIcons.x,
                            size: 17,
                            color: mutedColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _ThemeRadioCard(
                  icon: LucideIcons.contrast,
                  iconBg: isDark
                      ? AppColors.royalBlueSoftDark
                      : AppColors.royalBlueSoft,
                  iconColor: isDark
                      ? AppColors.royalBlueLight
                      : AppColors.royalBlue,
                  title: 'Ikuti Sistem',
                  subtitle: 'Otomatis ikuti tema & jadwal perangkat',
                  selected: currentMode == ThemeMode.system,
                  isDark: isDark,
                  onTap: () =>
                      ThemeController.instance.setThemeMode(ThemeMode.system),
                ),
                const SizedBox(height: 10),

                _ThemeRadioCard(
                  icon: LucideIcons.sun,
                  iconBg: isDark
                      ? const Color(0xFF451A03)
                      : const Color(0xFFFEF3C7),
                  iconColor: const Color(0xFFD97706),
                  title: 'Mode Terang',
                  subtitle: 'Tampilan cerah untuk aktivitas siang hari',
                  selected: currentMode == ThemeMode.light,
                  isDark: isDark,
                  onTap: () =>
                      ThemeController.instance.setThemeMode(ThemeMode.light),
                ),
                const SizedBox(height: 10),

                _ThemeRadioCard(
                  icon: LucideIcons.moon,
                  iconBg: isDark
                      ? AppColors.surfaceDarkElevated
                      : const Color(0xFFF1F5F9),
                  iconColor: isDark
                      ? AppColors.textHeadingDark
                      : const Color(0xFF334155),
                  title: 'Mode Gelap',
                  subtitle: 'Nyaman di mata saat malam & hemat daya',
                  selected: currentMode == ThemeMode.dark,
                  isDark: isDark,
                  onTap: () =>
                      ThemeController.instance.setThemeMode(ThemeMode.dark),
                ),

                const SizedBox(height: 16),
                Text(
                  'Perubahan tema langsung diterapkan di seluruh aplikasi.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: mutedColor,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // 12F - KONFIRMASI KELUAR (CENTER ALERT DIALOG)
  // ===========================================================================
  void _showLogoutConfirmDialog() {
    final fullName = MockStage4Controller.instance.fullName;

    showAppDialog<void>(
      context: context,
      builder: (dialogCtx) {
        final isDark = Theme.of(dialogCtx).brightness == Brightness.dark;
        final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
        final headingColor =
            isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
        final bodyColor =
            isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
        final borderColor =
            isDark ? AppColors.borderDark : AppColors.borderLightSubtle;

        return Material(
          color: Colors.transparent,
          child: Container(
            width: 330,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.24),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF450A0A)
                        : const Color(0xFFFEE2E2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.logOut,
                    size: 24,
                    color: Color(0xFFDC2626),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Keluar dari Akun?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Anda akan keluar dari akun $fullName. Seluruh data proyek, riwayat, dan sinkronisasi GitHub Anda tetap tersimpan aman.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: bodyColor,
                    height: 1.48,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: TextButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(),
                          style: TextButton.styleFrom(
                            backgroundColor: isDark
                                ? AppColors.surfaceDarkElevated
                                : const Color(0xFFF1F5F9),
                            foregroundColor: headingColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () async {
                            Navigator.of(dialogCtx).pop();
                            await AppSessionController.instance.logout();
                            if (!mounted) return;
                            Navigator.of(context, rootNavigator: true)
                                .pushAndRemoveUntil(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    const AuthScreen(initialIsRegister: false),
                              ),
                              (route) => false,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          child: Text(
                            'Ya, Keluar',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return ListenableBuilder(
      listenable: Listenable.merge([
        AppSessionController.instance,
        MockStage4Controller.instance,
        ThemeController.instance,
      ]),
      builder: (context, _) {
        final session = AppSessionController.instance;
        final store = MockStage4Controller.instance;
        final isGithubConnected = session.isGithubConnected;
        final ghUsername = session.githubUsername.isNotEmpty
            ? session.githubUsername
            : AppSessionController.defaultGithubUsername;
        final skills = store.primarySkills;
        final visibleSkills = skills.take(4).toList();
        final overflowCount = (skills.length - 4).clamp(0, 99);

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE CURVED HERO HEADER (08)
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
                          // Top Row: Profil Mahasiswa + Sun Theme Button (08B)
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Profil Mahasiswa',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.4,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Tooltip(
                                message: 'Pilih Tema Aplikasi',
                                child: Material(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: _showThemeBottomSheet,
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
                                        LucideIcons.sun,
                                        size: 19,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Glass Student Profile Card inside Header
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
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
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: const Color(0xFF1E40AF)
                                                .withValues(alpha: 0.55),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.85),
                                              width: 2,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            store.initials,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        if (store.readyToCollaborate)
                                          Positioned(
                                            right: 0,
                                            bottom: 0,
                                            child: Container(
                                              width: 15,
                                              height: 15,
                                              decoration: BoxDecoration(
                                                color: AppColors.success,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 2,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            store.fullName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            'NIM ${store.nim}  •  Angkatan ${store.angkatan}',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              color: const Color(0xFFDBEAFE),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            store.programStudi,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              color: Colors.white
                                                  .withValues(alpha: 0.90),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Divider(
                                  color: Colors.white.withValues(alpha: 0.20),
                                  height: 1,
                                ),
                                const SizedBox(height: 11),
                                Row(
                                  children: [
                                    Icon(
                                      isGithubConnected
                                          ? LucideIcons.check
                                          : LucideIcons.circleAlert,
                                      size: 14,
                                      color: isGithubConnected
                                          ? const Color(0xFF34D399)
                                          : const Color(0xFFFBBF24),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        isGithubConnected
                                            ? 'GitHub Terverifikasi • @$ghUsername'
                                            : 'GitHub Belum Terhubung',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.of(context).push(
                                          cupertinoRoute<void>(
                                            const ManageSkillsScreen(),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: (isGithubConnected
                                                  ? const Color(0xFF10B981)
                                                  : const Color(0xFFF59E0B))
                                              .withValues(alpha: 0.26),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: (isGithubConnected
                                                    ? const Color(0xFF34D399)
                                                    : const Color(0xFFFBBF24))
                                                .withValues(alpha: 0.65),
                                          ),
                                        ),
                                        child: Text(
                                          isGithubConnected
                                              ? 'Terhubung'
                                              : 'Hubungkan',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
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
                  ],
                ),
              ),

              // ===============================================================
              // SCROLLABLE BODY (Stats + Skill Utama + 4 Menu Rows)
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
                      bottomPadding + 124,
                    ),
                    child: AppSkeletonWrapper(
                      isLoading: _isLoading,
                      child: Column(
                        children: [
                          // 3 Quick Stat Cards: 2 Proyek Aktif | 5 Selesai | 94% Skor Profil
                          Row(
                            children: [
                              Expanded(
                                child: _ProfileStatCard(
                                  value: '${store.ongoingHistoryProjects.length}',
                                  label: 'Proyek Aktif',
                                  valueColor: primaryBlue,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _ProfileStatCard(
                                  value:
                                      '${store.completedHistoryProjects.length}',
                                  label: 'Selesai',
                                  valueColor: AppColors.success,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _ProfileStatCard(
                                  value: isGithubConnected
                                      ? '${store.profileStrengthPercent}%'
                                      : '—',
                                  label: 'Skor Profil',
                                  valueColor: headingColor,
                                  isDark: isDark,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Skill Utama Card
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
                                        'Skill Utama',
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
                                        color: isGithubConnected
                                            ? (isDark
                                                ? AppColors.royalBlueSoftDark
                                                : AppColors.royalBlueSoft)
                                            : (isDark
                                                ? const Color(0xFF451A03)
                                                : const Color(0xFFFFFBEB)),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: (isGithubConnected
                                                  ? primaryBlue
                                                  : AppColors.warning)
                                              .withValues(alpha: 0.30),
                                        ),
                                      ),
                                      child: Text(
                                        isGithubConnected
                                            ? 'AI Synced'
                                            : 'Belum Sinkron',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isGithubConnected
                                              ? primaryBlue
                                              : (isDark
                                                  ? const Color(0xFFFCD34D)
                                                  : const Color(0xFFB45309)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 7,
                                  runSpacing: 7,
                                  children: [
                                    ...visibleSkills.map((skill) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 5.5,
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
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: primaryBlue,
                                          ),
                                        ),
                                      );
                                    }),
                                    if (overflowCount > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppColors.surfaceDarkElevated
                                              : const Color(0xFFF1F5F9),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          '+$overflowCount',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: headingColor,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Icon(
                                      LucideIcons.gitBranch,
                                      size: 15,
                                      color: headingColor,
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        isGithubConnected
                                            ? 'github.com/$ghUsername'
                                            : 'Belum menautkan akun GitHub',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: headingColor,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => widget.onSwitchTab(3),
                                      child: Text(
                                        isGithubConnected
                                            ? 'Buka Profil'
                                            : 'Tautkan',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: primaryBlue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Menu Card (Edit Profil, Kelola Skill AI, Riwayat Proyek, Keluar)
                          Container(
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
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                _ProfileMenuRow(
                                  icon: LucideIcons.user,
                                  iconBg: isDark
                                      ? AppColors.royalBlueSoftDark
                                      : AppColors.royalBlueSoft,
                                  iconColor: primaryBlue,
                                  title: 'Edit Profil',
                                  subtitle: 'Perbarui data mahasiswa & bio',
                                  isDark: isDark,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      cupertinoRoute<void>(
                                        const EditProfileScreen(),
                                      ),
                                    );
                                  },
                                ),
                                Divider(
                                  height: 1,
                                  indent: 66,
                                  color: borderColor,
                                ),
                                _ProfileMenuRow(
                                  icon: LucideIcons.sparkles,
                                  iconBg: isDark
                                      ? const Color(0xFF1E1B4B)
                                      : const Color(0xFFEEF2FF),
                                  iconColor: const Color(0xFF4F46E5),
                                  title: 'Kelola Skill AI',
                                  subtitle: 'Sinkronisasi skill & minat GitHub',
                                  isDark: isDark,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      cupertinoRoute<void>(
                                        const ManageSkillsScreen(),
                                      ),
                                    );
                                  },
                                ),
                                Divider(
                                  height: 1,
                                  indent: 66,
                                  color: borderColor,
                                ),
                                _ProfileMenuRow(
                                  icon: LucideIcons.folderCheck,
                                  iconBg: isDark
                                      ? const Color(0xFF064E3B)
                                      : const Color(0xFFECFDF5),
                                  iconColor: AppColors.success,
                                  title: 'Riwayat Proyek',
                                  subtitle:
                                      '${store.completedHistoryProjects.length} selesai • ${store.ongoingHistoryProjects.length} sedang berjalan',
                                  isDark: isDark,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      cupertinoRoute<void>(
                                        ProjectHistoryScreen(
                                          onSwitchTab: widget.onSwitchTab,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Divider(
                                  height: 1,
                                  indent: 66,
                                  color: borderColor,
                                ),
                                _ProfileMenuRow(
                                  icon: LucideIcons.logOut,
                                  iconBg: isDark
                                      ? const Color(0xFF450A0A)
                                      : const Color(0xFFFEF2F2),
                                  iconColor: const Color(0xFFDC2626),
                                  title: 'Keluar',
                                  subtitle: 'Keluar dari akun mahasiswa',
                                  isDestructive: true,
                                  isDark: isDark,
                                  onTap: _showLogoutConfirmDialog,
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
        );
      },
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;
  final bool isDark;

  const _ProfileStatCard({
    required this.value,
    required this.label,
    required this.valueColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLightSubtle,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.modalScrim.withValues(
              alpha: isDark ? 0.14 : 0.04,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: valueColor,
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
              color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isDestructive;
  final bool isDark;
  final VoidCallback onTap;

  const _ProfileMenuRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.isDestructive = false,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final headingColor = isDestructive
        ? const Color(0xFFDC2626)
        : (isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight);
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: iconColor),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: headingColor,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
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
                color: isDestructive
                    ? const Color(0xFFDC2626).withValues(alpha: 0.75)
                    : mutedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeRadioCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _ThemeRadioCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;

    return Material(
      color: selected
          ? (isDark
              ? AppColors.royalBlueSoftDark.withValues(alpha: 0.6)
              : AppColors.royalBlueSoft)
          : (isDark ? AppColors.surfaceDarkElevated : Colors.white),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? primaryBlue : borderColor,
              width: selected ? 1.6 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: headingColor,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? primaryBlue : Colors.transparent,
                  border: Border.all(
                    color: selected ? primaryBlue : mutedColor.withValues(alpha: 0.45),
                    width: selected ? 6 : 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
