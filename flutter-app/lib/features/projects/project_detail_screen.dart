import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/data/mock_projects_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';

/// Halaman Detail Proyek & AI Match Breakdown (`09`) lengkap dengan
/// Share Modal Bottom Sheet (`09B`) via [showAppBottomSheet].
class ProjectDetailScreen extends StatelessWidget {
  final MockProject project;
  final VoidCallback? onRequestConnectGithub;

  const ProjectDetailScreen({
    super.key,
    required this.project,
    this.onRequestConnectGithub,
  });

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
        MockProjectsController.instance,
      ]),
      builder: (context, _) {
        final session = AppSessionController.instance;
        final store = MockProjectsController.instance;
        final isGithubConnected = session.isGithubConnected;
        final isBookmarked = store.isBookmarked(project.id);
        final isApplied = store.isApplied(project.id);

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE HERO HEADER (Sesuai FigCraft 09)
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
                    Positioned(
                      left: -52,
                      bottom: -62,
                      child: IgnorePointer(
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Bar: Back | Detail Proyek | Share
                          Row(
                            children: [
                              _HeaderGlassCircleButton(
                                icon: LucideIcons.chevronLeft,
                                tooltip: 'Kembali',
                                onTap: () => Navigator.of(context).maybePop(),
                              ),
                              Expanded(
                                child: Text(
                                  'Detail Proyek',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              _HeaderGlassCircleButton(
                                icon: LucideIcons.share,
                                tooltip: 'Bagikan Proyek',
                                onTap: () => _showShareSheet(
                                  context,
                                  isGithubConnected: isGithubConnected,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            project.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                              height: 1.25,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${project.organization} • Tutup ${project.shortDeadline}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: const Color(0xFFDBEAFE),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // SCROLLABLE BODY
              // ===============================================================
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. AI MATCH BREAKDOWN CARD
                      _AiMatchBreakdownCard(
                        project: project,
                        isDark: isDark,
                        isGithubConnected: isGithubConnected,
                        onConnectGithub: () {
                          if (onRequestConnectGithub != null) {
                            Navigator.of(context).pop();
                            onRequestConnectGithub!();
                          } else {
                            session.setGithubConnected(true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'GitHub terhubung! Skor kecocokan AI kini aktif.',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      ),

                      const SizedBox(height: 14),

                      // 2. DESKRIPSI PROYEK
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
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
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Deskripsi Proyek',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: headingColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              project.fullDescription,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                height: 1.55,
                                color: bodyColor,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 3. KEBUTUHAN TECH STACK
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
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
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kebutuhan Tech Stack',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: headingColor,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: project.skills.map((skill) {
                                final isLearnable =
                                    project.learnableSkills.contains(skill) &&
                                        isGithubConnected;
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isLearnable
                                        ? (isDark
                                            ? const Color(0xFF2B200C)
                                            : const Color(0xFFFFFBEB))
                                        : (isDark
                                            ? AppColors.royalBlueSoftDark
                                            : AppColors.royalBlueSoft),
                                    borderRadius: BorderRadius.circular(999),
                                    border: isLearnable
                                        ? Border.all(
                                            color: isDark
                                                ? const Color(0xFF92400E)
                                                : const Color(0xFFFDE68A),
                                          )
                                        : null,
                                  ),
                                  child: Text(
                                    skill,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: isLearnable
                                          ? (isDark
                                              ? const Color(0xFFFBBF24)
                                              : const Color(0xFFB45309))
                                          : (isDark
                                              ? AppColors.royalBlueLight
                                              : AppColors.royalBlue),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 4. MENTOR & ANGGOTA TIM
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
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
                              offset: const Offset(0, 5),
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
                                    'Mentor & Anggota Tim',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: headingColor,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${project.quotaFilled}/${project.quotaTotal} terisi',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            // Mentor Row
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF1E3A8A),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    project.mentorInitials,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        project.mentorName,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: headingColor,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        project.mentorRole,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          color: mutedColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.royalBlueSoftDark
                                        : AppColors.royalBlueSoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Mentor',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppColors.royalBlueLight
                                          : AppColors.royalBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Divider(
                                height: 1,
                                color: borderColor,
                              ),
                            ),
                            // Team Members Row
                            Row(
                              children: [
                                _AvatarOverlapStack(
                                  initials: project.teamInitials,
                                  ringColor: cardBg,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${project.quotaFilled} anggota bergabung • ${project.openSlots} slot terbuka',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      color: bodyColor,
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
              ),

              // ===============================================================
              // STICKY BOTTOM ACTION BAR
              // ===============================================================
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  bottomPadding > 0 ? bottomPadding + 8 : 16,
                ),
                decoration: BoxDecoration(
                  color: cardBg,
                  border: Border(
                    top: BorderSide(color: borderColor, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    // Bookmark Button
                    Material(
                      color: isBookmarked
                          ? (isDark
                              ? AppColors.royalBlueSoftDark
                              : AppColors.royalBlueSoft)
                          : (isDark
                              ? AppColors.surfaceDarkElevated
                              : const Color(0xFFF1F5F9)),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () {
                          store.toggleBookmark(project.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                store.isBookmarked(project.id)
                                    ? 'Proyek disimpan ke daftar Simpan.'
                                    : 'Proyek dihapus dari daftar Simpan.',
                              ),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isBookmarked
                                  ? primaryBlue.withValues(alpha: 0.45)
                                  : borderColor,
                            ),
                          ),
                          child: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 21,
                            color: isBookmarked ? primaryBlue : bodyColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Primary CTA: Daftar Proyek ->
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            if (isApplied) return;
                            store.markApplied(project.id);
                            if (!AppConfig.useMockMode &&
                                project.shareUrl.startsWith('http')) {
                              final uri = Uri.tryParse(project.shareUrl);
                              if (uri != null) {
                                launchUrl(
                                  uri,
                                  mode: LaunchMode.externalApplication,
                                ).catchError((_) => false);
                              }
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Lamaran proyek "${project.title}" berhasil dikirim!',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isApplied
                                ? AppColors.success
                                : AppColors.royalBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isApplied
                                    ? 'Lamaran Terkirim'
                                    : 'Daftar Proyek',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                isApplied
                                    ? LucideIcons.check
                                    : LucideIcons.arrowRight,
                                size: 17,
                                color: Colors.white,
                              ),
                            ],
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
      },
    );
  }

  /// Menampilkan Share Bottom Sheet sesuai desain FigCraft `09B`.
  void _showShareSheet(
    BuildContext context, {
    required bool isGithubConnected,
  }) {
    final rootMessenger = ScaffoldMessenger.of(context);
    showAppBottomSheet<void>(
      context: context,
      showDragHandle: true,
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        final headingColor =
            isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
        final bodyColor =
            isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
        final mutedColor =
            isDark ? AppColors.textMutedDark : AppColors.textMuted;
        final borderColor =
            isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
        final previewBg =
            isDark ? const Color(0xFF121E36) : const Color(0xFFF1F7FF);
        final previewBorder =
            isDark ? const Color(0xFF1E3A8A) : const Color(0xFFBFDBFE);
        final urlBarBg = isDark
            ? AppColors.surfaceDarkElevated
            : const Color(0xFFF1F5F9);
        final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;

        void notifyShare(String channel) {
          Navigator.of(sheetContext).pop();
          rootMessenger.showSnackBar(
            SnackBar(
              content: Text('Membagikan "${project.title}" ke $channel...'),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }

        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Bagikan Proyek + Close X
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Bagikan Proyek',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: headingColor,
                      ),
                    ),
                  ),
                  Material(
                    color: isDark
                        ? AppColors.surfaceDarkElevated
                        : const Color(0xFFF1F5F9),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => Navigator.of(sheetContext).pop(),
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 34,
                        height: 34,
                        child: Icon(
                          LucideIcons.x,
                          size: 17,
                          color: bodyColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Mini Project Preview Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: previewBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: previewBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: AppColors.royalBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LucideIcons.activity,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: headingColor,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            project.organization,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isGithubConnected
                            ? (isDark
                                ? const Color(0xFF064E3B)
                                : const Color(0xFFECFDF5))
                            : (isDark
                                ? AppColors.royalBlueSoftDark
                                : AppColors.royalBlueSoft),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isGithubConnected
                              ? (isDark
                                  ? const Color(0xFF059669)
                                  : const Color(0xFFA7F3D0))
                              : previewBorder,
                        ),
                      ),
                      child: Text(
                        isGithubConnected
                            ? '${project.matchScore}% Cocok'
                            : project.nonGithubBadge,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isGithubConnected
                              ? (isDark
                                  ? const Color(0xFF6EE7B7)
                                  : const Color(0xFF047857))
                              : (isDark
                                  ? AppColors.royalBlueLight
                                  : AppColors.royalBlue),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Copy Link Pill Bar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
                decoration: BoxDecoration(
                  color: urlBarBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        project.shareUrl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: bodyColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        final fullLink = project.shareUrl.startsWith('http')
                            ? project.shareUrl
                            : 'https://${project.shareUrl}';
                        Clipboard.setData(
                          ClipboardData(text: fullLink),
                        ).catchError((_) {});
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                        rootMessenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Tautan ${project.shareUrl} berhasil disalin!',
                            ),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: const Icon(LucideIcons.copy, size: 14),
                      label: const Text('Salin'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.royalBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        minimumSize: const Size(0, 36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                        textStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Bagikan ke (Row of 5 Share Apps)
              Text(
                'Bagikan ke',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: headingColor,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ShareAppIconItem(
                      label: 'WhatsApp',
                      bgColor: const Color(0xFF22C55E),
                      child: const Icon(
                        LucideIcons.messageCircle,
                        size: 21,
                        color: Colors.white,
                      ),
                      onTap: () => notifyShare('WhatsApp'),
                    ),
                  ),
                  Expanded(
                    child: _ShareAppIconItem(
                      label: 'Telegram',
                      bgColor: const Color(0xFF26A5E4),
                      child: const Icon(
                        LucideIcons.send,
                        size: 19,
                        color: Colors.white,
                      ),
                      onTap: () => notifyShare('Telegram'),
                    ),
                  ),
                  Expanded(
                    child: _ShareAppIconItem(
                      label: 'LinkedIn',
                      bgColor: const Color(0xFF0A66C2),
                      child: Text(
                        'in',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      onTap: () => notifyShare('LinkedIn'),
                    ),
                  ),
                  Expanded(
                    child: _ShareAppIconItem(
                      label: 'Email',
                      bgColor: const Color(0xFF334155),
                      child: const Icon(
                        LucideIcons.mail,
                        size: 19,
                        color: Colors.white,
                      ),
                      onTap: () => notifyShare('Email'),
                    ),
                  ),
                  Expanded(
                    child: _ShareAppIconItem(
                      label: 'Lainnya',
                      bgColor: isDark
                          ? AppColors.surfaceDarkElevated
                          : const Color(0xFFF1F5F9),
                      borderColor: borderColor,
                      child: Icon(
                        LucideIcons.ellipsis,
                        size: 19,
                        color: bodyColor,
                      ),
                      onTap: () => notifyShare('aplikasi lainnya'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Aksi Cepat
              Text(
                'Aksi Cepat',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: headingColor,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _QuickActionRow(
                      icon: LucideIcons.send,
                      title: 'Kirim ke Rekan Tim ProjectMatch',
                      isDark: isDark,
                      onTap: () => notifyShare('Rekan Tim ProjectMatch'),
                    ),
                    Divider(height: 1, color: borderColor),
                    _QuickActionRow(
                      icon: LucideIcons.qrCode,
                      title: 'Tampilkan QR Code Proyek',
                      isDark: isDark,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _showQrPreviewDialog(context);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showQrPreviewDialog(BuildContext context) {
    showAppDialog<void>(
      context: context,
      builder: (dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
        final headingColor =
            isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
        final mutedColor =
            isDark ? AppColors.textMutedDark : AppColors.textMuted;

        return Material(
          color: Colors.transparent,
          child: Container(
            width: 310,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color:
                    isDark ? AppColors.borderDark : AppColors.borderLightSubtle,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'QR Code Proyek',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  project.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: mutedColor,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 156,
                  height: 156,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderLightSubtle),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.qrCode,
                    size: 108,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  project.shareUrl,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.royalBlueLight
                        : AppColors.royalBlue,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AiMatchBreakdownCard extends StatelessWidget {
  final MockProject project;
  final bool isDark;
  final bool isGithubConnected;
  final VoidCallback onConnectGithub;

  const _AiMatchBreakdownCard({
    required this.project,
    required this.isDark,
    required this.isGithubConnected,
    required this.onConnectGithub,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF121E36) : const Color(0xFFF1F7FF);
    final border = isDark ? const Color(0xFF1E3A8A) : const Color(0xFFBFDBFE);
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    if (!isGithubConnected) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF281F0C) : const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isDark ? const Color(0xFF78350F) : const Color(0xFFFDE68A),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF451A03)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.gitBranch,
                    size: 18,
                    color: isDark
                        ? const Color(0xFFFBBF24)
                        : const Color(0xFFD97706),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Match Breakdown Belum Aktif',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: headingColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Hubungkan akun GitHub untuk melihat kecocokan skill otomatis.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ElevatedButton.icon(
                onPressed: onConnectGithub,
                icon: const Icon(LucideIcons.gitBranch, size: 15),
                label: const Text('Hubungkan GitHub'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.royalBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  textStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          // Top Row: Score Ring + Title + Badge
          Row(
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: CustomPaint(
                  painter: _MatchRingPainter(
                    progress: project.matchScore / 100.0,
                    trackColor: isDark
                        ? Colors.white.withValues(alpha: 0.10)
                        : const Color(0xFFDBEAFE),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${project.matchScore}%',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.royalBlueLight
                                : AppColors.royalBlue,
                            height: 1.05,
                          ),
                        ),
                        Text(
                          'Cocok',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                            color: mutedColor,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Match Breakdown',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: headingColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Dihitung dari repo GitHub & profil skill',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: mutedColor,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF064E3B)
                      : const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF059669)
                        : const Color(0xFFA7F3D0),
                  ),
                ),
                child: Text(
                  project.matchLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFF047857),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(
              height: 1,
              color: border.withValues(alpha: 0.75),
            ),
          ),

          // Skill Breakdown 2-column Row
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: Matched Skills
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Skill Cocok (${project.matchedSkills.length}/${project.skills.length})',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? const Color(0xFF6EE7B7)
                                    : const Color(0xFF047857),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: project.matchedSkills.map((skill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF064E3B)
                                      .withValues(alpha: 0.55)
                                  : const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF059669)
                                    : const Color(0xFFA7F3D0),
                              ),
                            ),
                            child: Text(
                              skill,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? const Color(0xFF6EE7B7)
                                    : const Color(0xFF047857),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  color: border.withValues(alpha: 0.75),
                ),

                // Right: Learnable Skills
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.warning,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Bisa Dipelajari (${project.learnableSkills.length})',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? const Color(0xFFFBBF24)
                                    : const Color(0xFFB45309),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: project.learnableSkills.map((skill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF451A03)
                                      .withValues(alpha: 0.65)
                                  : const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFFD97706)
                                    : const Color(0xFFFCD34D),
                              ),
                            ),
                            child: Text(
                              skill,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? const Color(0xFFFBBF24)
                                    : const Color(0xFFB45309),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        project.learnEstimate,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          color: mutedColor,
                        ),
                      ),
                    ],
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

class _MatchRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;

  _MatchRingPainter({
    required this.progress,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 5.0;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    final rect = Rect.fromCircle(center: center, radius: radius);
    final progressPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [
          Color(0xFF10B981),
          Color(0xFF2563EB),
          Color(0xFF3B82F6),
          Color(0xFF10B981),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MatchRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.trackColor != trackColor;
}

class _HeaderGlassCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderGlassCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.28),
              ),
            ),
            child: Icon(icon, size: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _AvatarOverlapStack extends StatelessWidget {
  final List<String> initials;
  final Color ringColor;

  const _AvatarOverlapStack({
    required this.initials,
    required this.ringColor,
  });

  static const List<Color> _palette = [
    Color(0xFF2563EB),
    Color(0xFF10B981),
    Color(0xFF7C3AED),
    Color(0xFF0EA5E9),
  ];

  @override
  Widget build(BuildContext context) {
    const double size = 30;
    const double overlap = 20;
    final totalWidth = size + (initials.length - 1).clamp(0, 5) * overlap;

    return SizedBox(
      width: totalWidth,
      height: size,
      child: Stack(
        children: List.generate(initials.length, (i) {
          return Positioned(
            left: i * overlap,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: _palette[i % _palette.length],
                shape: BoxShape.circle,
                border: Border.all(color: ringColor, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                initials[i],
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ShareAppIconItem extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color? borderColor;
  final Widget child;
  final VoidCallback onTap;

  const _ShareAppIconItem({
    required this.label,
    required this.bgColor,
    this.borderColor,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? AppColors.textBodyDark : AppColors.textBodyLight;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                border: borderColor != null
                    ? Border.all(color: borderColor!)
                    : null,
              ),
              alignment: Alignment.center,
              child: child,
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: labelColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickActionRow({
    required this.icon,
    required this.title,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.royalBlueSoftDark
                    : AppColors.royalBlueSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 16,
                color: isDark ? AppColors.royalBlueLight : AppColors.royalBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: headingColor,
                ),
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 17,
              color: mutedColor,
            ),
          ],
        ),
      ),
    );
  }
}
