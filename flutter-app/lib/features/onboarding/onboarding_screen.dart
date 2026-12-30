import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_logo.dart';
import '../auth/auth_screen.dart';

/// Halaman Onboarding Mahasiswa (FigCraft `02`, `02B`, `02C`).
///
/// Fitur utama:
/// - **Infinite Loop Carousel**: `PageView.builder` tanpa `itemCount` dengan
///   `initialPage: 3000` dan pemetaan `index % 3` sehingga transisi dari Slide 3
///   ke Slide 1 selalu bergeser melingkar ke kiri tanpa rewind.
/// - **Auto-slide 3.5 detik** (`Curves.easeInOutCubic`) yang langsung PAUSE saat
///   pengguna menyentuh/menggeser layar dan kembali jalan setelah dilepas.
/// - **Header & Footer statis**: hanya kartu preview + teks per slide yang
///   bergeser.
/// - **Transisi Onboarding -> Login**: konten onboarding fade out ke atas,
///   logo meluncur ke tengah atas via `Hero(tag: 'app-logo')`, dan kartu putih
///   Login meluncur naik dari bawah (`Curves.easeOutCubic`).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _initialPage = 3000;
  static const int _slideCount = 3;
  static const Duration _autoSlideInterval = Duration(milliseconds: 3500);

  late final PageController _pageController;
  Timer? _autoSlideTimer;
  int _activeSlide = 0;
  bool _isPointerDown = false;
  bool _isDragging = false;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _initialPage);
    _startAutoSlide();
  }

  @override
  void dispose() {
    _stopAutoSlide();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoSlide() {
    _stopAutoSlide();
    if (_isPointerDown || _isDragging || _isExiting) return;
    _autoSlideTimer = Timer.periodic(_autoSlideInterval, (_) {
      if (!mounted ||
          _isPointerDown ||
          _isDragging ||
          _isExiting ||
          !_pageController.hasClients) {
        return;
      }
      _pageController.nextPage(
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _stopAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = null;
  }

  void _handlePointerDown(PointerDownEvent _) {
    _isPointerDown = true;
    _stopAutoSlide();
  }

  void _handlePointerUp(PointerEvent _) {
    _isPointerDown = false;
    if (!_isDragging && !_isExiting) {
      _startAutoSlide();
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _isDragging = true;
      _stopAutoSlide();
    } else if (notification is ScrollEndNotification) {
      _isDragging = false;
      if (!_isPointerDown && !_isExiting) {
        _startAutoSlide();
      }
    }
    return false;
  }

  Future<void> _goToLogin() async {
    if (_isExiting) return;
    _stopAutoSlide();
    _isExiting = true;

    // Tandai onboarding selesai tanpa menahan transisi agar tidak muncul layar putih kosong.
    unawaited(AppSessionController.instance.setHasSeenOnboarding(true));
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) {
          return const AuthScreen(
            initialIsRegister: false,
            animateEntryFromOnboarding: true,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Overlap fade-in langsung sejak awal transisi agar background Royal Blue
          // AuthScreen segera menyatu tanpa jeda layar putih kosong.
          final fade = CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.85, curve: Curves.easeOutCubic),
          );
          return FadeTransition(
            opacity: fade,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final primaryColor =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final accentTextColor =
        isDark ? AppColors.royalBlueLight : AppColors.royalBlueDark;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Ambient Soft Blue Orbs matching FigCraft 02/02B/02C
          Positioned(
            right: -70,
            top: -80,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDark
                          ? AppColors.royalBlueDeep
                          : const Color(0xFFDBEAFE))
                      .withValues(alpha: isDark ? 0.32 : 0.65),
                ),
              ),
            ),
          ),
          Positioned(
            left: -96,
            top: 180,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDark
                          ? AppColors.royalBlueSoftDark
                          : const Color(0xFFDBEAFE))
                      .withValues(alpha: isDark ? 0.28 : 0.55),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // =============================================================
                // STATIC HEADER (Logo Hero + Brand Name + Lewati Pill)
                // =============================================================
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
                  child: Row(
                    children: [
                      const Hero(
                        tag: kAppLogoHeroTag,
                        flightShuttleBuilder: appLogoHeroFlightShuttleBuilder,
                        child: AppLogoMark(size: 32, borderRadius: 8),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 220),
                          opacity: _isExiting ? 0.0 : 1.0,
                          child: Text(
                            'ProjectMatch AI',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: headingColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: _isExiting ? 0.0 : 1.0,
                        child: Material(
                          color: isDark
                              ? AppColors.royalBlueSoftDark
                              : AppColors.royalBlueSoft,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: _goToLogin,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 17,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: accentTextColor.withValues(alpha: 0.22),
                                ),
                              ),
                              child: Text(
                                'Lewati',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: accentTextColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // =============================================================
                // SLIDING INFINITE CAROUSEL (Preview Card + Text per slide)
                // =============================================================
                Expanded(
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    offset: _isExiting ? const Offset(0, -0.06) : Offset.zero,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      opacity: _isExiting ? 0.0 : 1.0,
                      child: Listener(
                        onPointerDown: _handlePointerDown,
                        onPointerUp: _handlePointerUp,
                        onPointerCancel: _handlePointerUp,
                        child: NotificationListener<ScrollNotification>(
                          onNotification: _handleScrollNotification,
                          child: PageView.builder(
                            controller: _pageController,
                            onPageChanged: (index) {
                              final normalized =
                                  ((index % _slideCount) + _slideCount) %
                                      _slideCount;
                              if (_activeSlide != normalized) {
                                setState(() => _activeSlide = normalized);
                              }
                            },
                            itemBuilder: (context, index) {
                              final slideIndex =
                                  ((index % _slideCount) + _slideCount) %
                                      _slideCount;
                              return _OnboardingSlidePage(
                                slideIndex: slideIndex,
                                isDark: isDark,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // =============================================================
                // STATIC FOOTER (Smooth Indicator + CTA + Sudah punya akun?)
                // =============================================================
                AnimatedSlide(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  offset: _isExiting ? const Offset(0, -0.06) : Offset.zero,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    opacity: _isExiting ? 0.0 : 1.0,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 6, 24, 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedSmoothIndicator(
                            activeIndex: _activeSlide,
                            count: _slideCount,
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeInOutCubic,
                            effect: ExpandingDotsEffect(
                              dotHeight: 8,
                              dotWidth: 8,
                              expansionFactor: 3.0,
                              spacing: 8,
                              activeDotColor: primaryColor,
                              dotColor: isDark
                                  ? const Color(0xFF334155)
                                  : const Color(0xFFCBD5E1),
                            ),
                          ),
                          const SizedBox(height: 26),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _goToLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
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
                                    'Mulai Sekarang',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    LucideIcons.arrowRight,
                                    size: 17,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Sudah punya akun? ',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  color: bodyColor,
                                ),
                              ),
                              GestureDetector(
                                onTap: _goToLogin,
                                behavior: HitTestBehavior.opaque,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    'Masuk',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: accentTextColor,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
  }
}

class _OnboardingSlidePage extends StatelessWidget {
  final int slideIndex;
  final bool isDark;

  const _OnboardingSlidePage({
    required this.slideIndex,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final eyebrow = switch (slideIndex) {
      0 => 'SKILL-TO-PROJECT MATCHING',
      1 => 'KOLABORASI & REKAN TIM',
      _ => 'MILESTONE & PORTOFOLIO NYATA',
    };

    final headline = switch (slideIndex) {
      0 => 'Temukan Proyek Sesuai Skill dan Portofolio Anda',
      1 => 'Bangun Tim Solid dengan Rekan Satu Frekuensi',
      _ => 'Pantau Progres dan Bangun Portofolio Terverifikasi',
    };

    final description = switch (slideIndex) {
      0 =>
        'Hubungkan GitHub sekali klik dan dapatkan rekomendasi proyek riset maupun magang.',
      1 =>
        'Cocokkan keahlianmu dengan mahasiswa lintas prodi untuk membentuk tim proyek yang seimbang.',
      _ =>
        'Kelola tenggat waktu tiap milestone bersama tim hingga proyekmu siap dipamerkan ke rekruter.',
    };

    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 470;

        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RepaintBoundary(
                  child: _SlidePreviewCardDeck(
                    slideIndex: slideIndex,
                    isDark: isDark,
                    compact: compact,
                  ),
                ),
                SizedBox(height: compact ? 18 : 30),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.royalBlueSoftDark
                        : const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    eyebrow,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: isDark
                          ? AppColors.royalBlueLight
                          : AppColors.royalBlueDark,
                    ),
                  ),
                ),
                SizedBox(height: compact ? 10 : 12),
                Text(
                  headline,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: compact ? 22 : 25.5,
                    fontWeight: FontWeight.w700,
                    height: 1.22,
                    letterSpacing: -0.5,
                    color: headingColor,
                  ),
                ),
                SizedBox(height: compact ? 8 : 11),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      height: 1.48,
                      color: bodyColor,
                    ),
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

class _SlidePreviewCardDeck extends StatelessWidget {
  final int slideIndex;
  final bool isDark;
  final bool compact;

  const _SlidePreviewCardDeck({
    required this.slideIndex,
    required this.isDark,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final topChipIcon = switch (slideIndex) {
      0 => LucideIcons.gitBranch,
      1 => LucideIcons.users,
      _ => LucideIcons.squareCheck,
    };

    final topChipText = switch (slideIndex) {
      0 => '4 Repo Terverifikasi',
      1 => '3 Role Terpenuhi',
      _ => 'Progres Real-Time',
    };

    final bottomChipText = switch (slideIndex) {
      0 => 'Rekomendasi Harian Aktif',
      1 => 'Ajak Kolaborasi 1 Klik',
      _ => 'Otomatis Jadi Portofolio',
    };

    final cardColor = isDark ? AppColors.cardDark : Colors.white;
    final cardBorderColor =
        isDark ? AppColors.borderDark : Colors.white.withValues(alpha: 0.95);

    return SizedBox(
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Back tilted glass accent card
          Positioned(
            top: 2,
            left: 34,
            right: 8,
            bottom: 24,
            child: Transform.rotate(
              angle: 0.045 * math.pi / 2.2,
              child: Container(
                decoration: BoxDecoration(
                  color: (isDark
                          ? AppColors.royalBlueDeep
                          : const Color(0xFFBFDBFE))
                      .withValues(alpha: isDark ? 0.55 : 0.72),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.85),
                    width: 1.2,
                  ),
                ),
              ),
            ),
          ),

          // Main White Liquid Glass Preview Card
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 18, 10, 14),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                18,
                compact ? 16 : 20,
                18,
                compact ? 22 : 24,
              ),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: cardBorderColor, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(
                      alpha: isDark ? 0.35 : 0.08,
                    ),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: switch (slideIndex) {
                0 => _Slide1CardBody(isDark: isDark),
                1 => _Slide2CardBody(isDark: isDark),
                _ => _Slide3CardBody(isDark: isDark),
              },
            ),
          ),

          // Top-Left Floating Glass Chip
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDarkElevated : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isDark
                      ? AppColors.borderDark
                      : const Color(0xFF0F172A).withValues(alpha: 0.08),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(
                      alpha: isDark ? 0.30 : 0.08,
                    ),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    topChipIcon,
                    size: 13,
                    color: isDark
                        ? AppColors.royalBlueLight
                        : AppColors.royalBlueDark,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    topChipText,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textHeadingDark
                          : AppColors.textHeadingLight,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom-Right Floating Royal Blue Chip (#0B57D0)
          Positioned(
            bottom: 0,
            right: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF0B57D0),
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0B57D0).withValues(alpha: 0.32),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.sparkles,
                    size: 12,
                    color: Color(0xFFBAE6FD),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    bottomChipText,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewCardHeaderRow extends StatelessWidget {
  final String leftLabel;
  final String rightLabel;
  final bool isDark;

  const _PreviewCardHeaderRow({
    required this.leftLabel,
    required this.rightLabel,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final blueText = isDark ? AppColors.royalBlueLight : AppColors.royalBlueDark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
            decoration: BoxDecoration(
              color:
                  isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: blueText.withValues(alpha: 0.22)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.sparkles, size: 11, color: blueText),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    leftLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: blueText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF064E3B).withValues(alpha: 0.45)
                  : const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: (isDark
                        ? const Color(0xFF34D399)
                        : const Color(0xFF065F46))
                    .withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              rightLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color:
                    isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Slide 1 (`02 - Onboarding Mahasiswa`) preview card content.
class _Slide1CardBody extends StatelessWidget {
  final bool isDark;

  const _Slide1CardBody({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final subColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final dividerColor = isDark
        ? AppColors.borderDark
        : const Color(0xFF0F172A).withValues(alpha: 0.08);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PreviewCardHeaderRow(
          leftLabel: 'AI Matching',
          rightLabel: '94% Cocok',
          isDark: isDark,
        ),
        const SizedBox(height: 14),
        Text(
          'Mobile Flutter & UI/UX Intern',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: headingColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'PT Teknologi Nusantara  •  Remote  •  4 Bulan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            color: subColor,
          ),
        ),
        const SizedBox(height: 12),
        Divider(height: 1, thickness: 1, color: dividerColor),
        const SizedBox(height: 12),
        Wrap(
          spacing: 7,
          runSpacing: 6,
          children: [
            _SkillPill('Flutter', highlighted: true, isDark: isDark),
            _SkillPill('GitHub Sync', highlighted: true, isDark: isDark),
            _SkillPill('UI Design', highlighted: false, isDark: isDark),
          ],
        ),
        const SizedBox(height: 14),
        _MatchMeterRow(
          label: 'Kecocokan Skill',
          percentText: '92%',
          value: 0.92,
          barColor: AppColors.royalBlue,
          isDark: isDark,
        ),
        const SizedBox(height: 10),
        _MatchMeterRow(
          label: 'Portofolio GitHub',
          percentText: '96%',
          value: 0.96,
          barColor: AppColors.royalBlueDark,
          isDark: isDark,
        ),
      ],
    );
  }
}

/// Slide 2 (`02B - Onboarding Slide 2`) preview card content.
class _Slide2CardBody extends StatelessWidget {
  final bool isDark;

  const _Slide2CardBody({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final subColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final dividerColor = isDark
        ? AppColors.borderDark
        : const Color(0xFF0F172A).withValues(alpha: 0.08);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PreviewCardHeaderRow(
          leftLabel: 'Smart Team Builder',
          rightLabel: '96% Sinergi',
          isDark: isDark,
        ),
        const SizedBox(height: 12),
        Text(
          'Tim Capstone AI & Mobile',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: headingColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Lintas Prodi  •  3 Role Lengkap',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            color: subColor,
          ),
        ),
        const SizedBox(height: 11),
        Divider(height: 1, thickness: 1, color: dividerColor),
        const SizedBox(height: 11),
        _TeamMemberPreviewRow(
          initials: 'AS',
          avatarColor: const Color(0xFF2563EB),
          name: 'Alya Safitri',
          role: 'ML Engineer',
          isDark: isDark,
        ),
        const SizedBox(height: 9),
        _TeamMemberPreviewRow(
          initials: 'DR',
          avatarColor: const Color(0xFF10B981),
          name: 'Dimas Ramadhan',
          role: 'Flutter Dev',
          isDark: isDark,
        ),
        const SizedBox(height: 9),
        _TeamMemberPreviewRow(
          initials: 'NP',
          avatarColor: const Color(0xFF6366F1),
          name: 'Nadia Putri',
          role: 'UI/UX',
          isDark: isDark,
        ),
      ],
    );
  }
}

/// Slide 3 (`02C - Onboarding Slide 3`) preview card content.
class _Slide3CardBody extends StatelessWidget {
  final bool isDark;

  const _Slide3CardBody({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final subColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final dividerColor = isDark
        ? AppColors.borderDark
        : const Color(0xFF0F172A).withValues(alpha: 0.08);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PreviewCardHeaderRow(
          leftLabel: 'Workspace Aktif',
          rightLabel: 'Terverifikasi',
          isDark: isDark,
        ),
        const SizedBox(height: 12),
        Text(
          'Smart Campus Vision',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: headingColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Capstone AI  •  Tim 4 Mahasiswa',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            color: subColor,
          ),
        ),
        const SizedBox(height: 11),
        Divider(height: 1, thickness: 1, color: dividerColor),
        const SizedBox(height: 11),
        _MatchMeterRow(
          label: 'Progres Proyek',
          percentText: '78% Selesai',
          value: 0.78,
          barColor: AppColors.royalBlue,
          isDark: isDark,
        ),
        const SizedBox(height: 12),
        _MilestonePreviewRow(
          title: 'Riset & Desain UI',
          isCompleted: true,
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _MilestonePreviewRow(
          title: 'Integrasi API AI',
          isCompleted: true,
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _MilestonePreviewRow(
          title: 'Testing & Demo',
          isCompleted: false,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _SkillPill extends StatelessWidget {
  final String label;
  final bool highlighted;
  final bool isDark;

  const _SkillPill(
    this.label, {
    required this.highlighted,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg = highlighted
        ? (isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft)
        : (isDark ? AppColors.surfaceDarkElevated : const Color(0xFFF1F5F9));
    final textColor = highlighted
        ? (isDark ? AppColors.royalBlueLight : AppColors.royalBlueDark)
        : (isDark ? AppColors.textBodyDark : const Color(0xFF334155));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}

class _MatchMeterRow extends StatelessWidget {
  final String label;
  final String percentText;
  final double value;
  final Color barColor;
  final bool isDark;

  const _MatchMeterRow({
    required this.label,
    required this.percentText,
    required this.value,
    required this.barColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color:
                      isDark ? AppColors.textBodyDark : const Color(0xFF334155),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              percentText,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color:
                    isDark ? AppColors.royalBlueLight : AppColors.royalBlueDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 7.5,
            width: double.infinity,
            child: Stack(
              children: [
                Container(
                  color: isDark
                      ? AppColors.surfaceDarkElevated
                      : const Color(0xFFE2E8F0),
                ),
                FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.royalBlueAdaptive : barColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TeamMemberPreviewRow extends StatelessWidget {
  final String initials;
  final Color avatarColor;
  final String name;
  final String role;
  final bool isDark;

  const _TeamMemberPreviewRow({
    required this.initials,
    required this.avatarColor,
    required this.name,
    required this.role,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 31,
          height: 31,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: avatarColor,
            shape: BoxShape.circle,
          ),
          child: Text(
            initials,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10.5,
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
              Text(
                name,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.textHeadingDark
                      : AppColors.textHeadingLight,
                ),
              ),
              Text(
                role,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF064E3B).withValues(alpha: 0.45)
                : const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF34D399).withValues(alpha: 0.35)
                  : const Color(0xFFA7F3D0),
            ),
          ),
          child: Text(
            'Siap Gabung',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
            ),
          ),
        ),
      ],
    );
  }
}

class _MilestonePreviewRow extends StatelessWidget {
  final String title;
  final bool isCompleted;
  final bool isDark;

  const _MilestonePreviewRow({
    required this.title,
    required this.isCompleted,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (isCompleted)
          Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              color: AppColors.royalBlue,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              LucideIcons.check,
              size: 11,
              color: Colors.white,
            ),
          )
        else
          Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.royalBlueSoftDark
                  : AppColors.royalBlueSoft,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.royalBlue, width: 1.4),
            ),
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.royalBlue,
                shape: BoxShape.circle,
              ),
            ),
          ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textHeadingDark
                  : AppColors.textHeadingLight,
            ),
          ),
        ),
        if (isCompleted)
          Text(
            'Selesai',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.royalBlueLight : AppColors.royalBlueDark,
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF78350F).withValues(alpha: 0.45)
                  : const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isDark
                    ? const Color(0xFFFBBF24).withValues(alpha: 0.40)
                    : const Color(0xFFFDE68A),
              ),
            ),
            child: Text(
              'Berjalan',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color:
                    isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
              ),
            ),
          ),
      ],
    );
  }
}
