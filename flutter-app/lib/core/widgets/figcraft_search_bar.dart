import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';

/// Tag Hero untuk animasi transisi Search Bar dari Beranda -> SearchScreen.
const String kHomeSearchBarHeroTag = 'pm-search-bar-home';

/// Tag Hero untuk animasi transisi Search Bar dari Eksplorasi -> SearchScreen.
const String kExploreSearchBarHeroTag = 'pm-search-bar-explore';

/// Search bar pill adaptif Light & Dark Mode yang dipakai bersama oleh
/// `HomeScreen`, `ExploreProjectsScreen`, dan `SearchScreen` dengan dukungan `Hero`.
class FigCraftSearchBarTrigger extends StatelessWidget {
  final String heroTag;
  final String placeholder;
  final VoidCallback onTap;
  final VoidCallback? onFilterTap;

  const FigCraftSearchBarTrigger({
    super.key,
    required this.heroTag,
    required this.placeholder,
    required this.onTap,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? AppColors.cardDark : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.85);
    final iconColor =
        isDark ? AppColors.textMutedDark : const Color(0xFF64748B);
    final filterBg =
        isDark ? AppColors.royalBlueSoftDark : AppColors.royalBlueSoft;
    final filterIconColor =
        isDark ? AppColors.royalBlueLight : AppColors.royalBlue;

    return Hero(
      tag: heroTag,
      flightShuttleBuilder: (
        flightContext,
        animation,
        flightDirection,
        fromHeroContext,
        toHeroContext,
      ) {
        return Material(
          color: Colors.transparent,
          child: toHeroContext.widget,
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 48,
            padding: const EdgeInsets.only(left: 16, right: 6),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0B2569).withValues(
                    alpha: isDark ? 0.28 : 0.14,
                  ),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.search,
                  size: 18,
                  color: iconColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: iconColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onFilterTap ?? onTap,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: filterBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      LucideIcons.slidersHorizontal,
                      size: 16,
                      color: filterIconColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Membuat route transisi Hero ringan (`250 ms`) menuju `SearchScreen`.
Route<T> buildSearchHeroRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: child,
      );
    },
  );
}
