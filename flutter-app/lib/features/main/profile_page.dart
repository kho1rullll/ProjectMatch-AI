import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/models/student_models.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/curved_header_clipper.dart';
import '../../core/widgets/notifications_sheet.dart';
import '../../core/widgets/server_config_sheet.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback onNavigateGithub;

  const ProfilePage({
    super.key,
    required this.onNavigateGithub,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  StudentProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    ApiService.instance.profileSyncVersion.addListener(_onProfileSync);
  }

  @override
  void dispose() {
    ApiService.instance.profileSyncVersion.removeListener(_onProfileSync);
    super.dispose();
  }

  void _onProfileSync() {
    _loadProfile(silent: true);
  }

  Future<void> _loadProfile({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() => _isLoading = true);
    }
    try {
      final p = await ApiService.instance.getMyProfile();
      if (mounted) {
        setState(() {
          _profile = p;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'MH';
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  void _showEditProfileSheet() {
    final nameCtrl = TextEditingController(
      text: _profile?.fullName ?? ApiService.instance.currentUser.value?.fullName ?? '',
    );
    final prodiCtrl = TextEditingController(
      text: _profile?.programStudi ?? 'D3 Teknik Informatika PSDKU Madiun UNS',
    );
    final angkatanCtrl = TextEditingController(
      text: (_profile?.angkatan ?? 2025).toString(),
    );
    bool saving = false;
    String? errText;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final media = MediaQuery.of(context);
          return Padding(
            padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
            child: Container(
              padding: EdgeInsets.fromLTRB(22, 14, 22, media.padding.bottom + 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.borderInput,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(LucideIcons.userCheck, size: 19, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Edit Profil Mahasiswa',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textHeadingLight,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetCtx),
                          icon: const Icon(LucideIcons.x, size: 18, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                    if (errText != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        errText!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      'Nama Lengkap',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(LucideIcons.user, size: 16),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Program Studi',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    TextField(
                      controller: prodiCtrl,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(LucideIcons.graduationCap, size: 16),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Angkatan',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    TextField(
                      controller: angkatanCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(LucideIcons.calendar, size: 16),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: saving
                            ? null
                            : () async {
                                if (nameCtrl.text.trim().isEmpty) {
                                  setSheetState(() => errText = 'Nama lengkap wajib diisi.');
                                  return;
                                }
                                setSheetState(() {
                                  saving = true;
                                  errText = null;
                                });
                                final messenger = ScaffoldMessenger.of(this.context);
                                try {
                                  final updated = await ApiService.instance.updateMyProfile(
                                    fullName: nameCtrl.text.trim(),
                                    programStudi: prodiCtrl.text.trim(),
                                    angkatan: int.tryParse(angkatanCtrl.text.trim()),
                                  );
                                  if (mounted) {
                                    setState(() => _profile = updated);
                                  }
                                  if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Profil berhasil diperbarui.',
                                        style: GoogleFonts.plusJakartaSans(fontSize: 12),
                                      ),
                                      backgroundColor: AppColors.primarySolid,
                                      behavior: SnackBarBehavior.floating,
                                      margin: const EdgeInsets.only(
                                        bottom: 96,
                                        left: 16,
                                        right: 16,
                                      ),
                                    ),
                                  );
                                } catch (e) {
                                  setSheetState(() {
                                    saving = false;
                                    errText = e.toString();
                                  });
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: AppColors.primarySolid,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        ),
                        child: saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                'Simpan Perubahan',
                                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Keluar dari Akun?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textHeadingLight,
          ),
        ),
        content: Text(
          'Sesi login tersimpan pada perangkat ini akan dihapus dan Anda perlu masuk kembali.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: AppColors.textBodyLight,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Batal',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(dialogContext);
              await ApiService.instance.logout();
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
              }
            },
            child: Text(
              'Ya, Keluar',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final user = ApiService.instance.currentUser.value;
    final name = _profile?.fullName ?? user?.fullName ?? 'Mahasiswa';
    final nim = _profile?.nim ?? user?.nim ?? '-';
    final email = user?.email ?? '-';
    final prodi = _profile?.programStudi ?? 'D3 Teknik Informatika PSDKU Madiun UNS';
    final angkatan = _profile?.angkatan;
    final githubUser = _profile?.githubUsername ?? user?.githubUsername ?? '-';
    final radarMap = _profile?.extractedSkills?.radarCompetencies ?? {};
    final techSkills = _profile?.extractedSkills?.technicalSkills ?? [];

    return RefreshIndicator(
      onRefresh: _loadProfile,
      color: AppColors.primary,
      child: Container(
        color: AppColors.canvasLight,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            // Dark Purple Header
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 24),
                decoration: const BoxDecoration(
                  gradient: AppColors.headerPurpleGradient,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 66,
                      height: 66,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [AppColors.accentLimeGlow, AppColors.primary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      padding: const EdgeInsets.all(3),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryDarkDeep,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _getInitials(name),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'NIM: $nim • @$githubUser',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentLimeGlow,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            angkatan != null ? '$prodi ($angkatan)' : prodi,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              color: const Color(0xFFE2D9F3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Curved Canvas Body
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.primaryHeader,
                child: ClipPath(
                  clipper: WhiteSheetCurveClipper(curveDepth: 20),
                  child: Container(
                    color: AppColors.canvasLight,
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 112),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 14),
                            child: LinearProgressIndicator(
                              color: AppColors.primary,
                              backgroundColor: AppColors.primaryLight,
                            ),
                          ),

                        // Identity Summary Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Informasi Akun Mahasiswa',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textHeadingLight,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                                    decoration: BoxDecoration(
                                      color: AppColors.accentLimeLight,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Sesi Persisten Aktif',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.accentLimeDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Email: $email',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: AppColors.textBodyLight,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Status Sintesis AI: ${_profile?.processingStatus ?? 'pending'}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryHeader,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Technical Skills from AI Synthesis
                        if (techSkills.isNotEmpty) ...[
                          Text(
                            'Keahlian Terverifikasi GitHub',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textHeadingLight,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: techSkills.map((sk) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: AppColors.borderLight),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.accentLime,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${sk.name} (${sk.level.round()}%)',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textHeadingLight,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // 5-D Scores Bar Summary
                        if (radarMap.isNotEmpty) ...[
                          Text(
                            'Skor Kompetensi 5-Dimensi',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textHeadingLight,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Column(
                              children: radarMap.entries.map((e) {
                                final pct = e.value.clamp(0.0, 100.0);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            e.key.replaceAll('_', ' '),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textHeadingLight,
                                            ),
                                          ),
                                          Text(
                                            '${pct.round()}%',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.primaryHeader,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(999),
                                        child: LinearProgressIndicator(
                                          value: pct / 100.0,
                                          minHeight: 6,
                                          backgroundColor: AppColors.bgLightSubtle,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            pct >= 88 ? AppColors.accentLime : AppColors.primaryHeader,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Settings Menu
                        Text(
                          'Pengaturan & Akun',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textHeadingLight,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Column(
                            children: [
                              _buildMenuRow(
                                icon: LucideIcons.edit3,
                                title: 'Edit Profil Mahasiswa',
                                subtitle: 'Ubah nama lengkap, program studi, atau angkatan',
                                onTap: _showEditProfileSheet,
                              ),
                              const Divider(height: 1, color: AppColors.borderLight),
                              _buildMenuRow(
                                icon: LucideIcons.gitBranch,
                                title: 'Sinkronisasi Portofolio GitHub',
                                subtitle: 'Kelola tautan @$githubUser (1 Akun = 1 GitHub)',
                                onTap: widget.onNavigateGithub,
                              ),
                              const Divider(height: 1, color: AppColors.borderLight),
                              _buildMenuRow(
                                icon: LucideIcons.bell,
                                title: 'Riwayat Notifikasi Real-Time',
                                subtitle: 'Lihat rekomendasi lowongan & status sinkronisasi',
                                onTap: () => showNotificationsSheet(context),
                              ),
                              const Divider(height: 1, color: AppColors.borderLight),
                              ValueListenableBuilder<String>(
                                valueListenable: ApiService.instance.baseUrl,
                                builder: (context, url, _) => _buildMenuRow(
                                  icon: LucideIcons.server,
                                  title: 'Pengaturan Server Backend',
                                  subtitle: url,
                                  onTap: () => showServerConfigSheet(context),
                                ),
                              ),
                              const Divider(height: 1, color: AppColors.borderLight),
                              _buildMenuRow(
                                icon: LucideIcons.logOut,
                                title: 'Keluar dari Akun',
                                subtitle: 'Hapus sesi login tersimpan di perangkat ini',
                                iconColor: AppColors.error,
                                iconBg: const Color(0xFFFEF2F2),
                                textColor: const Color(0xFFB91C1C),
                                onTap: _showLogoutDialog,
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
    );
  }

  Widget _buildMenuRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Color? iconBg,
    Color? textColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBg ?? AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 16, color: iconColor ?? AppColors.primaryDark),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: textColor ?? AppColors.textHeadingLight,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
