import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/models/student_models.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/job_utils.dart';
import '../../core/widgets/competency_radar_chart.dart';
import '../../core/widgets/curved_header_clipper.dart';
import '../../core/widgets/job_detail_sheet.dart';
import '../../core/widgets/job_vacancy_card.dart';
import '../../core/widgets/notifications_sheet.dart';
import '../../core/widgets/server_config_sheet.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onNavigateJobs;
  final VoidCallback onNavigateGithub;

  const HomePage({
    super.key,
    required this.onNavigateJobs,
    required this.onNavigateGithub,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  StudentProfile? _profile;
  List<RecommendationItem> _recommendations = [];
  int _totalOpenJobs = 0;
  bool _loading = true;
  String? _error;
  StreamSubscription<AppNotification>? _wsSub;

  @override
  void initState() {
    super.initState();
    _loadData();
    ApiService.instance.bookmarkSyncVersion.addListener(_onExternalSync);
    ApiService.instance.profileSyncVersion.addListener(_onExternalSync);
    _wsSub = ApiService.instance.liveNotifications.listen((notif) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            notif.title,
            style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.primarySolid,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 96, left: 16, right: 16),
        ),
      );
      _loadData(silent: true);
    });
  }

  @override
  void dispose() {
    ApiService.instance.bookmarkSyncVersion.removeListener(_onExternalSync);
    ApiService.instance.profileSyncVersion.removeListener(_onExternalSync);
    _wsSub?.cancel();
    super.dispose();
  }

  void _onExternalSync() {
    _loadData(silent: true);
  }

  Future<void> _loadData({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final results = await Future.wait<dynamic>([
        ApiService.instance.getMyProfile(),
        ApiService.instance.getMyRecommendations().catchError((_) => <RecommendationItem>[]),
        ApiService.instance.getJobs().catchError((_) => <JobVacancy>[]),
        ApiService.instance.getNotifications().catchError((_) => <AppNotification>[]),
      ]);

      final profile = results[0] as StudentProfile;
      final recs = results[1] as List<RecommendationItem>;
      final jobs = results[2] as List<JobVacancy>;

      if (mounted) {
        setState(() {
          _profile = profile;
          _recommendations = recs;
          _totalOpenJobs = jobs.length;
          _loading = false;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _toggleBookmark(JobVacancy job) async {
    try {
      if (job.isBookmarked) {
        await ApiService.instance.removeBookmark(job.id);
      } else {
        await ApiService.instance.bookmarkJob(job.id);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(), style: GoogleFonts.plusJakartaSans(fontSize: 12)),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 96, left: 16, right: 16),
          ),
        );
      }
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

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final cachedUser = ApiService.instance.currentUser.value;
    final studentName = _profile?.fullName ?? cachedUser?.fullName ?? 'Mahasiswa';
    final nim = _profile?.nim ?? cachedUser?.nim ?? '-';
    final githubUser = _profile?.githubUsername ?? cachedUser?.githubUsername ?? '-';
    final reposCount = _profile?.githubData?.totalRepositories ?? 0;
    final topMatchPct = _recommendations.isNotEmpty ? _recommendations.first.matchPercentage : null;

    return RefreshIndicator(
      onRefresh: () => _loadData(),
      color: AppColors.primary,
      child: Container(
        color: AppColors.canvasLight,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            // Dark Purple Header
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 22),
                decoration: const BoxDecoration(
                  gradient: AppColors.headerPurpleGradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryDarkDeep,
                            border: Border.all(
                              color: AppColors.accentLimeGlow,
                              width: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _getInitials(studentName),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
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
                                'Halo, $studentName',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: AppColors.accentLimeGlow,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'NIM: $nim • @$githubUser',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFFE2D9F3),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Notification Bell with Live Unread Badge
                        ValueListenableBuilder<int>(
                          valueListenable: ApiService.instance.unreadNotificationCount,
                          builder: (context, unreadCount, _) {
                            return Material(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => showNotificationsSheet(context),
                                child: SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      const Icon(LucideIcons.bell, size: 19, color: Colors.white),
                                      if (unreadCount > 0)
                                        Positioned(
                                          top: 7,
                                          right: 7,
                                          child: Container(
                                            padding: const EdgeInsets.all(3.5),
                                            decoration: const BoxDecoration(
                                              color: AppColors.accentLimeGlow,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Text(
                                              unreadCount > 9 ? '9+' : '$unreadCount',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.w900,
                                                color: const Color(0xFF0F172A),
                                              ),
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
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 3 Real Stat Chips
                    Row(
                      children: [
                        Expanded(
                          child: _buildHeaderStatChip(
                            icon: LucideIcons.gitBranch,
                            value: _profile?.githubData != null ? '$reposCount Repos' : 'Belum Sync',
                            label: 'GitHub',
                            accent: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildHeaderStatChip(
                            icon: LucideIcons.sparkles,
                            value: topMatchPct != null ? '$topMatchPct%' : '-',
                            label: 'Top Match',
                            accent: AppColors.accentLimeGlow,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildHeaderStatChip(
                            icon: LucideIcons.briefcase,
                            value: '$_totalOpenJobs',
                            label: 'Lowongan',
                            accent: const Color(0xFFD2BBFF),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Curved Body Content
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.primaryHeader,
                child: ClipPath(
                  clipper: WhiteSheetCurveClipper(curveDepth: 22),
                  child: Container(
                    color: AppColors.canvasLight,
                    padding: const EdgeInsets.fromLTRB(20, 30, 20, 112),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_error != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.error.withValues(alpha: 0.35)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _error!,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFB91C1C),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    TextButton(
                                      onPressed: _loadData,
                                      child: const Text('Coba Lagi'),
                                    ),
                                    TextButton(
                                      onPressed: () => showServerConfigSheet(context),
                                      child: const Text('Atur Server URL'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],

                        if (_loading)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 16),
                            child: LinearProgressIndicator(
                              color: AppColors.primary,
                              backgroundColor: AppColors.primaryLight,
                            ),
                          ),

                        // Quick Navigation Banner (mirrors StudentOverviewView CTA)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.bgDarkNavy,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryDark.withValues(alpha: 0.14),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(LucideIcons.sparkles,
                                        size: 12, color: AppColors.accentLimeGlow),
                                    const SizedBox(width: 5),
                                    Text(
                                      'AI Semantic Career Matching',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accentLimeGlow,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _profile?.extractedSkills?.headline.isNotEmpty == true
                                    ? _profile!.extractedSkills!.headline
                                    : 'Keahlian coding disintesis otomatis dari repositori GitHub publik Anda.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: widget.onNavigateGithub,
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 11),
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                      ),
                                      icon: const Icon(LucideIcons.gitBranch, size: 14),
                                      label: Text(
                                        'Kelola GitHub',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: widget.onNavigateJobs,
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 11),
                                        foregroundColor: Colors.white,
                                        side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                      ),
                                      icon: const Icon(LucideIcons.briefcase, size: 14),
                                      label: Text(
                                        'Lowongan',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Interactive 5D Radar Chart + Drill Down
                        CompetencyRadarChartWidget(
                          studentData: _profile?.extractedSkills?.radarCompetencies,
                        ),

                        const SizedBox(height: 24),

                        // Top AI Recommendations Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Rekomendasi Lowongan Tertinggi',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textHeadingLight,
                                    ),
                                  ),
                                  Text(
                                    'Berdasarkan cosine similarity portofolio GitHub Anda',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onNavigateJobs,
                              child: Text(
                                'Semua →',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryHeader,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        if (!_loading && _recommendations.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Column(
                              children: [
                                const Icon(LucideIcons.briefcase, size: 32, color: AppColors.textMuted),
                                const SizedBox(height: 10),
                                Text(
                                  'Belum Ada Rekomendasi Terhitung',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textHeadingLight,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Sinkronkan akun GitHub atau buka menu Lowongan untuk menghitung kecocokan AI.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: widget.onNavigateGithub,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primarySolid,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  child: Text(
                                    'Sinkronkan GitHub Sekarang',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ..._recommendations.take(4).map((rec) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: JobVacancyCard(
                                job: rec.job.copyWith(similarityScore: rec.similarityScore),
                                onTap: () => showJobDetailSheet(
                                  context: context,
                                  job: rec.job.copyWith(similarityScore: rec.similarityScore),
                                  onBookmarkChanged: (_) => _loadData(silent: true),
                                ),
                                onToggleBookmark: () => _toggleBookmark(rec.job),
                                onApply: () =>
                                    JobUtils.openExternalUrl(context, rec.job.externalUrl),
                              ),
                            );
                          }),

                        const SizedBox(height: 18),

                        // Alur Kerja Sistem
                        Text(
                          'Alur Kerja Sistem ProjectMatch',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textHeadingLight,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildStepCard(
                          step: '01',
                          title: 'Tautkan GitHub Publik (1 Akun = 1 GitHub)',
                          desc: 'Repositori publik & bahasa pemrograman diindeks ke vektor 384-dimensi.',
                          icon: LucideIcons.gitBranch,
                        ),
                        const SizedBox(height: 8),
                        _buildStepCard(
                          step: '02',
                          title: 'Sintesis Radar Kompetensi 5-Dimensi',
                          desc: 'LLM menganalisis kompetensi Anda untuk AI/ML, Frontend, Backend, DB & Arsitektur.',
                          icon: LucideIcons.sparkles,
                        ),
                        const SizedBox(height: 8),
                        _buildStepCard(
                          step: '03',
                          title: 'Matching Semantik & Lamar Langsung',
                          desc: 'Cocokkan profil dengan lowongan LinkedIn, Freelancer, Kalibrr & Remotive.',
                          icon: LucideIcons.checkCircle2,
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

  Widget _buildHeaderStatChip({
    required IconData icon,
    required String value,
    required String label,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryDarkDeep.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: accent),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 9,
                    color: const Color(0xFFD2BBFF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard({
    required String step,
    required String title,
    required String desc,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Text(
              step,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textHeadingLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Icon(icon, size: 15, color: AppColors.primaryHeader),
        ],
      ),
    );
  }
}
