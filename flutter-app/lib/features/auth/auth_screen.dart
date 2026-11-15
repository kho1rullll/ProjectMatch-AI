import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/curved_header_clipper.dart';
import '../../core/widgets/server_config_sheet.dart';
import '../main/main_layout.dart';

class AuthScreen extends StatefulWidget {
  final bool initialIsRegister;

  const AuthScreen({super.key, this.initialIsRegister = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool _isRegister;

  // Login controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  bool _obscureLoginPassword = true;

  // Register controllers
  final _regNameController = TextEditingController();
  final _regNimController = TextEditingController();
  final _regProdiController = TextEditingController(
    text: 'D3 Teknik Informatika PSDKU Madiun UNS',
  );
  final _regAngkatanController = TextEditingController(text: '2025');
  final _regGithubController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPasswordController = TextEditingController();
  final _regConfirmPasswordController = TextEditingController();
  bool _obscureRegPassword = true;
  bool _obscureRegConfirmPassword = true;

  bool _isMorphingLoading = false;
  bool _isExpandingHeader = false;
  String? _errorMessage;
  bool _isNetworkError = false;

  @override
  void initState() {
    super.initState();
    _isRegister = widget.initialIsRegister;
  }

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _regNameController.dispose();
    _regNimController.dispose();
    _regProdiController.dispose();
    _regAngkatanController.dispose();
    _regGithubController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    _regConfirmPasswordController.dispose();
    super.dispose();
  }

  void _toggleAuthMode(bool toRegister) {
    if (_isMorphingLoading || _isExpandingHeader) return;
    setState(() {
      _isRegister = toRegister;
      _errorMessage = null;
      _isNetworkError = false;
    });
  }

  Future<void> _submitAuth() async {
    if (_isMorphingLoading || _isExpandingHeader) return;

    if (_isRegister) {
      if (_regNameController.text.trim().isEmpty ||
          _regNimController.text.trim().isEmpty ||
          _regGithubController.text.trim().isEmpty ||
          _regEmailController.text.trim().isEmpty ||
          _regPasswordController.text.isEmpty) {
        setState(() {
          _errorMessage = 'Harap lengkapi seluruh kolom pendaftaran.';
          _isNetworkError = false;
        });
        return;
      }
      if (!_regEmailController.text.contains('@')) {
        setState(() {
          _errorMessage = 'Format email tidak valid.';
          _isNetworkError = false;
        });
        return;
      }
      if (_regPasswordController.text.length < 6) {
        setState(() {
          _errorMessage = 'Kata sandi minimal terdiri dari 6 karakter.';
          _isNetworkError = false;
        });
        return;
      }
      if (_regPasswordController.text != _regConfirmPasswordController.text) {
        setState(() {
          _errorMessage = 'Password dan Konfirmasi Password tidak cocok.';
          _isNetworkError = false;
        });
        return;
      }
    } else {
      if (_loginEmailController.text.trim().isEmpty ||
          _loginPasswordController.text.isEmpty) {
        setState(() {
          _errorMessage = 'Email dan kata sandi wajib diisi.';
          _isNetworkError = false;
        });
        return;
      }
    }

    setState(() {
      _errorMessage = null;
      _isNetworkError = false;
      _isMorphingLoading = true;
    });

    try {
      if (_isRegister) {
        final angkatan = int.tryParse(_regAngkatanController.text.trim()) ?? 2025;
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

      if (!mounted) return;
      setState(() => _isExpandingHeader = true);
      await Future.delayed(const Duration(milliseconds: 340));
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 800),
          pageBuilder: (context, animation, secondaryAnimation) => const MainLayout(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            );
            return Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.headerPurpleGradient,
                  ),
                ),
                ClipPath(
                  clipper: BottomCircularRevealClipper(progress: curved.value),
                  child: child,
                ),
              ],
            );
          },
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isMorphingLoading = false;
        _isExpandingHeader = false;
        _errorMessage = e.message;
        _isNetworkError = e.isNetworkError;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isMorphingLoading = false;
        _isExpandingHeader = false;
        _errorMessage = e.toString();
        _isNetworkError = false;
      });
    }
  }

  void _showForgotPasswordHelp() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.borderInput,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Row(
              children: [
                const Icon(LucideIcons.shieldAlert, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Bantuan Lupa Kata Sandi',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  icon: const Icon(LucideIcons.x, size: 18, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Pada arsitektur keamanan ProjectMatch AI saat ini, reset kata sandi dilakukan langsung oleh Administrator Kampus melalui Panel Admin web.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: AppColors.textBodyLight,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Silakan hubungi Administrator pengelola ProjectMatch AI untuk meminta reset password akun mahasiswa Anda.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(sheetContext),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: AppColors.primarySolid,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
                child: Text(
                  'Mengerti',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topPadding = MediaQuery.of(context).padding.top;
    final double baseHeaderHeight = (_isRegister ? 186.0 : 210.0) + topPadding;
    final double headerHeight = _isExpandingHeader ? size.height * 0.48 : baseHeaderHeight;

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1A0736),
                  Color(0xFF2E1065),
                  Color(0xFF4C1D95),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          AnimatedPositioned(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeInOutCubic,
            top: headerHeight - 30,
            left: 0,
            right: 0,
            bottom: _isExpandingHeader ? -size.height * 0.35 : 0,
            child: ClipPath(
              clipper: WhiteSheetCurveClipper(curveDepth: 30),
              child: Container(
                color: Colors.white,
                child: AnimatedOpacity(
                  opacity: _isExpandingHeader ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 220),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 34),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 420),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              ...previousChildren,
                              if (currentChild != null) currentChild,
                            ],
                          );
                        },
                        transitionBuilder: (child, animation) {
                          final isReg = child.key == const ValueKey('register_form');
                          final tween = isReg
                              ? Tween<Offset>(
                                  begin: const Offset(1.0, 0.0),
                                  end: Offset.zero,
                                )
                              : Tween<Offset>(
                                  begin: const Offset(-1.0, 0.0),
                                  end: Offset.zero,
                                );
                          return SlideTransition(
                            position: tween.animate(animation),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: _isRegister
                            ? _buildRegisterForm(key: const ValueKey('register_form'))
                            : _buildLoginForm(key: const ValueKey('login_form')),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: topPadding + 18,
            left: 24,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Hero(
                                tag: 'brand_logo_hero',
                                child: BrandLogoIcon(size: BrandSize.sm),
                              ),
                              SizedBox(width: 8),
                              Hero(
                                tag: 'brand_title_hero',
                                child: BrandTitle(
                                  isDark: true,
                                  size: BrandSize.md,
                                  mainAxisSize: MainAxisSize.min,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: () => showServerConfigSheet(context),
                        borderRadius: BorderRadius.circular(999),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(LucideIcons.server, size: 13, color: AppColors.accentLimeGlow),
                              const SizedBox(width: 5),
                              Text(
                                'Server',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                AnimatedOpacity(
                  opacity: _isExpandingHeader ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _isRegister
                        ? Align(
                            key: const ValueKey('header_register'),
                            alignment: Alignment.centerLeft,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Registrasi Mahasiswa',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tautkan NIM & username GitHub publik Anda',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    color: const Color(0xFFE2D9F3),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Align(
                            key: const ValueKey('header_login'),
                            alignment: Alignment.centerLeft,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Selamat Datang Kembali!',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Masuk dengan akun Mahasiswa ProjectMatch AI',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.accentLimeGlow,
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
        ],
      ),
    );
  }

  Widget _buildLoginForm({required Key key}) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_errorMessage != null) ...[
          _buildErrorBanner(_errorMessage!),
          const SizedBox(height: 14),
        ],
        Text(
          'Email Mahasiswa',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textHeadingLight,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _loginEmailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: AppColors.textHeadingLight,
          ),
          decoration: const InputDecoration(
            prefixIcon: Icon(LucideIcons.mail, size: 17, color: AppColors.textMuted),
            hintText: 'nama@student.uns.ac.id',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Kata Sandi',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textHeadingLight,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _loginPasswordController,
          obscureText: _obscureLoginPassword,
          onSubmitted: (_) => _submitAuth(),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: AppColors.textHeadingLight,
          ),
          decoration: InputDecoration(
            prefixIcon: const Icon(LucideIcons.lock, size: 17, color: AppColors.textMuted),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureLoginPassword ? LucideIcons.eyeOff : LucideIcons.eye,
                size: 17,
                color: AppColors.textMuted,
              ),
              onPressed: () => setState(() => _obscureLoginPassword = !_obscureLoginPassword),
            ),
            hintText: 'Masukkan kata sandi',
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _showForgotPasswordHelp,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Lupa Sandi?',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryHeader,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _buildMorphingActionButton(
          label: 'Login',
          onTap: _submitAuth,
        ),
        const SizedBox(height: 20),

        // Current Server URL indicator pill
        ValueListenableBuilder<String>(
          valueListenable: ApiService.instance.baseUrl,
          builder: (context, url, _) {
            return InkWell(
              onTap: () => showServerConfigSheet(context),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.canvasLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.wifi, size: 15, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Backend FastAPI Aktif',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textHeadingLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Ubah',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryHeader,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 24),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Mahasiswa baru? ',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: AppColors.textBodyLight,
                ),
              ),
              TextButton(
                onPressed: () => _toggleAuthMode(true),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Daftar akun di sini',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryHeader,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm({required Key key}) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_errorMessage != null) ...[
          _buildErrorBanner(_errorMessage!),
          const SizedBox(height: 12),
        ],
        _staggeredField(
          index: 0,
          label: 'Nama Lengkap Mahasiswa',
          controller: _regNameController,
          hint: 'Contoh: Nama Lengkap',
          icon: LucideIcons.user,
        ),
        const SizedBox(height: 12),
        _staggeredField(
          index: 1,
          label: 'Nomor Induk Mahasiswa (NIM)',
          controller: _regNimController,
          hint: 'Contoh: V3925028',
          icon: LucideIcons.bookOpen,
        ),
        const SizedBox(height: 12),
        _staggeredField(
          index: 2,
          label: 'Program Studi',
          controller: _regProdiController,
          hint: 'D3 Teknik Informatika PSDKU Madiun UNS',
          icon: LucideIcons.graduationCap,
        ),
        const SizedBox(height: 12),
        _staggeredField(
          index: 3,
          label: 'Angkatan',
          controller: _regAngkatanController,
          hint: '2025',
          icon: LucideIcons.calendar,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        _staggeredField(
          index: 4,
          label: 'Username GitHub Publik',
          controller: _regGithubController,
          hint: 'Contoh: username-github',
          icon: LucideIcons.gitBranch,
        ),
        const SizedBox(height: 12),
        _staggeredField(
          index: 5,
          label: 'Email Mahasiswa',
          controller: _regEmailController,
          hint: 'nama@student.uns.ac.id',
          icon: LucideIcons.mail,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),
        _staggeredField(
          index: 6,
          label: 'Password',
          controller: _regPasswordController,
          hint: 'Minimal 6 karakter',
          icon: LucideIcons.lock,
          obscureText: _obscureRegPassword,
          onToggleObscure: () => setState(() => _obscureRegPassword = !_obscureRegPassword),
        ),
        const SizedBox(height: 12),
        _staggeredField(
          index: 7,
          label: 'Konfirmasi Password',
          controller: _regConfirmPasswordController,
          hint: 'Ulangi password Anda',
          icon: LucideIcons.lock,
          obscureText: _obscureRegConfirmPassword,
          onToggleObscure: () =>
              setState(() => _obscureRegConfirmPassword = !_obscureRegConfirmPassword),
        ),
        const SizedBox(height: 22),
        _buildMorphingActionButton(
          label: 'Daftar Akun',
          onTap: _submitAuth,
        ),
        const SizedBox(height: 18),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Sudah memiliki akun? ',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: AppColors.textBodyLight,
                ),
              ),
              TextButton(
                onPressed: () => _toggleAuthMode(false),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Masuk di sini',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryHeader,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _staggeredField({
    required int index,
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    VoidCallback? onToggleObscure,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textHeadingLight,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: AppColors.textHeadingLight,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 16, color: AppColors.textMuted),
            suffixIcon: onToggleObscure != null
                ? IconButton(
                    icon: Icon(
                      obscureText ? LucideIcons.eyeOff : LucideIcons.eye,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    onPressed: onToggleObscure,
                  )
                : null,
            hintText: hint,
          ),
        ),
      ],
    )
        .animate()
        .fadeIn(delay: (index * 35).ms, duration: 280.ms)
        .slideX(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildMorphingActionButton({
    required String label,
    required VoidCallback onTap,
  }) {
    final double fullWidth = (MediaQuery.of(context).size.width - 48).clamp(120.0, 600.0);
    final double targetWidth = _isMorphingLoading ? 52.0 : fullWidth;

    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        width: targetWidth,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.primarySolid,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.28),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            splashColor: AppColors.primary.withValues(alpha: 0.35),
            onTap: _isMorphingLoading ? null : onTap,
            child: Center(
              child: _isMorphingLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(LucideIcons.alertCircle, size: 16, color: AppColors.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFB91C1C),
                  ),
                ),
              ),
            ],
          ),
          if (_isNetworkError) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => showServerConfigSheet(context),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(LucideIcons.server, size: 13, color: AppColors.primaryHeader),
              label: Text(
                'Buka Pengaturan Server Backend →',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryHeader,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
