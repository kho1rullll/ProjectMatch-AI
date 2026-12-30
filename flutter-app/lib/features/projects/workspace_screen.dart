import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/data/mock_projects_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/theme/app_colors.dart';

/// Halaman Workspace & Milestone Proyek (`10`) sesuai desain FigCraft.
///
/// Dibuka dari kartu Proyek Aktif di Beranda lewat `cupertinoRoute`.
class WorkspaceScreen extends StatelessWidget {
  final String workspaceId;

  const WorkspaceScreen({
    super.key,
    required this.workspaceId,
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
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return ListenableBuilder(
      listenable: MockProjectsController.instance,
      builder: (context, _) {
        final store = MockProjectsController.instance;
        final ws = store.getWorkspaceById(workspaceId);
        final progressValue = ws.dynamicProgressPercent / 100.0;

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE HERO HEADER (Sesuai FigCraft 10)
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
                        children: [
                          // Top Bar: Back | Workspace Proyek | More (...)
                          Row(
                            children: [
                              _WsGlassCircleButton(
                                icon: LucideIcons.chevronLeft,
                                tooltip: 'Kembali',
                                onTap: () => Navigator.of(context).maybePop(),
                              ),
                              Expanded(
                                child: Text(
                                  'Workspace Proyek',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              _WsGlassCircleButton(
                                icon: LucideIcons.ellipsis,
                                tooltip: 'Menu Workspace',
                                onTap: () => _showWorkspaceOptions(context, ws),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          // Project Title + Avatar Stack
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ws.title,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 19.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.35,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      ws.sprintMeta,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: const Color(0xFFDBEAFE),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              _HeaderTeamAvatarStack(initials: ws.teamInitials),
                            ],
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
                  padding: EdgeInsets.fromLTRB(
                    20,
                    18,
                    20,
                    bottomPadding + 28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. PROGRESS KESELURUHAN CARD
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
                                    'Progress Keseluruhan',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: headingColor,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${ws.dynamicProgressPercent}%',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              height: 9,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.surfaceDarkElevated
                                    : const Color(0xFFE2E8F0),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              alignment: Alignment.centerLeft,
                              child: AnimatedFractionallySizedBox(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                                widthFactor: progressValue.clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: ws.isEmeraldAccent
                                        ? const LinearGradient(
                                            colors: [
                                              Color(0xFF059669),
                                              Color(0xFF10B981),
                                            ],
                                          )
                                        : const LinearGradient(
                                            colors: [
                                              Color(0xFF1D4ED8),
                                              Color(0xFF3B82F6),
                                            ],
                                          ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${ws.completedMilestones} dari ${ws.totalMilestones} milestone selesai',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: mutedColor,
                                    ),
                                  ),
                                ),
                                Text(
                                  ws.daysRemainingLabel,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? const Color(0xFFFBBF24)
                                        : const Color(0xFFD97706),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 2. DAFTAR MILESTONE HEADER
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Daftar Milestone',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: headingColor,
                              ),
                            ),
                          ),
                          Text(
                            '${ws.totalMilestones} tahap',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // MILESTONE CARDS
                      ...ws.milestones.take(3).map(
                            (milestone) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _MilestoneCard(
                                milestone: milestone,
                                isDark: isDark,
                              ),
                            ),
                          ),

                      const SizedBox(height: 8),

                      // 3. CHECKLIST TUGAS MAHASISWA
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
                                    'Checklist Tugas Mahasiswa',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: headingColor,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${ws.completedTasksCount}/${ws.tasks.length} selesai',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ...ws.tasks.map((task) {
                              return InkWell(
                                onTap: () => store.toggleWorkspaceTask(
                                  ws.id,
                                  task.id,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 2,
                                  ),
                                  child: Row(
                                    children: [
                                      AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 180),
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: task.isDone
                                              ? AppColors.success
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(6.5),
                                          border: Border.all(
                                            color: task.isDone
                                                ? AppColors.success
                                                : (task.dueBadge != null
                                                    ? primaryBlue
                                                    : (isDark
                                                        ? AppColors
                                                            .textMutedDark
                                                        : const Color(
                                                            0xFFCBD5E1))),
                                            width: 1.6,
                                          ),
                                        ),
                                        child: task.isDone
                                            ? const Icon(
                                                LucideIcons.check,
                                                size: 14,
                                                color: Colors.white,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          task.title,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13.5,
                                            fontWeight: task.dueBadge != null &&
                                                    !task.isDone
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: task.isDone
                                                ? mutedColor
                                                : headingColor,
                                            decoration: task.isDone
                                                ? TextDecoration.lineThrough
                                                : TextDecoration.none,
                                            decorationColor: mutedColor,
                                          ),
                                        ),
                                      ),
                                      if (task.dueBadge != null &&
                                          !task.isDone) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 3.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? AppColors.royalBlueSoftDark
                                                : AppColors.royalBlueSoft,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            task.dueBadge!,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: isDark
                                                  ? AppColors.royalBlueLight
                                                  : AppColors.royalBlue,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 4. TEAM STRIP CARD
                      Material(
                        color: isDark
                            ? const Color(0xFF121E36)
                            : const Color(0xFFF4F8FF),
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          onTap: () => _showTeamDiscussionSheet(context, ws),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF1E3A8A)
                                    : const Color(0xFFBFDBFE),
                              ),
                            ),
                            child: Row(
                              children: [
                                _FooterTeamAvatarStack(
                                  initials: ws.teamInitials,
                                  ringColor: isDark
                                      ? const Color(0xFF121E36)
                                      : const Color(0xFFF4F8FF),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    ws.activeMembersLabel,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: headingColor,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Diskusi Tim →',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: primaryBlue,
                                  ),
                                ),
                              ],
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
        );
      },
    );
  }

  void _showTeamDiscussionSheet(BuildContext context, MockActiveWorkspace ws) {
    showAppBottomSheet<void>(
      context: context,
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        final headingColor =
            isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
        final bodyColor =
            isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
        final mutedColor =
            isDark ? AppColors.textMutedDark : AppColors.textMuted;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Diskusi Tim • ${ws.title}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Ringkasan aktivitas terbaru sprint berjalan bersama rekan tim.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: mutedColor,
              ),
            ),
            const SizedBox(height: 14),
            _DiscussionTile(
              initials: 'AS',
              name: 'Andi Saputra',
              message: 'Endpoint /query sudah di-deploy ke staging, siap uji UI.',
              time: '12 mnt lalu',
              isDark: isDark,
              bodyColor: bodyColor,
            ),
            const SizedBox(height: 10),
            _DiscussionTile(
              initials: 'DR',
              name: 'Dina Rahma',
              message: 'Dataset pedoman akademik 2026 sudah lolos chunking.',
              time: '1 jam lalu',
              isDark: isDark,
              bodyColor: bodyColor,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: const Text('Tutup'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showWorkspaceOptions(BuildContext context, MockActiveWorkspace ws) {
    final messenger = ScaffoldMessenger.of(context);
    showAppBottomSheet<void>(
      context: context,
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        final headingColor =
            isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
        final borderColor =
            isDark ? AppColors.borderDark : AppColors.borderLightSubtle;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Opsi Workspace',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(LucideIcons.gitBranch),
              title: Text(
                'Buka Repositori GitHub Proyek',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: headingColor,
                ),
              ),
              onTap: () {
                Navigator.of(sheetContext).pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Membuka repo GitHub ${ws.title}...'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            Divider(height: 1, color: borderColor),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(LucideIcons.fileCheck2),
              title: Text(
                'Ekspor Laporan Progress Milestone',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: headingColor,
                ),
              ),
              onTap: () {
                Navigator.of(sheetContext).pop();
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Laporan progress siap diunduh (mode mock).'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  final MockMilestone milestone;
  final bool isDark;

  const _MilestoneCard({
    required this.milestone,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = milestone.status == MilestoneStatus.active;
    final isDone = milestone.status == MilestoneStatus.done;

    final cardBg = isActive
        ? (isDark ? const Color(0xFF121E36) : const Color(0xFFF1F7FF))
        : (isDark ? AppColors.cardDark : AppColors.cardLight);
    final borderColor = isActive
        ? (isDark ? const Color(0xFF2563EB) : const Color(0xFF93C5FD))
        : (isDark ? AppColors.borderDark : AppColors.borderLightSubtle);
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final activeBlue =
        isDark ? AppColors.royalBlueLight : AppColors.royalBlue;

    Color badgeBg;
    Color badgeBorder;
    Color badgeText;
    if (isDone) {
      badgeBg = isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5);
      badgeBorder = isDark ? const Color(0xFF059669) : const Color(0xFFA7F3D0);
      badgeText = isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857);
    } else if (isActive) {
      badgeBg = isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft;
      badgeBorder = isDark ? const Color(0xFF2563EB) : const Color(0xFFBFDBFE);
      badgeText = activeBlue;
    } else {
      badgeBg = isDark
          ? AppColors.surfaceDarkElevated
          : const Color(0xFFF1F5F9);
      badgeBorder = isDark ? AppColors.borderDark : const Color(0xFFE2E8F0);
      badgeText = mutedColor;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: isActive ? 1.3 : 1),
      ),
      child: Row(
        children: [
          // Status Indicator Icon
          if (isDone)
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.check,
                size: 16,
                color: Colors.white,
              ),
            )
          else if (isActive)
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: activeBlue, width: 2.2),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: activeBlue,
                  shape: BoxShape.circle,
                ),
              ),
            )
          else
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceDarkElevated
                    : const Color(0xFFF8FAFC),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark
                      ? AppColors.borderDark
                      : const Color(0xFFCBD5E1),
                  width: 2,
                ),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.textMutedDark
                      : const Color(0xFFCBD5E1),
                  shape: BoxShape.circle,
                ),
              ),
            ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  milestone.meta,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    color: isActive ? activeBlue : mutedColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: badgeBorder),
            ),
            child: Text(
              milestone.badgeLabel,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: badgeText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WsGlassCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _WsGlassCircleButton({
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

class _HeaderTeamAvatarStack extends StatelessWidget {
  final List<String> initials;

  const _HeaderTeamAvatarStack({required this.initials});

  @override
  Widget build(BuildContext context) {
    final visible = initials.take(3).toList();
    final overflow = initials.length - visible.length;
    final items = [...visible, if (overflow > 0) '+$overflow'];
    const colors = [
      Color(0xFF1E3A8A),
      Color(0xFF2563EB),
      Color(0xFF10B981),
      Color(0xFFDBEAFE),
    ];

    const double size = 30;
    const double step = 21;
    final totalWidth = size + (items.length - 1).clamp(0, 4) * step;

    return SizedBox(
      width: totalWidth,
      height: size,
      child: Stack(
        children: List.generate(items.length, (i) {
          final isMore = items[i].startsWith('+');
          return Positioned(
            left: i * step,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: colors[i % colors.length],
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.8),
              ),
              alignment: Alignment.center,
              child: Text(
                items[i],
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: isMore ? AppColors.royalBlueDark : Colors.white,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _FooterTeamAvatarStack extends StatelessWidget {
  final List<String> initials;
  final Color ringColor;

  const _FooterTeamAvatarStack({
    required this.initials,
    required this.ringColor,
  });

  @override
  Widget build(BuildContext context) {
    const colors = [
      Color(0xFF1E3A8A),
      Color(0xFF2563EB),
      Color(0xFF10B981),
      Color(0xFF7C3AED),
    ];
    const double size = 28;
    const double step = 19;
    final totalWidth = size + (initials.length - 1).clamp(0, 4) * step;

    return SizedBox(
      width: totalWidth,
      height: size,
      child: Stack(
        children: List.generate(initials.length, (i) {
          return Positioned(
            left: i * step,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: colors[i % colors.length],
                shape: BoxShape.circle,
                border: Border.all(color: ringColor, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                initials[i],
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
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

class _DiscussionTile extends StatelessWidget {
  final String initials;
  final String name;
  final String message;
  final String time;
  final bool isDark;
  final Color bodyColor;

  const _DiscussionTile({
    required this.initials,
    required this.name,
    required this.message,
    required this.time,
    required this.isDark,
    required this.bodyColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceDarkElevated
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLightSubtle,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.royalBlue,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textHeadingDark
                              : AppColors.textHeadingLight,
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textMutedDark
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: bodyColor,
                    height: 1.4,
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
