import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';

enum BrandSize { sm, md, lg, xl }

class BrandTitle extends StatelessWidget {
  final bool isDark;
  final BrandSize size;
  final MainAxisSize mainAxisSize;

  const BrandTitle({
    super.key,
    this.isDark = true,
    this.size = BrandSize.md,
    this.mainAxisSize = MainAxisSize.min,
  });

  @override
  Widget build(BuildContext context) {
    double fontSize;
    double badgeFontSize;
    EdgeInsets badgePadding;
    double badgeRadius;

    switch (size) {
      case BrandSize.sm:
        fontSize = 15;
        badgeFontSize = 9;
        badgePadding = const EdgeInsets.symmetric(horizontal: 5, vertical: 2);
        badgeRadius = 5;
        break;
      case BrandSize.md:
        fontSize = 19;
        badgeFontSize = 10.5;
        badgePadding = const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5);
        badgeRadius = 6;
        break;
      case BrandSize.lg:
        fontSize = 23;
        badgeFontSize = 12;
        badgePadding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3);
        badgeRadius = 7;
        break;
      case BrandSize.xl:
        fontSize = 28;
        badgeFontSize = 13.5;
        badgePadding = const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5);
        badgeRadius = 8;
        break;
    }

    return Material(
      type: MaterialType.transparency,
      child: Row(
        mainAxisSize: mainAxisSize,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Project',
            style: GoogleFonts.plusJakartaSans(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: isDark ? Colors.white : AppColors.textHeadingLight,
            ),
          ),
          Text(
            'Match',
            style: GoogleFonts.plusJakartaSans(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: isDark ? const Color(0xFFD2BBFF) : AppColors.primary,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: badgePadding,
            decoration: BoxDecoration(
              color: AppColors.accentLime,
              borderRadius: BorderRadius.circular(badgeRadius),
            ),
            child: Text(
              'AI',
              style: GoogleFonts.plusJakartaSans(
                fontSize: badgeFontSize,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tag Hero resmi logo aplikasi ProjectMatch AI untuk transisi Shared Element
/// lintas Splash -> Onboarding -> Auth -> Beranda.
const String kAppLogoHeroTag = 'app-logo';

/// Builder flight shuttle untuk [Hero] logo agar penskalaan antar layar
/// (misal 96x96 -> 32x32) selalu mulus 60fps tanpa overflow atau kedipan.
Widget appLogoHeroFlightShuttleBuilder(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection flightDirection,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  return const RepaintBoundary(
    child: Material(
      type: MaterialType.transparency,
      child: FittedBox(
        fit: BoxFit.contain,
        child: AppLogoMark(
          size: 96,
          borderRadius: 24,
        ),
      ),
    ),
  );
}

/// Mark logo resmi ProjectMatch AI sesuai desain FigCraft (wadah biru gelap
/// membulat dengan border `#60A5FA` dan aset `assets/images/logo.png`).
class AppLogoMark extends StatelessWidget {
  final double size;
  final double? borderRadius;
  final bool showShadow;

  const AppLogoMark({
    super.key,
    this.size = 32,
    this.borderRadius,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? (size * 0.25);

    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: const Color(0xFF0B3BC2),
          border: Border.all(
            color: const Color(0xFF60A5FA).withValues(alpha: 0.55),
            width: size >= 64 ? 1.5 : 1.0,
          ),
          boxShadow: showShadow
              ? [
                  BoxShadow(
                    color: const Color(0xFF0B2569).withValues(alpha: 0.30),
                    blurRadius: size >= 64 ? 18 : 8,
                    offset: Offset(0, size >= 64 ? 8 : 3),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular((radius - 1).clamp(0, radius)),
          child: Image.asset(
            'assets/images/logo.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                LucideIcons.sparkles,
                color: Colors.white,
                size: size * 0.5,
              );
            },
          ),
        ),
      ),
    );
  }
}

class BrandLogoIcon extends StatelessWidget {
  final BrandSize size;

  const BrandLogoIcon({
    super.key,
    this.size = BrandSize.md,
  });

  @override
  Widget build(BuildContext context) {
    double dimension;
    double iconSize;
    double borderRadius;

    switch (size) {
      case BrandSize.sm:
        dimension = 30;
        iconSize = 16;
        borderRadius = 9;
        break;
      case BrandSize.md:
        dimension = 38;
        iconSize = 20;
        borderRadius = 11;
        break;
      case BrandSize.lg:
        dimension = 54;
        iconSize = 28;
        borderRadius = 16;
        break;
      case BrandSize.xl:
        dimension = 72;
        iconSize = 38;
        borderRadius = 22;
        break;
    }

    return Container(
      width: dimension,
      height: dimension,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: const Color(0xFF0B57D0),
        border: Border.all(
          color: const Color(0xFF60A5FA).withValues(alpha: 0.45),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0B57D0).withValues(alpha: 0.30),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: Image.asset(
          'assets/images/logo.png',
          width: dimension,
          height: dimension,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              LucideIcons.sparkles,
              color: Colors.white,
              size: iconSize,
            );
          },
        ),
      ),
    );
  }
}
