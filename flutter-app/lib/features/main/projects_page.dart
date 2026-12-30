import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/models/student_models.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/job_utils.dart';
import '../../core/widgets/curved_header_clipper.dart';
import '../../core/widgets/job_detail_sheet.dart';
import '../../core/widgets/job_vacancy_card.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  final _searchController = TextEditingController();

  String _selectedPlatform = 'semua';
  String _selectedJobType = 'semua';
  bool _sortByMatch = true;

  List<JobVacancy> _jobs = [];
  bool _isLoading = true;
  bool _isSyncingLive = false;
  String? _errorMessage;

  static const List<Map<String, String>> _platformFilters = [
    {'value': 'semua', 'label': 'Semua Platform'},
    {'value': 'linkedin', 'label': 'LinkedIn'},
    {'value': 'freelancer', 'label': 'Freelancer.com'},
    {'value': 'kalibrr', 'label': 'Kalibrr'},
    {'value': 'remotive', 'label': 'Remotive'},
  ];

  static const List<Map<String, String>> _typeFilters = [
    {'value': 'semua', 'label': 'Semua Tipe'},
    {'value': 'freelance', 'label': 'Freelance'},
    {'value': 'part_time', 'label': 'Part-Time'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchJobs();
    ApiService.instance.bookmarkSyncVersion.addListener(_onBookmarkSync);
  }

  @override
  void dispose() {
    ApiService.instance.bookmarkSyncVersion.removeListener(_onBookmarkSync);
    _searchController.dispose();
    super.dispose();
  }

  void _onBookmarkSync() {
    _fetchJobs(silent: true);
  }

  Future<void> _fetchJobs({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final list = await ApiService.instance.getJobs(
        platform: _selectedPlatform,
        jobType: _selectedJobType,
      );
      if (mounted) {
        setState(() {
          _jobs = list;
          _isLoading = false;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Future<void> _refreshLiveJobs() async {
    if (_isSyncingLive) return;
    setState(() {
      _isSyncingLive = true;
      _errorMessage = null;
    });

    try {
      final msg = await ApiService.instance.refreshLiveJobs();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg, style: GoogleFonts.plusJakartaSans(fontSize: 12)),
            backgroundColor: AppColors.primarySolid,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 96, left: 16, right: 16),
          ),
        );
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
    } finally {
      await _fetchJobs();
      if (mounted) {
        setState(() => _isSyncingLive = false);
      }
    }
  }

  Future<void> _toggleBookmark(JobVacancy job) async {
    final targetState = !job.isBookmarked;
    setState(() {
      _jobs = _jobs
          .map((j) => j.id == job.id ? j.copyWith(isBookmarked: targetState) : j)
          .toList();
    });

    try {
      if (job.isBookmarked) {
        await ApiService.instance.removeBookmark(job.id);
      } else {
        await ApiService.instance.bookmarkJob(job.id);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _jobs = _jobs
              .map((j) => j.id == job.id ? j.copyWith(isBookmarked: job.isBookmarked) : j)
              .toList();
        });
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

  List<JobVacancy> get _visibleJobs {
    final q = _searchController.text.trim().toLowerCase();
    final filtered = _jobs.where((j) {
      if (q.isEmpty) return true;
      return j.title.toLowerCase().contains(q) ||
          (j.companyOrClient ?? '').toLowerCase().contains(q) ||
          j.description.toLowerCase().contains(q);
    }).toList();

    if (_sortByMatch) {
      filtered.sort((a, b) => (b.similarityScore ?? -1).compareTo(a.similarityScore ?? -1));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final visible = _visibleJobs;

    return RefreshIndicator(
      onRefresh: _fetchJobs,
      color: AppColors.primary,
      child: Container(
        color: AppColors.canvasLight,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20, topPadding + 16, 16, 20),
                decoration: const BoxDecoration(
                  gradient: AppColors.headerPurpleGradient,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Eksplorasi Lowongan',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'LinkedIn, Freelancer.com, Kalibrr & Remotive',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFFE2D9F3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isSyncingLive ? null : _refreshLiveJobs,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentLime,
                        foregroundColor: const Color(0xFF0F172A),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      icon: _isSyncingLive
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF0F172A),
                              ),
                            )
                          : const Icon(LucideIcons.refreshCw, size: 14),
                      label: Text(
                        _isSyncingLive ? 'Sync...' : 'Tarik Live',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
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
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 112),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search Input
                        TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            color: AppColors.textHeadingLight,
                          ),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(LucideIcons.search, size: 17, color: AppColors.textMuted),
                            hintText: 'Cari posisi, teknologi, atau perusahaan...',
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(LucideIcons.x, size: 16, color: AppColors.textMuted),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Platform Chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _platformFilters.map((f) {
                              final isSelected = _selectedPlatform == f['value'];
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() => _selectedPlatform = f['value']!);
                                    _fetchJobs();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected ? AppColors.primarySolid : Colors.white,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: isSelected ? AppColors.accentLime : AppColors.borderLight,
                                      ),
                                    ),
                                    child: Text(
                                      f['label']!,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                        color: isSelected ? Colors.white : AppColors.textBodyLight,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Job Type Chips + Sort
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ..._typeFilters.map((t) {
                                final isSelected = _selectedJobType == t['value'];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() => _selectedJobType = t['value']!);
                                      _fetchJobs();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6.5),
                                      decoration: BoxDecoration(
                                        color: isSelected ? AppColors.primaryLight : Colors.white,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: isSelected ? AppColors.primary : AppColors.borderLight,
                                        ),
                                      ),
                                      child: Text(
                                        t['label']!,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected ? AppColors.primaryDark : AppColors.textBodyLight,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              GestureDetector(
                                onTap: () => setState(() => _sortByMatch = !_sortByMatch),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6.5),
                                  decoration: BoxDecoration(
                                    color: _sortByMatch ? AppColors.accentLimeLight : Colors.white,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: _sortByMatch ? AppColors.accentLime : AppColors.borderLight,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        LucideIcons.sparkles,
                                        size: 12,
                                        color: _sortByMatch ? AppColors.accentLimeDark : AppColors.textMuted,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _sortByMatch ? 'Urut: Match Tertinggi' : 'Urut: Terbaru',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: _sortByMatch ? AppColors.accentLimeDark : AppColors.textBodyLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        if (_errorMessage != null)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              _errorMessage!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: const Color(0xFFB91C1C),
                              ),
                            ),
                          ),

                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: CircularProgressIndicator(color: AppColors.primary),
                            ),
                          )
                        else ...[
                          Text(
                            'Menampilkan ${visible.length} Lowongan Tersedia',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (visible.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: AppColors.borderLight),
                              ),
                              child: Column(
                                children: [
                                  const Icon(LucideIcons.briefcase, size: 34, color: AppColors.textMuted),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Tidak ada lowongan yang sesuai filter.',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textHeadingLight,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Coba ubah filter platform atau tekan Tarik Live.',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ...visible.map((job) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: JobVacancyCard(
                                  job: job,
                                  onTap: () => showJobDetailSheet(
                                    context: context,
                                    job: job,
                                    onBookmarkChanged: (isBm) {
                                      setState(() {
                                        _jobs = _jobs
                                            .map((j) =>
                                                j.id == job.id ? j.copyWith(isBookmarked: isBm) : j)
                                            .toList();
                                      });
                                    },
                                  ),
                                  onToggleBookmark: () => _toggleBookmark(job),
                                  onApply: () => JobUtils.openExternalUrl(context, job.externalUrl),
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
