/// Konfigurasi global aplikasi ProjectMatch AI.
///
/// Saklar [useMockMode] memudahkan pengujian UI, alur navigasi, dan animasi
/// tanpa perlu menyalakan server backend terlebih dahulu.
class AppConfig {
  AppConfig._();

  /// Saat `true`, seluruh pemanggilan autentikasi & data melewati Backend API
  /// dan memakai data dummy persis desain FigCraft.
  /// Saat `false`, aplikasi kembali menggunakan service backend yang sudah ada.
  static const bool useMockMode = true;
}
