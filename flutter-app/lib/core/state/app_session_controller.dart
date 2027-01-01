import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../services/api_service.dart';

/// State controller global untuk sesi lokal mahasiswa ProjectMatch AI.
///
/// Menyimpan status autentikasi, onboarding, koneksi GitHub, dan jumlah
/// notifikasi belum dibaca secara persisten menggunakan [SharedPreferences].
class AppSessionController extends ChangeNotifier {
  AppSessionController._();

  static final AppSessionController instance = AppSessionController._();

  @visibleForTesting
  AppSessionController.testable({
    bool isLoggedIn = false,
    bool hasSeenOnboarding = false,
    bool isGithubConnected = true,
    String githubUsername = defaultGithubUsername,
    int unreadNotifications = defaultUnreadNotifications,
  })  : _isLoggedIn = isLoggedIn,
        _hasSeenOnboarding = hasSeenOnboarding,
        _isGithubConnected = isGithubConnected,
        _githubUsername = githubUsername,
        _unreadNotifications = unreadNotifications;

  static const String defaultGithubUsername = 'rafipratama';
  static const int defaultUnreadNotifications = 3;

  static const String _isLoggedInKey = 'pm_session_is_logged_in';
  static const String _hasSeenOnboardingKey = 'pm_session_has_seen_onboarding';
  static const String _isGithubConnectedKey = 'pm_session_is_github_connected';
  static const String _githubUsernameKey = 'pm_session_github_username';
  static const String _unreadNotificationsKey =
      'pm_session_unread_notifications';

  SharedPreferences? _prefs;
  Future<void>? _initFuture;

  bool _isLoggedIn = false;
  bool _hasSeenOnboarding = false;
  bool _isGithubConnected = true;
  String _githubUsername = defaultGithubUsername;
  int _unreadNotifications = defaultUnreadNotifications;
  bool _initialized = false;

  bool get isLoggedIn => _isLoggedIn;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isGithubConnected => _isGithubConnected;
  String get githubUsername => _githubUsername;
  int get unreadNotifications => _unreadNotifications;
  bool get isInitialized => _initialized;

  /// Memuat seluruh state sesi tersimpan dari [SharedPreferences] secara aman
  /// dengan try-catch agar aplikasi tidak pernah freeze saat cold start/reopen.
  Future<void> init() async {
    if (_initFuture != null) {
      return _initFuture;
    }
    _initFuture = _performInit();
    try {
      await _initFuture;
    } finally {
      _initFuture = null;
    }
  }

  Future<void> _performInit() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      _isLoggedIn = _prefs?.getBool(_isLoggedInKey) ?? false;
      _hasSeenOnboarding = _prefs?.getBool(_hasSeenOnboardingKey) ?? false;
      _isGithubConnected = _prefs?.getBool(_isGithubConnectedKey) ?? true;
      final savedGithub = _prefs?.getString(_githubUsernameKey);
      if (!_isGithubConnected &&
          savedGithub != null &&
          savedGithub.trim().isEmpty) {
        _githubUsername = '';
      } else {
        _githubUsername = (savedGithub != null && savedGithub.trim().isNotEmpty)
            ? savedGithub.trim()
            : defaultGithubUsername;
      }
      _unreadNotifications =
          _prefs?.getInt(_unreadNotificationsKey) ?? defaultUnreadNotifications;
    } catch (_) {
      // Fallback aman mempertahankan state lokal agar Splash tidak freeze.
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<SharedPreferences?> _ensurePrefs() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      return _prefs;
    } catch (_) {
      return null;
    }
  }

  Future<void> setLoggedIn(bool value) async {
    if (_isLoggedIn == value) return;
    _isLoggedIn = value;
    notifyListeners();
    final prefs = await _ensurePrefs();
    try {
      await prefs?.setBool(_isLoggedInKey, value);
    } catch (_) {}
  }

  Future<void> setHasSeenOnboarding(bool value) async {
    if (_hasSeenOnboarding == value) return;
    _hasSeenOnboarding = value;
    notifyListeners();
    final prefs = await _ensurePrefs();
    try {
      await prefs?.setBool(_hasSeenOnboardingKey, value);
    } catch (_) {}
  }

  Future<void> setGithubConnected(bool value) async {
    if (_isGithubConnected == value) return;
    _isGithubConnected = value;
    notifyListeners();
    final prefs = await _ensurePrefs();
    try {
      await prefs?.setBool(_isGithubConnectedKey, value);
    } catch (_) {}
  }

  Future<void> setGithubUsername(String username) async {
    final cleaned = _sanitizeGithubInput(username);
    final resolved = cleaned.isEmpty ? defaultGithubUsername : cleaned;
    if (_githubUsername == resolved) return;
    _githubUsername = resolved;
    notifyListeners();
    final prefs = await _ensurePrefs();
    try {
      await prefs?.setString(_githubUsernameKey, resolved);
    } catch (_) {}
  }

  /// Menyinkronkan atau memutus tautan akun GitHub dari halaman Kelola Skill AI.
  ///
  /// - Jika [rawInput] kosong, koneksi GitHub diputus (`isGithubConnected = false`)
  ///   dan username dikosongkan.
  /// - Jika [rawInput] terisi, koneksi diaktifkan (`isGithubConnected = true`)
  ///   dan username diperbarui.
  Future<void> syncGithubAccount(String rawInput) async {
    final cleaned = _sanitizeGithubInput(rawInput);
    final prefs = await _ensurePrefs();
    if (cleaned.isEmpty) {
      if (!AppConfig.useMockMode && _githubUsername.isNotEmpty) {
        // Pada mode live, 1 akun = 1 GitHub permanen di backend; hanya putuskan tampilan lokal jika diizinkan.
      }
      _isGithubConnected = false;
      _githubUsername = '';
      notifyListeners();
      if (prefs != null) {
        try {
          await Future.wait<bool>([
            prefs.setBool(_isGithubConnectedKey, false),
            prefs.setString(_githubUsernameKey, ''),
          ]);
        } catch (_) {}
      }
      return;
    }

    if (!AppConfig.useMockMode) {
      await ApiService.instance.syncGitHub(githubUsername: cleaned);
    }

    _isGithubConnected = true;
    _githubUsername = cleaned;
    notifyListeners();
    if (prefs != null) {
      try {
        await Future.wait<bool>([
          prefs.setBool(_isGithubConnectedKey, true),
          prefs.setString(_githubUsernameKey, cleaned),
        ]);
      } catch (_) {}
    }
  }

  static String _sanitizeGithubInput(String raw) {
    var value = raw.trim();
    value = value.replaceFirst(RegExp(r'^https?://(www\.)?github\.com/'), '');
    value = value.replaceFirst(RegExp(r'^github\.com/'), '');
    value = value.replaceFirst(RegExp(r'^@'), '');
    if (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value.trim();
  }

  Future<void> setUnreadNotifications(int count) async {
    final clamped = count < 0 ? 0 : count;
    if (_unreadNotifications == clamped) return;
    _unreadNotifications = clamped;
    notifyListeners();
    final prefs = await _ensurePrefs();
    try {
      await prefs?.setInt(_unreadNotificationsKey, clamped);
    } catch (_) {}
  }

  Future<void> markAllNotificationsRead() => setUnreadNotifications(0);

  /// Menandai mahasiswa telah masuk (sekaligus menandai onboarding telah dilihat).
  Future<void> completeLogin({String? githubUsername}) async {
    _isLoggedIn = true;
    _hasSeenOnboarding = true;

    String? resolvedGithub = githubUsername;
    if (!AppConfig.useMockMode &&
        (resolvedGithub == null || resolvedGithub.trim().isEmpty)) {
      resolvedGithub = ApiService.instance.currentUser.value?.githubUsername;
    }

    String? cleanedGithub;
    if (resolvedGithub != null && resolvedGithub.trim().isNotEmpty) {
      final cleaned = _sanitizeGithubInput(resolvedGithub);
      if (cleaned.isNotEmpty) {
        _githubUsername = cleaned;
        _isGithubConnected = true;
        cleanedGithub = cleaned;
      }
    }
    notifyListeners();

    final prefs = await _ensurePrefs();
    if (prefs != null) {
      try {
        await prefs.setBool(_isLoggedInKey, true);
        await prefs.setBool(_hasSeenOnboardingKey, true);
        if (cleanedGithub != null) {
          await prefs.setBool(_isGithubConnectedKey, true);
          await prefs.setString(_githubUsernameKey, cleanedGithub);
        }
      } catch (_) {}
    }
  }

  /// Keluar dari sesi lokal & backend (tetap mempertahankan [hasSeenOnboarding]).
  Future<void> logout() async {
    if (!AppConfig.useMockMode) {
      await ApiService.instance.logout();
    }
    await setLoggedIn(false);
  }

  /// Mengatur ulang sesi ke kondisi awal (belum login & belum melihat onboarding).
  Future<void> resetForTesting() async {
    _prefs = null;
    _initialized = false;
    final prefs = await _ensurePrefs();
    _isLoggedIn = false;
    _hasSeenOnboarding = false;
    _isGithubConnected = true;
    _githubUsername = defaultGithubUsername;
    _unreadNotifications = defaultUnreadNotifications;

    if (prefs != null) {
      try {
        await Future.wait<bool>([
          prefs.setBool(_isLoggedInKey, _isLoggedIn),
          prefs.setBool(_hasSeenOnboardingKey, _hasSeenOnboarding),
          prefs.setBool(_isGithubConnectedKey, _isGithubConnected),
          prefs.setString(_githubUsernameKey, _githubUsername),
          prefs.setInt(_unreadNotificationsKey, _unreadNotifications),
        ]);
      } catch (_) {}
    }
    notifyListeners();
  }
}
