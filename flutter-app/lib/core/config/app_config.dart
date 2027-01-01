/// Konfigurasi global aplikasi ProjectMatch AI.
///
/// Saklar [useMockMode] memudahkan pengujian UI, alur navigasi, dan animasi
/// tanpa perlu menyalakan server backend terlebih dahulu.
class AppConfig {
  AppConfig._();

  /// Saat `true`, seluruh pemanggilan autentikasi & data melewati Backend API
  /// dan memakai data dummy persis desain FigCraft.
  /// Saat `false` (default), aplikasi terhubung ke Backend API secara live.
  static bool useMockMode = const bool.fromEnvironment(
    'USE_MOCK_MODE',
    defaultValue: false,
  );
}
