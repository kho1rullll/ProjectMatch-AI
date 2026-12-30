import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengelola state [ThemeMode] aplikasi secara global dan persisten.
///
/// Mendukung 3 mode tema:
/// - [ThemeMode.system] (default)
/// - [ThemeMode.light]
/// - [ThemeMode.dark]
///
/// Disimpan di [SharedPreferences] menggunakan key [storageKey].
class ThemeController extends ChangeNotifier {
  ThemeController._();

  static final ThemeController instance = ThemeController._();

  /// Constructor khusus untuk pengujian (unit/widget test) agar state terisolasi.
  @visibleForTesting
  ThemeController.testable({ThemeMode initialMode = ThemeMode.system})
      : _themeMode = initialMode;

  static const String storageKey = 'pm_theme_mode';

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  bool get isSystemMode => _themeMode == ThemeMode.system;
  bool get isLightMode => _themeMode == ThemeMode.light;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Memuat preferensi tema yang tersimpan dari [SharedPreferences].
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(storageKey);
      final resolved = _parseThemeMode(saved);
      if (_themeMode != resolved) {
        _themeMode = resolved;
        notifyListeners();
      }
    } catch (_) {
      // Fallback aman ke ThemeMode.system jika SharedPreferences gagal.
    }
  }

  /// Mengubah mode tema dan menyimpannya ke [SharedPreferences].
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, _serializeThemeMode(mode));
    } catch (_) {}
  }

  /// Berpindah berurutan: `system -> light -> dark -> system`.
  Future<void> cycleThemeMode() async {
    final nextMode = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    await setThemeMode(nextMode);
  }

  /// Toggle cepat antara Light dan Dark berdasarkan kecerahan aktif saat ini.
  Future<void> toggleLightDark(Brightness currentBrightness) async {
    final target = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(target);
  }

  static ThemeMode _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  static String _serializeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
