import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/data/mock_projects_data.dart';
import '../../core/data/mock_stage4_data.dart';
import '../../core/motion/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_skeleton_wrapper.dart';
import '../../core/widgets/liquid_glass_segmented_tabs.dart';
import '../projects/project_detail_screen.dart';
import '../projects/workspace_screen.dart';

/// Halaman Notifikasi & Status Lamaran (`11`, `11B`, `11C`, `11D`).
///
/// - Dibuka dari ikon lonceng di Beranda via [cupertinoRoute].
/// - Segmented Tab Bar Liquid Glass (`Semua`, `Lamaran`, `Proyek`) dengan
///   sliding pill (`190 ms`) + fade halus.
/// - Tombol `Tandai dibaca` langsung menandai semua unread -> read dan mengatur
///   `unreadNotifications = 0` di [AppSessionController].
/// - Menyertakan aksi `Kosongkan` agar state `11D - Notifikasi (Kosong)` dapat
///   langsung diuji interaktif di browser.
class NotificationScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const NotificationScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int _selectedTab = 0; // 0: Semua, 1: Lamaran, 2: Proyek
  bool _isLoading = AppConfig.useMockMode;
  Timer? _loadingTimer;

  @override
  void initState() {
    super.initState();
    if (AppConfig.useMockMode) {
      _loadingTimer = Timer(const Duration(milliseconds: 420), () {
        if (mounted) setState(() => _isLoading = false);
      });
    }
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    super.dispose();
  }

  void _openRelated(MockNotificationItem item) {
    MockStage4Controller.instance.markNotificationRead(item.id);
    if (item.relatedWorkspaceId != null) {
      Navigator.of(context).push(
        cupertinoRoute<void>(
          WorkspaceScreen(workspaceId: item.relatedWorkspaceId!),
        ),
      );
      return;
    }
    if (item.relatedProjectId != null) {
      final match = MockProjectsController.instance.allProjects.firstWhere(
        (p) => p.id == item.relatedProjectId,
        orElse: () => MockProjectsController.instance.heroRecommendation,
      );
      Navigator.of(context).push(
        cupertinoRoute<void>(
          ProjectDetailScreen(
            project: match,
            onRequestConnectGithub: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              widget.onSwitchTab?.call(3);
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return ListenableBuilder(
      listenable: MockStage4Controller.instance,
      builder: (context, _) {
        final store = MockStage4Controller.instance;
        final allItems = store.notifications;
        final unreadTotal = store.unreadNotificationItemsCount;

        final filteredItems = switch (_selectedTab) {
          1 => allItems
              .where((n) => n.category == NotificationCategory.lamaran)
              .toList(),
          2 => allItems
              .where((n) => n.category == NotificationCategory.proyek)
              .toList(),
          _ => allItems,
        };

        final unreadFiltered = filteredItems.where((n) => !n.isRead).toList();
        final readFiltered = filteredItems.where((n) => n.isRead).toList();

        final tabLabels = [
          allItems.isNotEmpty ? 'Semua (${allItems.length})' : 'Semua',
          'Lamaran',
          'Proyek',
        ];

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Column(
            children: [
              // ===============================================================
              // BLUE CURVED HEADER + SEGMENTED TABS (11 / 11B / 11C / 11D)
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
                          width: 195,
                          height: 195,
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
                      child: Column(
                        children: [
                          SizedBox(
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
                                      onTap: () =>
                                          Navigator.of(context).maybePop(),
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
                                  'Notifikasi',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Opacity(
                                    opacity: unreadTotal > 0 ? 1.0 : 0.48,
                                    child: Material(
                                      color:
                                          Colors.white.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(999),
                                      child: InkWell(
                                        onTap: unreadTotal > 0
                                            ? () async {
                                                await store
                                                    .markAllNotificationsAsRead();
                                                if (!context.mounted) return;
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Semua notifikasi ditandai sudah dibaca.',
                                                    ),
                                                    behavior: SnackBarBehavior
                                                        .floating,
                                                  ),
                                                );
                                              }
                                            : null,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 11,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.28),
                                            ),
                                          ),
                                          child: Text(
                                            'Tandai dibaca',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Segmented Tab Bar Liquid Glass
                          LiquidGlassSegmentedTabs(
                            labels: tabLabels,
                            selectedIndex: _selectedTab,
                            onChanged: (idx) =>
                                setState(() => _selectedTab = idx),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // BODY (List or 11D Empty State)
              // ===============================================================
              Expanded(
                child: AppSkeletonWrapper(
                  isLoading: _isLoading,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    reverseDuration: const Duration(milliseconds: 220),
                    switchInCurve: const Interval(
                      0.35,
                      1.0,
                      curve: Curves.easeOutCubic,
                    ),
                    switchOutCurve: const Interval(
                      0.0,
                      0.35,
                      curve: Curves.easeInCubic,
                    ),
                    layoutBuilder: (currentChild, previousChildren) {
                      return Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    transitionBuilder: (child, anim) =>
                        FadeTransition(opacity: anim, child: child),
                    child: filteredItems.isEmpty
                        ? _buildEmptyState(
                            key: ValueKey('notif_empty_$_selectedTab'),
                            isDark: isDark,
                            allEmpty: allItems.isEmpty,
                            store: store,
                          )
                        : _buildNotificationList(
                            key: ValueKey(
                              'notif_list_${_selectedTab}_${unreadFiltered.length}_${readFiltered.length}',
                            ),
                            isDark: isDark,
                            bottomPadding: bottomPadding,
                            unreadItems: unreadFiltered,
                            readItems: readFiltered,
                            store: store,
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

  Widget _buildNotificationList({
    required Key key,
    required bool isDark,
    required double bottomPadding,
    required List<MockNotificationItem> unreadItems,
    required List<MockNotificationItem> readItems,
    required MockStage4Controller store,
  }) {
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    return ListView(
      key: key,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding + 28),
      children: [
        // Section: TERBARU (Unread)
        if (unreadItems.isNotEmpty) ...[
          Row(
            children: [
              Text(
                'TERBARU',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: mutedColor,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3.5,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.royalBlueSoftDark
                      : AppColors.royalBlueSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${unreadItems.length} belum dibaca',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...unreadItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _NotificationCard(
                item: item,
                isDark: isDark,
                onTap: () => _openRelated(item),
                onAcceptInvite: () async {
                  await store.acceptNotificationInvite(item.id);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Undangan tim diterima! Proyek ditambahkan ke daftar aktif.',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                onViewInvite: () => _openRelated(item),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],

        // Section: SEBELUMNYA (Read)
        if (readItems.isNotEmpty) ...[
          Row(
            children: [
              Text(
                'SEBELUMNYA',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: mutedColor,
                ),
              ),
              const Spacer(),
              // Opsi cepat untuk menguji state 11D (Kosong) di browser
              InkWell(
                onTap: () async {
                  await store.clearAllNotifications();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Semua notifikasi dikosongkan.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.trash2,
                        size: 12.5,
                        color: mutedColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Kosongkan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...readItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _NotificationCard(
                item: item,
                isDark: isDark,
                onTap: () => _openRelated(item),
                onAcceptInvite: () async {
                  await store.acceptNotificationInvite(item.id);
                },
                onViewInvite: () => _openRelated(item),
              ),
            ),
          ),
        ] else ...[
          // Jika seluruh item masih unread (misal tab Lamaran), tetap sediakan aksi Kosongkan halus
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => store.clearAllNotifications(),
              icon: Icon(LucideIcons.trash2, size: 14, color: mutedColor),
              label: Text(
                'Kosongkan semua',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mutedColor,
                ),
              ),
            ),
          ),
        ],

        // Tab-specific Footer matching FigCraft 11B & 11C
        if (_selectedTab == 1) ...[
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Semua pembaruan lamaran & undangan sudah ditampilkan',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                color: mutedColor,
              ),
            ),
          ),
        ] else if (_selectedTab == 2) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.royalBlueSoftDark.withValues(alpha: 0.55)
                  : const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: primaryBlue.withValues(alpha: isDark ? 0.35 : 0.24),
              ),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.bellRing, size: 16, color: primaryBlue),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pengingat otomatis H-2 aktif untuk setiap milestone proyek berjalan.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.royalBlueLight
                          : AppColors.royalBlueDeep,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ===========================================================================
  // 11D - NOTIFIKASI (KOSONG)
  // ===========================================================================
  Widget _buildEmptyState({
    required Key key,
    required bool isDark,
    required bool allEmpty,
    required MockStage4Controller store,
  }) {
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    return Center(
      key: key,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Soft Blue Halo Bell + Green Check Badge (11D)
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark
                        ? AppColors.royalBlueSoftDark.withValues(alpha: 0.7)
                        : AppColors.royalBlueSoft,
                    border: Border.all(
                      color: primaryBlue.withValues(alpha: 0.20),
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? AppColors.cardDark
                          : const Color(0xFFE0EBFF).withValues(alpha: 0.55),
                    ),
                    child: Icon(
                      LucideIcons.bell,
                      size: 30,
                      color: primaryBlue,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 2,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Icon(
                      LucideIcons.check,
                      size: 14,
                      color: AppColors.success,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Belum Ada Notifikasi',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Status lamaran proyek, undangan tim, dan pengingat deadline milestone akan muncul di sini.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: mutedColor,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onSwitchTab?.call(1);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  'Eksplorasi Proyek →',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (allEmpty) ...[
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => store.restoreSampleNotifications(),
                child: Text(
                  'Muat ulang notifikasi contoh',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final MockNotificationItem item;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onAcceptInvite;
  final VoidCallback onViewInvite;

  const _NotificationCard({
    required this.item,
    required this.isDark,
    required this.onTap,
    required this.onAcceptInvite,
    required this.onViewInvite,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final unreadBg = isDark
        ? AppColors.royalBlueSoftDark.withValues(alpha: 0.45)
        : const Color(0xFFF6F9FF);
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;

    final (iconData, iconBg, iconColor) = switch (item.iconType) {
      NotificationIconType.accepted => (
          LucideIcons.check,
          isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5),
          AppColors.success,
        ),
      NotificationIconType.invite => (
          LucideIcons.userPlus,
          isDark ? AppColors.royalBlueSoftDark : const Color(0xFFDBEAFE),
          primaryBlue,
        ),
      NotificationIconType.deadline => (
          LucideIcons.clock3,
          isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7),
          AppColors.warning,
        ),
      NotificationIconType.review => (
          LucideIcons.fileText,
          isDark ? AppColors.surfaceDarkElevated : const Color(0xFFF1F5F9),
          mutedColor,
        ),
      NotificationIconType.github => (
          LucideIcons.gitBranch,
          isDark ? AppColors.surfaceDarkElevated : const Color(0xFFF1F5F9),
          mutedColor,
        ),
    };

    return Material(
      color: item.isRead ? cardBg : unreadBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: item.isRead
                  ? borderColor
                  : primaryBlue.withValues(alpha: isDark ? 0.45 : 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!item.isRead)
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 8),
                  child: Container(
                    width: 6.5,
                    height: 6.5,
                    decoration: BoxDecoration(
                      color: primaryBlue,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(iconData, size: 17, color: iconColor),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: headingColor,
                            ),
                          ),
                        ),
                        if (item.statusBadge != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: (item.statusBadgeColor ?? primaryBlue)
                                  .withValues(alpha: isDark ? 0.22 : 0.12),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: (item.statusBadgeColor ?? primaryBlue)
                                    .withValues(alpha: 0.38),
                              ),
                            ),
                            child: Text(
                              item.statusBadge!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? Color.lerp(
                                        item.statusBadgeColor ?? primaryBlue,
                                        Colors.white,
                                        0.35,
                                      )
                                    : (item.statusBadgeColor ?? primaryBlue),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: bodyColor,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (item.hasInviteActions && !item.inviteAccepted)
                      Row(
                        children: [
                          SizedBox(
                            height: 28,
                            child: ElevatedButton(
                              onPressed: onAcceptInvite,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              child: Text(
                                'Terima',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            height: 28,
                            child: OutlinedButton(
                              onPressed: onViewInvite,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: headingColor,
                                side: BorderSide(color: borderColor),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              child: Text(
                                'Lihat',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.timeLabel,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: item.isRead ? mutedColor : primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        item.timeLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight:
                              item.isRead ? FontWeight.w500 : FontWeight.w600,
                          color: item.isRead ? mutedColor : primaryBlue,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
