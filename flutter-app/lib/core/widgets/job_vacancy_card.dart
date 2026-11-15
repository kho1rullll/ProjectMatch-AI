import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/student_models.dart';
import '../theme/app_colors.dart';
import '../utils/job_utils.dart';

class JobVacancyCard extends StatelessWidget {
  final JobVacancy job;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;
  final VoidCallback onApply;
  final bool useTrashForBookmark;

  const JobVacancyCard({
    super.key,
    required this.job,
    required this.onTap,
    required this.onToggleBookmark,
    required this.onApply,
    this.useTrashForBookmark = false,
  });

  @override
  Widget build(BuildContext context) {
    final platformName = JobUtils.getPlatformDisplayName(job.platformSource);
    final matchPct = job.matchPercentage;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badges row
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: JobUtils.getPlatformBgColor(job.platformSource),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            platformName.toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: JobUtils.getPlatformTextColor(job.platformSource),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: AppColors.bgLightSubtle,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            JobUtils.formatJobType(job.jobType),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textBodyLight,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (matchPct != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: AppColors.accentLimeLight,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.accentLime.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.sparkles,
                              size: 11,
                              color: AppColors.accentLimeDark,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '$matchPct% Match',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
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
              const SizedBox(height: 10),

              // Title
              Text(
                job.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textHeadingLight,
                  height: 1.28,
                ),
              ),
              if (job.companyOrClient != null && job.companyOrClient!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(LucideIcons.building2, size: 12.5, color: AppColors.textMuted),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        job.companyOrClient!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Text(
                job.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color: AppColors.textBodyLight,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.borderLight),
              const SizedBox(height: 10),

              // Footer actions
              Row(
                children: [
                  Expanded(
                    child: Text(
                      job.budgetOrSalary ?? 'Kompetitif',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textHeadingLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onToggleBookmark,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: useTrashForBookmark
                            ? const Color(0xFFFEF2F2)
                            : (job.isBookmarked
                                ? const Color(0xFFFEF3C7)
                                : AppColors.canvasLight),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: useTrashForBookmark
                              ? AppColors.error.withValues(alpha: 0.35)
                              : (job.isBookmarked
                                  ? const Color(0xFFF59E0B)
                                  : AppColors.borderLight),
                        ),
                      ),
                      child: Icon(
                        useTrashForBookmark ? LucideIcons.trash2 : LucideIcons.bookmark,
                        size: 15,
                        color: useTrashForBookmark
                            ? AppColors.error
                            : (job.isBookmarked
                                ? const Color(0xFFB45309)
                                : AppColors.textMuted),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: onApply,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: AppColors.primarySolid,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    ),
                    icon: const Icon(LucideIcons.externalLink, size: 13),
                    label: Text(
                      'Lamar',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

