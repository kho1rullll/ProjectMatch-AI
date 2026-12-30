import 'package:flutter/material.dart';

/// Palet warna resmi ProjectMatch AI (FigCraft Design System).
///
/// Warna utama: Royal Blue (`#2563EB`), latar Light (`#F5F7FB`), kartu putih
/// bersih (`#FFFFFF`), serta pasangan Dark Mode kontras nyaman (`#0B1120` &
/// kartu `#151E32` dengan aksen Royal Blue adaptif).
///
/// Token legacy tetap dipertahankan untuk kompatibilitas layar eksisting sampai
/// seluruh halaman dimigrasikan pada tahap berikutnya.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // FigCraft Brand & Royal Blue Palette
  // ---------------------------------------------------------------------------
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color royalBlueDark = Color(0xFF1D4ED8);
  static const Color royalBlueDeep = Color(0xFF1E3A8A);
  static const Color royalBlueAdaptive = Color(0xFF3B82F6);
  static const Color royalBlueLight = Color(0xFF60A5FA);
  static const Color royalBlueSoft = Color(0xFFEFF6FF);
  static const Color royalBlueSoftDark = Color(0xFF172554);

  // ---------------------------------------------------------------------------
  // Light Mode Surfaces & Neutrals
  // ---------------------------------------------------------------------------
  static const Color backgroundLight = Color(0xFFF5F7FB);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color surfaceLightSubtle = Color(0xFFEEF2F9);
  static const Color borderLightSubtle = Color(0xFFE2E8F0);

  // ---------------------------------------------------------------------------
  // Dark Mode Surfaces & Neutrals
  // ---------------------------------------------------------------------------
  static const Color backgroundDark = Color(0xFF0B1120);
  static const Color cardDark = Color(0xFF151E32);
  static const Color surfaceDarkElevated = Color(0xFF1E293B);
  static const Color borderDark = Color(0xFF24324B);
  static const Color borderDarkSubtle = Color(0x26FFFFFF);

  // ---------------------------------------------------------------------------
  // Overlay / Scrim & Glass Tokens
  // ---------------------------------------------------------------------------
  static const Color modalScrim = Color(0xFF0F172A);
  static const Color glassLightFill = Color(0xCCFFFFFF); // 80% white
  static const Color glassDarkFill = Color(0xCC151E32); // 80% dark card
  static const Color glassLightBorder = Color(0xB3FFFFFF); // 70% white
  static const Color glassDarkBorder = Color(0x2EFFFFFF); // 18% white

  // ---------------------------------------------------------------------------
  // Shimmer / Skeleton Tokens
  // ---------------------------------------------------------------------------
  static const Color shimmerBaseLight = Color(0xFFE2E8F0);
  static const Color shimmerHighlightLight = Color(0xFFF8FAFC);
  static const Color shimmerBaseDark = Color(0xFF1E293B);
  static const Color shimmerHighlightDark = Color(0xFF334155);

  // ---------------------------------------------------------------------------
  // Text Colors
  // ---------------------------------------------------------------------------
  static const Color textHeadingLight = Color(0xFF0F172A);
  static const Color textHeadingDark = Color(0xFFF8FAFC);
  static const Color textBodyLight = Color(0xFF475569);
  static const Color textBodyDark = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textMutedDark = Color(0xFF94A3B8);

  // ---------------------------------------------------------------------------
  // Status Colors
  // ---------------------------------------------------------------------------
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // ---------------------------------------------------------------------------
  // Gradients (FigCraft Royal Blue)
  // ---------------------------------------------------------------------------
  static const LinearGradient royalBlueGradient = LinearGradient(
    colors: [
      Color(0xFF1D4ED8),
      Color(0xFF2563EB),
      Color(0xFF3B82F6),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradien Royal Blue khas layar Splash (`01 - Splash Screen`) sesuai
  /// desain FigCraft (`#0B3BC2` -> `#1D4ED8` -> `#2563EB`).
  static const LinearGradient splashRoyalGradient = LinearGradient(
    colors: [
      Color(0xFF0B3BC2),
      Color(0xFF1D4ED8),
      Color(0xFF2563EB),
    ],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradien Royal Blue khas layar Login, Register & Header Beranda
  /// sesuai stop warna FigCraft (`#0B3A9E` -> `#1D4ED8` -> `#2563EB`).
  static const LinearGradient figCraftRoyalGradient = LinearGradient(
    colors: [
      Color(0xFF0B3A9E),
      Color(0xFF1D4ED8),
      Color(0xFF2563EB),
    ],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ---------------------------------------------------------------------------
  // Legacy Tokens (dipertahankan agar halaman lama tetap terkompilasi)
  // ---------------------------------------------------------------------------
  static const Color primaryDarkDeep = Color(0xFF1E0B38);
  static const Color primaryDark = Color(0xFF2E1065);
  static const Color primarySolid = Color(0xFF3B0764);
  static const Color primaryHeader = Color(0xFF4C1D95);
  static const Color primary = Color(0xFF7C3AED);
  static const Color primaryBright = Color(0xFF9333EA);
  static const Color primaryLight = Color(0xFFEDE9FE);
  static const Color primaryFixedDim = Color(0xFFD2BBFF);

  static const Color accentLime = Color(0xFF84CC16);
  static const Color accentLimeGlow = Color(0xFFA3E635);
  static const Color accentLimeLight = Color(0xFFECFCCB);
  static const Color accentLimeDark = Color(0xFF457000);

  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color canvasLight = Color(0xFFFAFAFC);
  static const Color bgLightSubtle = Color(0xFFF1F5F9);
  static const Color bgDarkNavy = Color(0xFF0B0F19);

  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderInput = Color(0xFFCBD5E1);
  static const Color borderGlassDark = Color(0x26FFFFFF);

  static const LinearGradient splashGradient = LinearGradient(
    colors: [
      Color(0xFF1A0736),
      Color(0xFF2E1065),
      Color(0xFF4C1D95),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerPurpleGradient = LinearGradient(
    colors: [
      Color(0xFF2E1065),
      Color(0xFF4C1D95),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleButtonGradient = LinearGradient(
    colors: [
      Color(0xFF3B0764),
      Color(0xFF5B21B6),
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
