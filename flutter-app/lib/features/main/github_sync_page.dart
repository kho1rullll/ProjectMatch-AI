import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/models/student_models.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/job_utils.dart';
import '../../core/widgets/curved_header_clipper.dart';

class GithubSyncPage extends StatefulWidget {
  const GithubSyncPage({super.key});

  @override
  State<GithubSyncPage> createState() => _GithubSyncPageState();
}

class _GithubSyncPageState extends State<GithubSyncPage> {
  final _usernameController = TextEditingController();
  StudentProfile? _profile;
  bool _isLoading = true;
  bool _isSyncing = false;
  String? _feedbackText;
  bool _feedbackIsError = false;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    ApiService.instance.profileSyncVersion.addListener(_onProfileSync);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    ApiService.instance.profileSyncVersion.removeListener(_onProfileSync);
    _usernameController.dispose();
    super.dispose();
  }

  void _onProfileSync() {
    _fetchProfile(silent: true);
  }

  Future<void> _fetchProfile({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final profile = await ApiService.instance.getMyProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _usernameController.text = profile.githubUsername;
        _isLoading = false;
      });
      if (profile.processingStatus == 'pending' || profile.processingStatus == 'processing') {
        _scheduleStatusPoll();
      } else {
        _pollTimer?.cancel();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _feedbackText = e.toString();
          _feedbackIsError = true;
        });
      }
    }
  }

  void _scheduleStatusPoll() {
    _pollTimer?.cancel();
    int attempts = 0;
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      attempts++;
      if (!mounted || attempts > 8) {
        timer.cancel();
        return;
      }
      await _fetchProfile(silent: true);
    });
  }

  Future<void> _triggerSync() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      setState(() {
        _feedbackText = 'Masukkan username GitHub terlebih dahulu.';
        _feedbackIsError = true;
      });
      return;
    }

    setState(() {
      _isSyncing = true;
      _feedbackText = null;
      _feedbackIsError = false;
    });

    try {
      final msg = await ApiService.instance.syncGitHub(githubUsername: username);
      if (!mounted) return;
      setState(() {
        _feedbackText = msg;
        _feedbackIsError = false;
      });
      _scheduleStatusPoll();
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) await _fetchProfile(silent: true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _feedbackText = e.toString();
          _feedbackIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;
    IconData icon;
    String label;

    switch (status) {
      case 'done':
        bg = AppColors.accentLimeLight;
        fg = AppColors.accentLimeDark;
        icon = LucideIcons.checkCircle2;
        label = 'Selesai Disintesis';
        break;
      case 'processing':
        bg = AppColors.primaryLight;
        fg = AppColors.primaryHeader;
        icon = LucideIcons.refreshCw;
        label = 'Sedang Diproses AI';
        break;
      case 'failed':
        bg = const Color(0xFFFEF2F2);
        fg = const Color(0xFFB91C1C);
        icon = LucideIcons.alertCircle;
        label = 'Gagal (Coba Lagi)';
        break;
      case 'pending':
      default:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        icon = LucideIcons.clock;
        label = 'Menunggu Sinkronisasi';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final hasBoundGithub = (_profile?.githubUsername ?? '').isNotEmpty;
    final status = _profile?.processingStatus ?? 'pending';
    final ghData = _profile?.githubData;
    final extracted = _profile?.extractedSkills;

    return RefreshIndicator(
      onRefresh: _fetchProfile,
      color: AppColors.primary,
      child: Container(
        color: AppColors.canvasLight,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 20),
                decoration: const BoxDecoration(
                  gradient: AppColors.headerPurpleGradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tautkan Akun GitHub',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Analisis repositori publik & sintesis kompetensi AI otomatis',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: const Color(0xFFE2D9F3),
                      ),
                    ),
                  ],
                ),
              ),
            ),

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
                            padding: EdgeInsets.only(bottom: 16),
                            child: LinearProgressIndicator(
                              color: AppColors.primary,
                              backgroundColor: AppColors.primaryLight,
                            ),
                          ),

                        // Sync Card
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                decoration: BoxDecoration(
                                  color: hasBoundGithub
                                      ? AppColors.primaryLight.withValues(alpha: 0.7)
                                      : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      hasBoundGithub ? LucideIcons.shieldCheck : LucideIcons.lock,
                                      size: 15,
                                      color: hasBoundGithub
                                          ? AppColors.primaryHeader
                                          : const Color(0xFFB45309),
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        hasBoundGithub
                                            ? 'Terikat Permanen: @${_profile!.githubUsername} (1 Akun = 1 GitHub)'
                                            : 'Belum Ditautkan: Akan dikunci permanen setelah sync',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: hasBoundGithub
                                              ? AppColors.primaryDark
                                              : const Color(0xFF92400E),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _usernameController,
                                readOnly: hasBoundGithub,
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: hasBoundGithub
                                      ? AppColors.textMuted
                                      : AppColors.textHeadingLight,
                                ),
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(LucideIcons.gitBranch,
                                      size: 16, color: AppColors.textMuted),
                                  suffixIcon: hasBoundGithub
                                      ? const Icon(LucideIcons.lock,
                                          size: 15, color: AppColors.textMuted)
                                      : null,
                                  hintText: 'username_github_anda',
                                  filled: true,
                                  fillColor: hasBoundGithub ? AppColors.bgLightSubtle : Colors.white,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _isSyncing ? null : _triggerSync,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    backgroundColor: AppColors.primarySolid,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  icon: _isSyncing
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(LucideIcons.refreshCw, size: 16),
                                  label: Text(
                                    _isSyncing
                                        ? 'Menyinkronkan...'
                                        : (hasBoundGithub
                                            ? 'Sinkronkan Ulang Portofolio'
                                            : 'Tautkan & Sinkronkan'),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              if (_feedbackText != null) ...[
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _feedbackIsError
                                        ? const Color(0xFFFEF2F2)
                                        : const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: _feedbackIsError
                                          ? AppColors.error.withValues(alpha: 0.4)
                                          : AppColors.success.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Text(
                                    _feedbackText!,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: _feedbackIsError
                                          ? const Color(0xFFB91C1C)
                                          : const Color(0xFF065F46),
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              const Divider(height: 1, color: AppColors.borderLight),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Status Pemrosesan AI:',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  _buildStatusBadge(status),
                                ],
                              ),
                            ],
                          ),
                        ),

                        if (ghData != null) ...[
                          const SizedBox(height: 18),

                          // Stats & Languages Breakdown
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(LucideIcons.code2, size: 17, color: AppColors.primary),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Statistik & Bahasa Pemrograman',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textHeadingLight,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: AppColors.canvasLight,
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(color: AppColors.borderLight),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              '${ghData.totalRepositories}',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w900,
                                                color: AppColors.textHeadingLight,
                                              ),
                                            ),
                                            Text(
                                              'Repositori Publik',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 11,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: AppColors.canvasLight,
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(color: AppColors.borderLight),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              '${ghData.totalCommits}+',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w900,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            Text(
                                              'Estimasi Commit',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 11,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (ghData.languagesBreakdown.isNotEmpty) ...[
                                  const SizedBox(height: 16),
                                  ...ghData.languagesBreakdown.entries.map((entry) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                entry.key,
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.textHeadingLight,
                                                ),
                                              ),
                                              Text(
                                                '${entry.value}%',
                                                style: GoogleFonts.jetBrainsMono(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(999),
                                            child: LinearProgressIndicator(
                                              value: (entry.value / 100).clamp(0.0, 1.0),
                                              minHeight: 7,
                                              backgroundColor: AppColors.bgLightSubtle,
                                              valueColor: const AlwaysStoppedAnimation<Color>(
                                                  AppColors.primary),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ],
                            ),
                          ),
                        ],

                        if (extracted != null) ...[
                          const SizedBox(height: 18),
                          // AI Career Synthesis Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.bgDarkNavy,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        color: AppColors.accentLimeGlow,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      'AI CAREER SYNTHESIS',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.5,
                                        color: AppColors.accentLimeGlow,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '"${extracted.headline}"',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.4,
                                  ),
                                ),
                                if (extracted.strengthsSummary.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    extracted.strengthsSummary,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: Colors.white70,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                                if (extracted.primaryDomains.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: extracted.primaryDomains.map((dom) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4.5),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(999),
                                          border: Border.all(
                                              color: Colors.white.withValues(alpha: 0.14)),
                                        ),
                                        child: Text(
                                          dom,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],

                        if (ghData != null && ghData.topRepositories.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Repositori Publik Teratas',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textHeadingLight,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => JobUtils.openExternalUrl(
                                  context,
                                  'https://github.com/${_profile?.githubUsername ?? ghData.username}',
                                ),
                                icon: const Icon(LucideIcons.externalLink, size: 13),
                                label: Text(
                                  'Buka GitHub',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...ghData.topRepositories.map((repo) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InkWell(
                                onTap: () => JobUtils.openExternalUrl(
                                  context,
                                  'https://github.com/${_profile?.githubUsername ?? ghData.username}/${repo.name}',
                                ),
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: AppColors.borderLight),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(LucideIcons.gitBranch,
                                              size: 14, color: AppColors.primary),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              repo.name,
                                              style: GoogleFonts.jetBrainsMono(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.textHeadingLight,
                                              ),
                                            ),
                                          ),
                                          const Icon(LucideIcons.star,
                                              size: 13, color: Color(0xFFF59E0B)),
                                          const SizedBox(width: 3),
                                          Text(
                                            '${repo.stars}',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryLight,
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              repo.language,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primaryDark,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        repo.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          color: AppColors.textBodyLight,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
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
}

