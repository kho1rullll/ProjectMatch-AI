import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/motion/app_routes.dart';
import '../../core/services/api_service.dart';
import '../../core/state/app_session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/curved_header_clipper.dart';
import '../../core/widgets/social_icons.dart';
import '../main/main_shell_screen.dart';

enum _AuthLoadingAction { primary, google, github }

/// Halaman Autentikasi Mahasiswa — Login (`03`) & Register (`04`) dalam 1 layar
/// dengan koreografi transisi **4 Fase Playful & Bouncy**:
/// - Logo `Hero(tag: 'app-logo')` + "ProjectMatch AI" di tengah atas TETAP DIAM
///   sebagai elemen jangkar selama perpindahan Login <-> Register.
/// - Fase 1 (~170 ms): isi lama mengecil (`1.0 -> 0.84`) + fade out (`easeInBack`).
/// - Fase 2 (~200 ms): kartu putih meluncur turun keluar layar (`easeInCubic`).
/// - Fase 3 (~230 ms): tukar state `_isRegister` & reset scroll saat kartu di
///   bawah, lalu luncurkan kartu putih naik kembali (`easeOutCubic`).
/// - Fase 4 (~320 ms): isi baru muncul bouncy stagger (`0.82 -> 1.0`,
///   `easeOutBack`) dari atas ke bawah dalam 4 interval bertahap.
/// - Mode Login: Email, Kata Sandi, Lupa Kata Sandi?, Masuk, Google & GitHub,
///   info Admin Kampus (tanpa bagian Koneksi Sistem).
/// - Mode Register: seluruh kolom pendaftaran dalam ukuran kartu yang sama
///   menggunakan `SingleChildScrollView` + `Scrollbar` tipis + fade halus di
///   tepi bawah, serta sticky footer tombol "Daftar sebagai Mahasiswa".
class AuthScreen extends StatefulWidget {
  final bool initialIsRegister;
  final bool animateEntryFromOnboarding;

  const AuthScreen({
    super.key,
    this.initialIsRegister = false,
    this.animateEntryFromOnboarding = false,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with TickerProviderStateMixin {
  late bool _isRegister;

  // Koreografi transisi 4 fase (Login <-> Register)
  late final AnimationController _cardController;
  late final CurvedAnimation _cardCurvedAnimation;
  late final Animation<Offset> _cardSlideAnimation;
  late final AnimationController _contentController;
  bool _isSwitchingMode = false;
  bool _isExitingContent = false;

  // Login controllers
  final _loginScrollController = ScrollController();
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  bool _obscureLoginPassword = true;

  // Register controllers
  final _registerScrollController = ScrollController();
  final _regNameController = TextEditingController();
  final _regNimController = TextEditingController();
  final _regAngkatanController = TextEditingController(text: '2025');
  final _regProdiController = TextEditingController(
    text: 'D3 Teknik Informatika PSDKU Madiun UNS',
  );
  final _regGithubController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPasswordController = TextEditingController();
  final _regConfirmPasswordController = TextEditingController();
  bool _obscureRegPassword = true;
  bool _obscureRegConfirmPassword = true;

  _AuthLoadingAction? _loadingAction;
  bool _sheetRevealed = true;
  bool _isTransitioningToHome = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _isRegister = widget.initialIsRegister;

    // 1.0 = kartu putih di posisi siap tampil (Offset.zero)
    // 0.0 = kartu putih berada di bawah luar layar (Offset(0, 1.05))
    _cardController = AnimationController(
      vsync: this,
      value: 1.0,
      duration: const Duration(milliseconds: 230),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _cardCurvedAnimation = CurvedAnimation(
      parent: _cardController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 1.05),
      end: Offset.zero,
    ).animate(_cardCurvedAnimation);

    // 1.0 = isi tampil penuh siap digunakan saat layar pertama kali dibuka
    // 0.0 = isi tersembunyi (selesai zoom-out / sebelum stagger zoom-in)
    _contentController = AnimationController(
      vsync: this,
      value: 1.0,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 170),
    );

    if (widget.animateEntryFromOnboarding) {
      _sheetRevealed = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _sheetRevealed = true);
      });
    }
  }

  @override
  void dispose() {
    _cardCurvedAnimation.dispose();
    _cardController.dispose();
    _contentController.dispose();
    _loginScrollController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerScrollController.dispose();
    _regNameController.dispose();
    _regNimController.dispose();
    _regAngkatanController.dispose();
    _regProdiController.dispose();
    _regGithubController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    _regConfirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isBusy =>
      _loadingAction != null || _isTransitioningToHome || _isSwitchingMode;

  Future<void> _toggleAuthMode(bool toRegister) async {
    if (_isBusy || _isSwitchingMode || _isRegister == toRegister) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isSwitchingMode = true;
      _isExitingContent = true;
    });

    try {
      // Fase 1 — Isi lama Zoom Out + Fade Out lucu (~170 ms, Curves.easeInBack)
      await _contentController.reverse(from: 1.0);
      if (!mounted) return;

      // Fase 2 — Kartu putih meluncur turun keluar layar (~200 ms, Curves.easeInCubic)
      await _cardController.reverse(from: 1.0);
      if (!mounted) return;

      // Fase 3 — Ganti state & reset scroll ke 0 saat kartu tidak terlihat,
      // lalu luncurkan kartu putih naik kembali (~230 ms, Curves.easeOutCubic)
      if (_loginScrollController.hasClients) {
        _loginScrollController.jumpTo(0);
      }
      if (_registerScrollController.hasClients) {
        _registerScrollController.jumpTo(0);
      }

      setState(() {
        _isRegister = toRegister;
        _errorMessage = null;
        _isExitingContent = false;
      });

      await _cardController.forward(from: 0.0);
      if (!mounted) return;

      // Fase 4 — Isi baru Zoom In bouncy stagger (~320 ms, Curves.easeOutBack)
      await _contentController.forward(from: 0.0);
    } finally {
      if (mounted) {
        setState(() {
          _isSwitchingMode = false;
          _isExitingContent = false;
        });
      }
    }
  }

  /// Membungkus grup elemen konten dengan animasi Zoom Out (Fase 1, `easeInBack`)
  /// dan Bouncy Stagger Zoom In (Fase 4, `easeOutBack`) memakai [_contentController].
  Widget _buildPopGroup({
    required double begin,
    required double end,
    required Widget child,
    Alignment alignment = Alignment.center,
  }) {
    return AnimatedBuilder(
      animation: _contentController,
      child: RepaintBoundary(child: child),
      builder: (context, animatedChild) {
        final double scale;
        final double opacity;

        if (_isExitingContent) {
          // Fase 1: scale 1.0 -> 0.84, opacity 1.0 -> 0.0 (Curves.easeInBack)
          final exitProgress = (1.0 - _contentController.value).clamp(0.0, 1.0);
          final curved = Curves.easeInBack.transform(exitProgress);
          scale = 1.0 - (0.16 * curved);
          opacity = (1.0 - curved).clamp(0.0, 1.0);
        } else {
          // Fase 4: scale 0.82 -> 1.0, opacity 0.0 -> 1.0 (stagger + Curves.easeOutBack)
          final t = _contentController.value;
          final localT = ((t - begin) / (end - begin)).clamp(0.0, 1.0);
          final curved = Curves.easeOutBack.transform(localT);
          scale = 0.82 + (0.18 * curved);
          opacity = curved.clamp(0.0, 1.0);
        }

        return Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            alignment: alignment,
            child: animatedChild,
          ),
        );
      },
    );
  }

  Future<void> _submitAuth({
    _AuthLoadingAction action = _AuthLoadingAction.primary,
  }) async {
    if (_isBusy) return;
    FocusScope.of(context).unfocus();

    if (AppConfig.useMockMode) {
      setState(() {
        _errorMessage = null;
        _loadingAction = action;
      });

      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;

      await AppSessionController.instance.completeLogin(
        githubUsername: _isRegister ? _regGithubController.text : null,
      );
      if (!mounted) return;

      await _runTransitionToHome();
      return;
    }

    // Mode Backend Asli (`useMockMode == false`)
    if (action != _AuthLoadingAction.primary) {
      final provider =
          action == _AuthLoadingAction.google ? 'google' : 'github';
      setState(() {
        _errorMessage = null;
        _loadingAction = action;
      });
      try {
        final authUrl = await ApiService.instance.getOAuthAuthorizationUrl(
          provider,
          client: 'mobile',
        );
        if (!mounted) return;
        final uri = Uri.tryParse(authUrl);
        if (uri == null) {
          setState(() {
            _loadingAction = null;
            _errorMessage = 'URL otorisasi OAuth dari server tidak valid.';
          });
          return;
        }
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (!mounted) return;
        setState(() {
          _loadingAction = null;
          if (!launched) {
            _errorMessage =
                'Gagal membuka browser untuk login ${provider == 'google' ? 'Google' : 'GitHub'}.';
          }
        });
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() {
          _loadingAction = null;
          _errorMessage = e.message;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _loadingAction = null;
          _errorMessage = e.toString();
        });
      }
      return;
    }

    if (_isRegister) {
      if (_regNameController.text.trim().isEmpty ||
          _regNimController.text.trim().isEmpty ||
          _regGithubController.text.trim().isEmpty ||
          _regEmailController.text.trim().isEmpty ||
          _regPasswordController.text.isEmpty) {
        setState(() {
          _errorMessage = 'Harap lengkapi seluruh kolom pendaftaran.';
        });
        return;
      }
      if (!_regEmailController.text.contains('@')) {
        setState(() => _errorMessage = 'Format email tidak valid.');
        return;
      }
      if (_regPasswordController.text.length < 6) {
        setState(
          () => _errorMessage = 'Kata sandi minimal terdiri dari 6 karakter.',
        );
        return;
      }
      if (_regPasswordController.text != _regConfirmPasswordController.text) {
        setState(
          () => _errorMessage = 'Password dan Konfirmasi Password tidak cocok.',
        );
        return;
      }
    } else {
      if (_loginEmailController.text.trim().isEmpty ||
          _loginPasswordController.text.isEmpty) {
        setState(() {
          _errorMessage = 'Email dan kata sandi wajib diisi.';
        });
        return;
      }
    }

    setState(() {
      _errorMessage = null;
      _loadingAction = action;
    });

    try {
      if (_isRegister) {
        final angkatan =
            int.tryParse(_regAngkatanController.text.trim()) ?? 2025;
        await ApiService.instance.register(
          email: _regEmailController.text.trim(),
          password: _regPasswordController.text,
          fullName: _regNameController.text.trim(),
          nim: _regNimController.text.trim(),
          githubUsername: _regGithubController.text.trim(),
          programStudi: _regProdiController.text.trim().isEmpty
              ? 'D3 Teknik Informatika PSDKU Madiun UNS'
              : _regProdiController.text.trim(),
          angkatan: angkatan,
        );
      } else {
        await ApiService.instance.login(
          _loginEmailController.text.trim(),
          _loginPasswordController.text,
        );
      }

      await AppSessionController.instance.completeLogin(
        githubUsername: _isRegister ? _regGithubController.text : null,
      );
      if (!mounted) return;
      await _runTransitionToHome();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingAction = null;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingAction = null;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _runTransitionToHome() async {
    if (!mounted) return;
    setState(() {
      _isTransitioningToHome = true;
    });

    // Navigasi langsung dengan overlap fade-in agar background Royal Blue tetap
    // kontinu dan tidak pernah muncul layar putih kosong di antara Login -> Beranda.
    const Widget destination = MainShellScreen(
      animateNavbarEntrance: true,
      skipInitialSkeleton: true,
    );

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 480),
        reverseTransitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, __, ___) => destination,
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.90, curve: Curves.easeInOutCubic),
          );
          return FadeTransition(
            opacity: curved,
            child: child,
          );
        },
      ),
    );
  }

  void _showForgotPasswordHelp() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;

    showAppBottomSheet<void>(
      context: context,
      contentPadding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.shieldAlert,
                size: 20,
                color: isDark ? AppColors.royalBlueLight : AppColors.royalBlue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Bantuan Lupa Kata Sandi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: headingColor,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(sheetContext),
                icon: Icon(
                  LucideIcons.x,
                  size: 18,
                  color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Reset kata sandi akun mahasiswa dikelola langsung oleh Administrator Kampus melalui Panel Admin web ProjectMatch AI.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: bodyColor,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color:
                  isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: (isDark
                        ? AppColors.royalBlueLight
                        : AppColors.royalBlueDark)
                    .withValues(alpha: 0.22),
              ),
            ),
            child: Text(
              'Silakan hubungi Admin Kampus dengan menyertakan NIM dan email @student.uns.ac.id Anda untuk reset kata sandi.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color:
                    isDark ? AppColors.royalBlueLight : AppColors.royalBlueDark,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(sheetContext),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text('Mengerti'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    final topPadding = media.padding.top;
    final scaffoldBg =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final sheetBg = isDark ? AppColors.cardDark : Colors.white;

    // Tinggi header IDENTIK antara Login & Register (sesuai FigCraft: y=204)
    final double headerTotalHeight = topPadding + 162;

    return Scaffold(
      backgroundColor: const Color(0xFF1D4ED8),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ===================================================================
          // ROYAL BLUE BACKGROUND (Kontinu saat transisi ke Beranda)
          // ===================================================================
          Positioned.fill(
            child: RepaintBoundary(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.figCraftRoyalGradient,
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -56,
                      top: -72,
                      child: IgnorePointer(
                        child: Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                const Color(0xFF60A5FA).withValues(alpha: 0.18),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -64,
                      top: 120,
                      child: IgnorePointer(
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                    ),
                    // Lengkungan bawah halus untuk kontinuitas header
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -1,
                      height: 36,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 220),
                        opacity: _isTransitioningToHome ? 1.0 : 0.0,
                        child: ClipPath(
                          clipper: WhiteSheetCurveClipper(curveDepth: 28),
                          child: Container(color: scaffoldBg),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ===================================================================
          // FIXED HEADER + FIXED-SIZE WHITE CARD SHEET
          // ===================================================================
          Column(
            children: [
              // Fixed Header Region
              SizedBox(
                height: headerTotalHeight,
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 0),
                  child: Column(
                    children: [
                      // Top Row: Back (Left) | Hero Logo + Brand (Center Fixed) | Badge (Right)
                      SizedBox(
                        height: 34,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Left: Back Glass Button (Register only, Fase 1 & 4 Group 1)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 180),
                                opacity: _isTransitioningToHome ? 0.0 : 1.0,
                                child: _buildPopGroup(
                                  begin: 0.0,
                                  end: 0.55,
                                  child: _isRegister
                                      ? Material(
                                          key: const ValueKey('reg_back_btn'),
                                          color: Colors.white
                                              .withValues(alpha: 0.14),
                                          shape: const CircleBorder(),
                                          child: InkWell(
                                            onTap: _isBusy
                                                ? null
                                                : () => _toggleAuthMode(false),
                                            customBorder: const CircleBorder(),
                                            child: Container(
                                              width: 32,
                                              height: 32,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.30),
                                                ),
                                              ),
                                              child: const Icon(
                                                LucideIcons.chevronLeft,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        )
                                      : const SizedBox(
                                          key: ValueKey('login_no_back'),
                                          width: 32,
                                          height: 32,
                                        ),
                                ),
                              ),
                            ),

                            // Center: STATIONARY Logo Hero + Brand Text (Elemen Jangkar)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Hero(
                                  tag: kAppLogoHeroTag,
                                  flightShuttleBuilder:
                                      appLogoHeroFlightShuttleBuilder,
                                  child: AppLogoMark(size: 32, borderRadius: 8),
                                ),
                                const SizedBox(width: 8),
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 180),
                                  opacity: _isTransitioningToHome ? 0.0 : 1.0,
                                  child: Text(
                                    'ProjectMatch AI',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Right: Badge "Mahasiswa" (Register only, Fase 1 & 4 Group 1)
                            Align(
                              alignment: Alignment.centerRight,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 180),
                                opacity: _isTransitioningToHome ? 0.0 : 1.0,
                                child: _buildPopGroup(
                                  begin: 0.0,
                                  end: 0.55,
                                  child: _isRegister
                                      ? Container(
                                          key: const ValueKey('reg_role_pill'),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 13,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.30),
                                            ),
                                          ),
                                          child: Text(
                                            'Mahasiswa',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        )
                                      : const SizedBox(
                                          key: ValueKey('login_no_pill'),
                                          width: 84,
                                          height: 24,
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Header Title & Subtitle (Fase 1 & 4 Group 1: Interval 0.0 - 0.55)
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: _isTransitioningToHome ? 0.0 : 1.0,
                        child: _buildPopGroup(
                          begin: 0.0,
                          end: 0.55,
                          child: _isRegister
                              ? Column(
                                  key: const ValueKey('header_register_copy'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'Registrasi Mahasiswa',
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.4,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Tautkan NIM & username GitHub publik Anda',
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        color: const Color(0xFFDBEAFE),
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  key: const ValueKey('header_login_copy'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'Selamat Datang Kembali',
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.5,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Masuk dengan akun Mahasiswa ProjectMatch AI',
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        color: const Color(0xFFDBEAFE),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ===============================================================
              // WHITE CARD CONTAINER (Fase 2 Turun & Fase 3 Naik dari Bawah)
              // ===============================================================
              Expanded(
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  offset: !_sheetRevealed
                      ? const Offset(0, 0.10)
                      : Offset.zero,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    opacity: !_sheetRevealed ? 0.0 : 1.0,
                    child: SlideTransition(
                      position: _cardSlideAnimation,
                      child: RepaintBoundary(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: sheetBg,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(32),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0F172A).withValues(
                                  alpha: isDark ? 0.35 : 0.10,
                                ),
                                blurRadius: 24,
                                offset: const Offset(0, -6),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: IgnorePointer(
                            ignoring: _isSwitchingMode,
                            child: _isRegister
                                ? _buildRegisterSheetContent(
                                    key: const ValueKey('sheet_register'),
                                    isDark: isDark,
                                    sheetBg: sheetBg,
                                  )
                                : _buildLoginSheetContent(
                                    key: const ValueKey('sheet_login'),
                                    isDark: isDark,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // MODE LOGIN (`03 - Login Mahasiswa`)
  // ===========================================================================
  Widget _buildLoginSheetContent({
    required Key key,
    required bool isDark,
  }) {
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final accentBlue =
        isDark ? AppColors.royalBlueLight : AppColors.royalBlueDark;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return SingleChildScrollView(
      key: key,
      controller: _loginScrollController,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(24, 28, 24, bottomInset + 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Group 2 (Interval 0.12 - 0.72): Judul kartu & baris kolom input
          _buildPopGroup(
            begin: 0.12,
            end: 0.72,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Row: Masuk Akun + Mahasiswa Pill
                Row(
                  children: [
                    Text(
                      'Masuk Akun',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: headingColor,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.royalBlueSoftDark
                            : AppColors.royalBlueSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Mahasiswa',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: accentBlue,
                        ),
                      ),
                    ),
                  ],
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  _buildErrorBanner(_errorMessage!, isDark: isDark),
                ],

                const SizedBox(height: 22),

                // Email Kampus / NIM
                _FieldLabel('Email Kampus / NIM', isDark: isDark),
                const SizedBox(height: 8),
                _AuthInputBox(
                  controller: _loginEmailController,
                  hint: 'nama@student.uns.ac.id',
                  icon: LucideIcons.mail,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  borderRadius: 16,
                  height: 48,
                  isDark: isDark,
                ),

                const SizedBox(height: 16),

                // Kata Sandi
                _FieldLabel('Kata Sandi', isDark: isDark),
                const SizedBox(height: 8),
                _AuthInputBox(
                  controller: _loginPasswordController,
                  hint: 'Masukkan kata sandi',
                  icon: LucideIcons.lock,
                  obscureText: _obscureLoginPassword,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submitAuth(),
                  borderRadius: 16,
                  height: 48,
                  isDark: isDark,
                  suffix: IconButton(
                    onPressed: () => setState(
                      () => _obscureLoginPassword = !_obscureLoginPassword,
                    ),
                    icon: Icon(
                      _obscureLoginPassword
                          ? LucideIcons.eyeOff
                          : LucideIcons.eye,
                      size: 18,
                      color: bodyColor,
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _isBusy ? null : _showForgotPasswordHelp,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Lupa Kata Sandi?',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: accentBlue,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Group 3 (Interval 0.28 - 0.88): Tombol utama & opsi Google/GitHub
          _buildPopGroup(
            begin: 0.28,
            end: 0.88,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Primary CTA: Masuk
                _PrimaryAuthButton(
                  label: 'Masuk',
                  height: 52,
                  backgroundColor: primaryBlue,
                  isLoading: _loadingAction == _AuthLoadingAction.primary,
                  onPressed: _isBusy ? null : () => _submitAuth(),
                ),

                const SizedBox(height: 22),

                // Social Divider
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        height: 1,
                        color: isDark
                            ? AppColors.borderDark
                            : const Color(0xFF0F172A).withValues(alpha: 0.10),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'atau masuk dengan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: mutedColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        height: 1,
                        color: isDark
                            ? AppColors.borderDark
                            : const Color(0xFF0F172A).withValues(alpha: 0.10),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Social Buttons: Google & GitHub
                Row(
                  children: [
                    Expanded(
                      child: _SocialAuthButton(
                        label: 'Google',
                        icon: const GoogleLogoIcon(size: 18),
                        isLoading: _loadingAction == _AuthLoadingAction.google,
                        isDark: isDark,
                        onPressed: _isBusy
                            ? null
                            : () =>
                                _submitAuth(action: _AuthLoadingAction.google),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SocialAuthButton(
                        label: 'GitHub',
                        icon: GithubLogoIcon(
                          size: 18,
                          color: headingColor,
                        ),
                        isLoading: _loadingAction == _AuthLoadingAction.github,
                        isDark: isDark,
                        onPressed: _isBusy
                            ? null
                            : () =>
                                _submitAuth(action: _AuthLoadingAction.github),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Group 4 (Interval 0.42 - 1.0): Catatan info & teks link bawah
          _buildPopGroup(
            begin: 0.42,
            end: 1.0,
            child: Column(
              children: [
                // Admin Help Info Strip
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.royalBlueSoftDark
                        : AppColors.royalBlueSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: accentBlue.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.info,
                        size: 15,
                        color: accentBlue,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Reset kata sandi dikelola langsung oleh Admin Kampus',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: bodyColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Footer Link: Belum punya akun? Daftar
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Belum punya akun? ',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: bodyColor,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _toggleAuthMode(true),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 4,
                        ),
                        child: Text(
                          'Daftar',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: accentBlue,
                          ),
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
    );
  }

  // ===========================================================================
  // MODE REGISTER (`04 - Register Mahasiswa`)
  // ===========================================================================
  Widget _buildRegisterSheetContent({
    required Key key,
    required bool isDark,
    required Color sheetBg,
  }) {
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final accentBlue =
        isDark ? AppColors.royalBlueLight : AppColors.royalBlueDark;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Column(
      key: key,
      children: [
        // Scrollable Register Inputs with Thin Scrollbar + Bottom Soft Fade
        Expanded(
          child: Stack(
            children: [
              RawScrollbar(
                controller: _registerScrollController,
                thumbVisibility: !_isSwitchingMode,
                trackVisibility: !_isSwitchingMode,
                thickness: 4,
                radius: const Radius.circular(999),
                trackRadius: const Radius.circular(999),
                mainAxisMargin: 10,
                crossAxisMargin: 6,
                thumbColor: isDark
                    ? const Color(0xFF64748B)
                    : const Color(0xFF64748B).withValues(alpha: 0.55),
                trackColor: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : const Color(0xFF0F172A).withValues(alpha: 0.06),
                child: SingleChildScrollView(
                  controller: _registerScrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 20, 22, 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Group 2 (Interval 0.12 - 0.72): Seluruh kolom input pendaftaran
                      _buildPopGroup(
                        begin: 0.12,
                        end: 0.72,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_errorMessage != null) ...[
                              _buildErrorBanner(_errorMessage!, isDark: isDark),
                              const SizedBox(height: 12),
                            ],

                            // Nama Lengkap Mahasiswa
                            _FieldLabel(
                              'Nama Lengkap Mahasiswa',
                              isDark: isDark,
                            ),
                            const SizedBox(height: 6),
                            _AuthInputBox(
                              controller: _regNameController,
                              hint: 'Contoh: Nama Lengkap',
                              icon: LucideIcons.user,
                              textInputAction: TextInputAction.next,
                              borderRadius: 12,
                              height: 42,
                              fontSize: 12.5,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 12),

                            // Row: NIM + Angkatan
                            Row(
                              children: [
                                Expanded(
                                  flex: 21,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _FieldLabel('NIM', isDark: isDark),
                                      const SizedBox(height: 6),
                                      _AuthInputBox(
                                        controller: _regNimController,
                                        hint: 'Contoh: V3925028',
                                        icon: LucideIcons.bookOpen,
                                        textInputAction: TextInputAction.next,
                                        borderRadius: 12,
                                        height: 42,
                                        fontSize: 12.5,
                                        isDark: isDark,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 12,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _FieldLabel('Angkatan', isDark: isDark),
                                      const SizedBox(height: 6),
                                      _AuthInputBox(
                                        controller: _regAngkatanController,
                                        hint: '2025',
                                        icon: LucideIcons.calendar,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.next,
                                        borderRadius: 12,
                                        height: 42,
                                        fontSize: 12.5,
                                        isDark: isDark,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Program Studi
                            _FieldLabel('Program Studi', isDark: isDark),
                            const SizedBox(height: 6),
                            _AuthInputBox(
                              controller: _regProdiController,
                              hint: 'D3 Teknik Informatika PSDKU Madiun UNS',
                              icon: LucideIcons.graduationCap,
                              textInputAction: TextInputAction.next,
                              borderRadius: 12,
                              height: 42,
                              fontSize: 12.5,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 12),

                            // Username GitHub Publik + "Sinkron AI" helper
                            Row(
                              children: [
                                Expanded(
                                  child: _FieldLabel(
                                    'Username GitHub Publik',
                                    isDark: isDark,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Sinkron AI',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: accentBlue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            _AuthInputBox(
                              controller: _regGithubController,
                              hint: 'Contoh: username-github',
                              icon: LucideIcons.gitBranch,
                              textInputAction: TextInputAction.next,
                              borderRadius: 12,
                              height: 42,
                              fontSize: 12.5,
                              highlightedBlue: true,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 12),

                            // Email Mahasiswa
                            _FieldLabel('Email Mahasiswa', isDark: isDark),
                            const SizedBox(height: 6),
                            _AuthInputBox(
                              controller: _regEmailController,
                              hint: 'nama@student.uns.ac.id',
                              icon: LucideIcons.mail,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              borderRadius: 12,
                              height: 42,
                              fontSize: 12.5,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 12),

                            // Password
                            _FieldLabel('Password', isDark: isDark),
                            const SizedBox(height: 6),
                            _AuthInputBox(
                              controller: _regPasswordController,
                              hint: 'Minimal 6 karakter',
                              icon: LucideIcons.lock,
                              obscureText: _obscureRegPassword,
                              textInputAction: TextInputAction.next,
                              borderRadius: 12,
                              height: 42,
                              fontSize: 12.5,
                              isDark: isDark,
                              suffix: IconButton(
                                onPressed: () => setState(
                                  () => _obscureRegPassword =
                                      !_obscureRegPassword,
                                ),
                                icon: Icon(
                                  _obscureRegPassword
                                      ? LucideIcons.eyeOff
                                      : LucideIcons.eye,
                                  size: 16,
                                  color: bodyColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Konfirmasi Password
                            _FieldLabel('Konfirmasi Password', isDark: isDark),
                            const SizedBox(height: 6),
                            _AuthInputBox(
                              controller: _regConfirmPasswordController,
                              hint: 'Ulangi password Anda',
                              icon: LucideIcons.lock,
                              obscureText: _obscureRegConfirmPassword,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _submitAuth(),
                              borderRadius: 12,
                              height: 42,
                              fontSize: 12.5,
                              isDark: isDark,
                              suffix: IconButton(
                                onPressed: () => setState(
                                  () => _obscureRegConfirmPassword =
                                      !_obscureRegConfirmPassword,
                                ),
                                icon: Icon(
                                  _obscureRegConfirmPassword
                                      ? LucideIcons.eyeOff
                                      : LucideIcons.eye,
                                  size: 16,
                                  color: bodyColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Group 4 (Interval 0.42 - 1.0): GitHub AI Info Strip
                      _buildPopGroup(
                        begin: 0.42,
                        end: 1.0,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.royalBlueSoftDark
                                : AppColors.royalBlueSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: accentBlue.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.sparkles,
                                size: 13,
                                color: accentBlue,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Minat & skill dipetakan otomatis dari GitHub publik Anda',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: accentBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Soft Bottom Edge Fade Overlay
              Positioned(
                left: 0,
                right: 12,
                bottom: 0,
                height: 48,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          sheetBg.withValues(alpha: 0.0),
                          sheetBg.withValues(alpha: 0.85),
                          sheetBg,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Sticky Footer (Group 3: Primary CTA, Group 4: Link bawah)
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 18),
          color: sheetBg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Group 3 (Interval 0.28 - 0.88): Tombol utama Daftar
              _buildPopGroup(
                begin: 0.28,
                end: 0.88,
                child: _PrimaryAuthButton(
                  label: 'Daftar sebagai Mahasiswa',
                  height: 48,
                  backgroundColor: primaryBlue,
                  isLoading: _loadingAction == _AuthLoadingAction.primary,
                  onPressed: _isBusy ? null : () => _submitAuth(),
                ),
              ),
              const SizedBox(height: 14),
              // Group 4 (Interval 0.42 - 1.0): Teks link bawah
              _buildPopGroup(
                begin: 0.42,
                end: 1.0,
                child: Row(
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
                      onTap: () => _toggleAuthMode(false),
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
                            color: accentBlue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner(String message, {required bool isDark}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.circleAlert, size: 16, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFFFCA5A5) : AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final bool isDark;

  const _FieldLabel(this.text, {required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight,
      ),
    );
  }
}

class _AuthInputBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final double borderRadius;
  final double height;
  final double fontSize;
  final bool highlightedBlue;
  final bool isDark;
  final Widget? suffix;

  const _AuthInputBox({
    required this.controller,
    required this.hint,
    required this.icon,
    required this.borderRadius,
    required this.height,
    required this.isDark,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.fontSize = 13.5,
    this.highlightedBlue = false,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final accentBlue =
        isDark ? AppColors.royalBlueLight : AppColors.royalBlueDark;
    final fillColor = highlightedBlue
        ? (isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft)
        : (isDark ? AppColors.surfaceDarkElevated : AppColors.backgroundLight);
    final borderColor = highlightedBlue
        ? accentBlue.withValues(alpha: 0.35)
        : (isDark
            ? AppColors.borderDark
            : const Color(0xFF0F172A).withValues(alpha: 0.12));
    final iconColor = highlightedBlue
        ? accentBlue
        : (isDark ? AppColors.textBodyDark : AppColors.textBodyLight);

    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        style: GoogleFonts.plusJakartaSans(
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          color:
              isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: fillColor,
          isDense: true,
          hintText: hint,
          hintStyle: GoogleFonts.plusJakartaSans(
            fontSize: fontSize,
            color: isDark ? AppColors.textMutedDark : const Color(0xFF526074),
          ),
          prefixIcon: Icon(icon, size: 16, color: iconColor),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 42,
            minHeight: 40,
          ),
          suffixIcon: suffix,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 11,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: borderColor, width: 1.0),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: borderColor, width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(
              color: isDark ? AppColors.royalBlueLight : AppColors.royalBlue,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _PrimaryAuthButton extends StatelessWidget {
  final String label;
  final double height;
  final Color backgroundColor;
  final bool isLoading;
  final VoidCallback? onPressed;

  const _PrimaryAuthButton({
    required this.label,
    required this.height,
    required this.backgroundColor,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          disabledBackgroundColor: backgroundColor.withValues(alpha: 0.78),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: isLoading
              ? const SizedBox(
                  key: ValueKey('btn_spinner'),
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  label,
                  key: ValueKey('btn_label_$label'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}

class _SocialAuthButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final bool isLoading;
  final bool isDark;
  final VoidCallback? onPressed;

  const _SocialAuthButton({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.isDark,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final textColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final borderColor =
        isDark ? AppColors.borderDark : const Color(0xFFCBD5E1);

    return SizedBox(
      height: 50,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor:
              isDark ? AppColors.surfaceDarkElevated : Colors.white,
          foregroundColor: textColor,
          side: BorderSide(color: borderColor, width: 1.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: isLoading
              ? SizedBox(
                  key: ValueKey('social_spinner_$label'),
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark ? AppColors.royalBlueLight : AppColors.royalBlue,
                    ),
                  ),
                )
              : Row(
                  key: ValueKey('social_content_$label'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    const SizedBox(width: 9),
                    Text(
                      label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
