import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/data/mock_projects_data.dart';
import '../../core/data/mock_stage4_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';

/// Halaman Kelola Skill AI (`12B - Kelola Skill AI`).
///
/// Dilengkapi **editable input field** username GitHub + tombol `Sinkron`:
/// - Jika kolom username dikosongkan lalu klik Sinkron/Simpan ->
///   `isGithubConnected = false` (Tab GitHub `07C`, Beranda `05B`, Proyek `06B`
///   otomatis beralih ke state Belum Terhubung).
/// - Jika kolom username diisi lalu klik Sinkron/Simpan -> loading `650 ms`,
///   set `isGithubConnected = true` & perbarui username, seluruh layar kembali
///   menampilkan skor AI Match.
class ManageSkillsScreen extends StatefulWidget {
  const ManageSkillsScreen({super.key});

  @override
  State<ManageSkillsScreen> createState() => _ManageSkillsScreenState();
}

class _ManageSkillsScreenState extends State<ManageSkillsScreen> {
  late final TextEditingController _githubController;
  bool _isSyncing = false;

  static const List<String> _suggestedSkills = [
    'AWS / Cloud',
    'PyTorch',
    'PostgreSQL',
    'Next.js',
    'TypeScript',
    'MQTT / IoT',
    'Kubernetes',
    'Supabase',
  ];

  @override
  void initState() {
    super.initState();
    final session = AppSessionController.instance;
    _githubController = TextEditingController(
      text: session.isGithubConnected ? session.githubUsername : '',
    );
  }

  @override
  void dispose() {
    _githubController.dispose();
    super.dispose();
  }

  Future<void> _handleSyncGithub({bool popAfterSave = false}) async {
    if (_isSyncing) return;
    FocusScope.of(context).unfocus();

    final rawInput = _githubController.text.trim();
    final session = AppSessionController.instance;
    final store = MockStage4Controller.instance;

    if (rawInput.isEmpty) {
      await session.syncGithubAccount('');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Tautan GitHub diputus. Beranda, Proyek, dan Tab GitHub beralih ke mode Belum Terhubung.',
            ),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.fromLTRB(16, 0, 16, 94),
          ),
        );
      if (popAfterSave) {
        Navigator.of(context).maybePop();
      }
      return;
    }

    setState(() => _isSyncing = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    try {
      await session.syncGithubAccount(rawInput);
      if (!AppConfig.useMockMode) {
        await Future.wait<void>([
          MockStage4Controller.instance.loadFromBackend(),
          MockProjectsController.instance.loadFromBackend(),
        ]);
      }
      store.markGithubSyncedJustNow();

      if (!mounted) return;
      _githubController.text = session.githubUsername;
      setState(() => _isSyncing = false);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Berhasil sinkronisasi @${session.githubUsername}! Skor AI Match diperbarui.',
            ),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 94),
          ),
        );

      if (popAfterSave) {
        Navigator.of(context).maybePop();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSyncing = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 94),
          ),
        );
    }
  }

  void _showAddSkillDialog() {
    final skillCtrl = TextEditingController();
    final store = MockStage4Controller.instance;

    showAppDialog<void>(
      context: context,
      builder: (dialogCtx) {
        final isDark = Theme.of(dialogCtx).brightness == Brightness.dark;
        final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
        final headingColor =
            isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
        final mutedColor =
            isDark ? AppColors.textMutedDark : AppColors.textMuted;
        final borderColor =
            isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
        final primaryBlue =
            isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

        return Material(
          color: Colors.transparent,
          child: Container(
            width: 332,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tambah Skill Utama',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ketik nama teknologi atau pilih dari saran di bawah.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: mutedColor,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: skillCtrl,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (val) {
                    if (val.trim().isNotEmpty) {
                      store.addPrimarySkill(val);
                      Navigator.of(dialogCtx).pop();
                    }
                  },
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Kubernetes, Go, LangChain...',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _suggestedSkills
                      .where((s) => !store.primarySkills.contains(s))
                      .take(6)
                      .map((suggestion) {
                    return ActionChip(
                      label: Text(
                        '+ $suggestion',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: primaryBlue,
                        ),
                      ),
                      backgroundColor: isDark
                          ? AppColors.royalBlueSoftDark
                          : AppColors.royalBlueSoft,
                      side: BorderSide(
                        color: primaryBlue.withValues(alpha: 0.25),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      onPressed: () {
                        store.addPrimarySkill(suggestion);
                        Navigator.of(dialogCtx).pop();
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogCtx).pop(),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (skillCtrl.text.trim().isNotEmpty) {
                            store.addPrimarySkill(skillCtrl.text);
                          }
                          Navigator.of(dialogCtx).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: const Text('Tambah'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(skillCtrl.dispose);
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
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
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
        final strength = store.profileStrengthPercent;

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE CURVED HEADER (12B)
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
                      padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 18),
                      child: SizedBox(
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
                              'Kelola Skill AI',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _isSyncing
                                    ? null
                                    : () => _handleSyncGithub(),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  _isSyncing ? 'Proses...' : 'Sinkron',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.94),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // SCROLLABLE CONTENT
              // ===============================================================
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Kekuatan Profil AI Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: primaryBlue.withValues(
                              alpha: isDark ? 0.40 : 0.26,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Kekuatan Profil AI',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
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
                                    color: isConnected
                                        ? (isDark
                                            ? const Color(0xFF064E3B)
                                            : const Color(0xFFECFDF5))
                                        : (isDark
                                            ? const Color(0xFF451A03)
                                            : const Color(0xFFFFFBEB)),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: (isConnected
                                              ? AppColors.success
                                              : AppColors.warning)
                                          .withValues(alpha: 0.42),
                                    ),
                                  ),
                                  child: Text(
                                    isConnected
                                        ? '$strength% Kuat'
                                        : '$strength% Perlu GitHub',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isConnected
                                          ? (isDark
                                              ? const Color(0xFF6EE7B7)
                                              : const Color(0xFF047857))
                                          : (isDark
                                              ? const Color(0xFFFCD34D)
                                              : const Color(0xFFB45309)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                height: 8,
                                width: double.infinity,
                                color: isDark
                                    ? AppColors.surfaceDarkElevated
                                    : const Color(0xFFE5EAF3),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: (strength / 100).clamp(0.1, 1.0),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: isConnected
                                            ? const [
                                                AppColors.royalBlue,
                                                AppColors.success,
                                              ]
                                            : const [
                                                AppColors.warning,
                                                Color(0xFFFBBF24),
                                              ],
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              isConnected
                                  ? 'Profil sangat optimal — tambah 1 skill Cloud/DevOps untuk mencapai 100%.'
                                  : 'Hubungkan akun GitHub publik Anda di bawah agar mesin AI dapat menghitung skor kecocokan proyek.',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: bodyColor,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 2. Akun GitHub Card (Editable Input + Sinkron)
                      Container(
                        width: double.infinity,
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
                              children: [
                                Expanded(
                                  child: Text(
                                    'Akun GitHub',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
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
                                    color: isConnected
                                        ? (isDark
                                            ? const Color(0xFF064E3B)
                                            : const Color(0xFFECFDF5))
                                        : (isDark
                                            ? const Color(0xFF451A03)
                                            : const Color(0xFFFFFBEB)),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: (isConnected
                                              ? AppColors.success
                                              : AppColors.warning)
                                          .withValues(alpha: 0.40),
                                    ),
                                  ),
                                  child: Text(
                                    isConnected
                                        ? 'Terhubung'
                                        : 'Belum Terhubung',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isConnected
                                          ? (isDark
                                              ? const Color(0xFF6EE7B7)
                                              : const Color(0xFF047857))
                                          : (isDark
                                              ? const Color(0xFFFCD34D)
                                              : const Color(0xFFB45309)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Username / Tautan GitHub',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: bodyColor,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Editable GitHub Input + Sinkron Button
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 44,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.surfaceDarkElevated
                                          : const Color(0xFFF3F6FC),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: borderColor),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          LucideIcons.gitBranch,
                                          size: 16,
                                          color: headingColor,
                                        ),
                                        const SizedBox(width: 7),
                                        Expanded(
                                          child: TextField(
                                            controller: _githubController,
                                            onChanged: (_) => setState(() {}),
                                            textInputAction:
                                                TextInputAction.done,
                                            onSubmitted: (_) =>
                                                _handleSyncGithub(),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: headingColor,
                                            ),
                                            decoration: InputDecoration(
                                              prefixText: 'github.com/',
                                              prefixStyle:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: mutedColor,
                                              ),
                                              hintText: 'username',
                                              hintStyle:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 12.5,
                                                color: mutedColor
                                                    .withValues(alpha: 0.7),
                                              ),
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              filled: false,
                                              isDense: true,
                                              contentPadding: EdgeInsets.zero,
                                            ),
                                          ),
                                        ),
                                        if (_githubController.text.isNotEmpty) ...[
                                          const SizedBox(width: 4),
                                          GestureDetector(
                                            onTap: () {
                                              _githubController.clear();
                                              setState(() {});
                                            },
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              decoration: BoxDecoration(
                                                color: mutedColor.withValues(
                                                  alpha: 0.16,
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                LucideIcons.x,
                                                size: 12,
                                                color: bodyColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  height: 44,
                                  child: ElevatedButton(
                                    onPressed: _isSyncing
                                        ? null
                                        : () => _handleSyncGithub(),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryBlue,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 13,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: _isSyncing
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                LucideIcons.refreshCw,
                                                size: 14,
                                                color: Colors.white,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                'Sinkron',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),
                            Text(
                              'Ubah username untuk mengganti akun GitHub yang terhubung. Kosongkan lalu klik Sinkron untuk memutus koneksi.',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: mutedColor,
                                height: 1.35,
                              ),
                            ),

                            const SizedBox(height: 12),
                            Divider(height: 1, color: borderColor),
                            const SizedBox(height: 8),

                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Otomatis deteksi skill dari repo publik',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: headingColor,
                                    ),
                                  ),
                                ),
                                Switch.adaptive(
                                  value: store.autoDetectGithubSkills,
                                  activeTrackColor: primaryBlue,
                                  onChanged: store.setAutoDetectGithubSkills,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 3. Skill Utama (N) Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Skill Utama (${store.primarySkills.length})',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: headingColor,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ...store.primarySkills.map((skill) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.royalBlueSoftDark
                                          : AppColors.royalBlueSoft,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color:
                                            primaryBlue.withValues(alpha: 0.28),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          skill,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: primaryBlue,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        GestureDetector(
                                          onTap: () =>
                                              store.removePrimarySkill(skill),
                                          child: Icon(
                                            LucideIcons.x,
                                            size: 13,
                                            color: primaryBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                GestureDetector(
                                  onTap: _showAddSkillDialog,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.transparent,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: primaryBlue,
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Text(
                                      '+ Tambah Skill',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: primaryBlue,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 4. Minat Bidang Proyek Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Minat Bidang Proyek',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: headingColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Pilih bidang agar rekomendasi proyek lebih relevan',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: mutedColor,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: MockStage4Controller
                                  .availableInterestOptions
                                  .map((interest) {
                                final active =
                                    store.projectInterests.contains(interest);
                                return GestureDetector(
                                  onTap: () =>
                                      store.toggleProjectInterest(interest),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 170),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? primaryBlue
                                          : (isDark
                                              ? AppColors.surfaceDarkElevated
                                              : const Color(0xFFF3F6FC)),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color:
                                            active ? primaryBlue : borderColor,
                                      ),
                                    ),
                                    child: Text(
                                      interest,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: active
                                            ? Colors.white
                                            : headingColor,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ===============================================================
              // STICKY BOTTOM CTA BAR
              // ===============================================================
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding + 14),
                decoration: BoxDecoration(
                  color: cardBg,
                  border: Border(top: BorderSide(color: borderColor)),
                ),
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSyncing
                        ? null
                        : () => _handleSyncGithub(popAfterSave: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: _isSyncing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Simpan & Perbarui Skor AI',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
