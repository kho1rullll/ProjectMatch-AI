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

class BookmarksPage extends StatefulWidget {
  final VoidCallback onExploreJobs;

  const BookmarksPage({
    super.key,
    required this.onExploreJobs,
  });

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  List<JobVacancy> _bookmarks = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchBookmarks();
    ApiService.instance.bookmarkSyncVersion.addListener(_onBookmarkSync);
  }

  @override
  void dispose() {
    ApiService.instance.bookmarkSyncVersion.removeListener(_onBookmarkSync);
    super.dispose();
  }

  void _onBookmarkSync() {
    _fetchBookmarks(silent: true);
  }

  Future<void> _fetchBookmarks({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final list = await ApiService.instance.getMyBookmarks();
      if (mounted) {
        setState(() {
          _bookmarks = list;
          _isLoading = false;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _removeBookmark(JobVacancy job) async {
    setState(() {
      _bookmarks = _bookmarks.where((j) => j.id != job.id).toList();
    });
    try {
      await ApiService.instance.removeBookmark(job.id);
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
        _fetchBookmarks(silent: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return RefreshIndicator(
      onRefresh: _fetchBookmarks,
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
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lowongan Tersimpan',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Bookmark favorit untuk melamar ke platform asal',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFFE2D9F3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accentLimeLight,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${_bookmarks.length} Tersimpan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accentLimeDark,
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
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 112),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_error != null)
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
                              _error!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: const Color(0xFFB91C1C),
                              ),
                            ),
                          ),

                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 42),
                            child: Center(
                              child: CircularProgressIndicator(color: AppColors.primary),
                            ),
                          )
                        else if (_bookmarks.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Column(
                              children: [
                                const Icon(LucideIcons.bookmark, size: 38, color: AppColors.textMuted),
                                const SizedBox(height: 12),
                                Text(
                                  'Belum Ada Lowongan Disimpan',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textHeadingLight,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Jelajahi menu Lowongan dan ketuk ikon bookmark pada pekerjaan yang ingin Anda simpan.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: widget.onExploreJobs,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primarySolid,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  icon: const Icon(LucideIcons.search, size: 15),
                                  label: Text(
                                    'Cari Lowongan',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ..._bookmarks.map((job) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: JobVacancyCard(
                                job: job.copyWith(isBookmarked: true),
                                useTrashForBookmark: true,
                                onTap: () => showJobDetailSheet(
                                  context: context,
                                  job: job.copyWith(isBookmarked: true),
                                  onBookmarkChanged: (isBm) {
                                    if (!isBm) {
                                      setState(() {
                                        _bookmarks =
                                            _bookmarks.where((j) => j.id != job.id).toList();
                                      });
                                    }
                                  },
                                ),
                                onToggleBookmark: () => _removeBookmark(job),
                                onApply: () => JobUtils.openExternalUrl(context, job.externalUrl),
                              ),
                            );
                          }),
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

