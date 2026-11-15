import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/student_models.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../utils/job_utils.dart';
import 'competency_radar_chart.dart';

Future<void> showJobDetailSheet({
  required BuildContext context,
  required JobVacancy job,
  ValueChanged<bool>? onBookmarkChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _JobDetailSheet(
      job: job,
      onBookmarkChanged: onBookmarkChanged,
    ),
  );
}

class _JobDetailSheet extends StatefulWidget {
  final JobVacancy job;
  final ValueChanged<bool>? onBookmarkChanged;

  const _JobDetailSheet({
    required this.job,
    this.onBookmarkChanged,
  });

  @override
  State<_JobDetailSheet> createState() => _JobDetailSheetState();
}

class _JobDetailSheetState extends State<_JobDetailSheet> {
  MatchDetail? _matchDetail;
  bool _loadingMatch = true;
  late bool _isBookmarked;
  bool _bookmarkBusy = false;

  @override
  void initState() {
    super.initState();
    _isBookmarked = widget.job.isBookmarked;
    _loadMatchDetail();
  }

  Future<void> _loadMatchDetail() async {
    try {
      final detail = await ApiService.instance.getMatchDetail(widget.job.id);
      if (mounted) {
        setState(() {
          _matchDetail = detail;
          _loadingMatch = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadingMatch = false);
      }
    }
  }

  Future<void> _toggleBookmark() async {
    if (_bookmarkBusy) return;
    setState(() => _bookmarkBusy = true);
    try {
      if (_isBookmarked) {
        await ApiService.instance.removeBookmark(widget.job.id);
        if (mounted) {
          setState(() => _isBookmarked = false);
          widget.onBookmarkChanged?.call(false);
        }
      } else {
        await ApiService.instance.bookmarkJob(widget.job.id);
        if (mounted) {
          setState(() => _isBookmarked = true);
          widget.onBookmarkChanged?.call(true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString(),
              style: GoogleFonts.plusJakartaSans(fontSize: 12),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _bookmarkBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final matchPct = _matchDetail?.matchPercentage ?? widget.job.matchPercentage;
    final platformName = JobUtils.getPlatformDisplayName(widget.job.platformSource);
    final requiredTags = widget.job.requiredSkillTags;

    return Container(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.90),
      decoration: const BoxDecoration(
        color: AppColors.canvasLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Drag Handle + Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 14, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              border: Border(bottom: BorderSide(color: AppColors.borderLight)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.borderInput,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: JobUtils.getPlatformBgColor(widget.job.platformSource),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              platformName.toUpperCase(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: JobUtils.getPlatformTextColor(widget.job.platformSource),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.bgLightSubtle,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              JobUtils.formatJobType(widget.job.jobType),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textBodyLight,
                              ),
                            ),
                          ),
                          if (matchPct != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.accentLimeLight,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.accentLime.withValues(alpha: 0.6)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(LucideIcons.sparkles, size: 12, color: AppColors.accentLimeDark),
                                  const SizedBox(width: 4),
                                  Text(
                                    'AI Match: $matchPct%',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.accentLimeDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(LucideIcons.x, size: 18, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.job.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textHeadingLight,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    if (widget.job.companyOrClient != null &&
                        widget.job.companyOrClient!.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(LucideIcons.building2, size: 13, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Text(
                            widget.job.companyOrClient!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textBodyLight,
                            ),
                          ),
                        ],
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.wallet, size: 13, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          widget.job.budgetOrSalary ?? 'Kompetitif',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accentLimeDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Scrollable Body
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_loadingMatch)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(
                        color: AppColors.primary,
                        backgroundColor: AppColors.primaryLight,
                      ),
                    ),

                  // Radar Overlay & Drill-Down (FR-07)
                  CompetencyRadarChartWidget(
                    comparisonTitle: 'Syarat Lowongan',
                    comparisonData: widget.job.radarRequirements,
                    scoreBreakdown: _matchDetail?.scoreBreakdown,
                    compact: true,
                  ),

                  const SizedBox(height: 16),

                  // AI Match Summary Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(LucideIcons.sparkles, size: 15, color: AppColors.primaryHeader),
                            const SizedBox(width: 6),
                            Text(
                              'RINGKASAN ANALISIS AI MATCH',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: AppColors.primaryHeader,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _matchDetail?.summaryReason ??
                              'Kesesuaian semantik dihitung otomatis dari repositori GitHub Anda terhadap spesifikasi lowongan ini.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: AppColors.primaryDarkDeep,
                            height: 1.5,
                          ),
                        ),
                        if (widget.job.estimatedDuration != null &&
                            widget.job.estimatedDuration!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Estimasi Durasi: ${widget.job.estimatedDuration}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textHeadingLight,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (requiredTags.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'KEAHLIAN DIBUTUHKAN',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: requiredTags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Text(
                            tag,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 16),
                  Text(
                    'DESKRIPSI LENGKAP LOWONGAN',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Text(
                      widget.job.description,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: AppColors.textBodyLight,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Bottom Action Bar
          Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, media.padding.bottom + 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.borderLight)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: OutlinedButton.icon(
                    onPressed: _bookmarkBusy ? null : _toggleBookmark,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: _isBookmarked ? const Color(0xFFFEF3C7) : Colors.white,
                      side: BorderSide(
                        color: _isBookmarked ? const Color(0xFFF59E0B) : AppColors.borderInput,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    ),
                    icon: Icon(
                      LucideIcons.bookmark,
                      size: 16,
                      color: _isBookmarked ? const Color(0xFFB45309) : AppColors.textBodyLight,
                    ),
                    label: Text(
                      _isBookmarked ? 'Tersimpan' : 'Bookmark',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _isBookmarked ? const Color(0xFFB45309) : AppColors.textHeadingLight,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: ElevatedButton.icon(
                    onPressed: () => JobUtils.openExternalUrl(context, widget.job.externalUrl),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: AppColors.primarySolid,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    ),
                    icon: const Icon(LucideIcons.externalLink, size: 16),
                    label: Text(
                      'Lamar di $platformName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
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
}

