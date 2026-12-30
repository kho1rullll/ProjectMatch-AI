import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../theme/app_colors.dart';

/// Wrapper loading global menggunakan [Skeletonizer] + [AnimatedSwitcher]
/// untuk menghasilkan transisi `Shimmer -> Fade` yang seragam di seluruh menu.
///
/// Secara otomatis menyesuaikan warna shimmer dengan tema aktif (Light/Dark).
class AppSkeletonWrapper extends StatelessWidget {
  /// Menentukan apakah tampilan sedang memuat (menampilkan shimmer skeleton).
  final bool isLoading;

  /// Konten aktual yang ditampilkan saat [isLoading] bernilai `false`.
  final Widget child;

  /// Opsional: placeholder khusus saat loading. Jika null, [child] akan
  /// langsung di-skeletonize oleh [Skeletonizer].
  final Widget? skeletonChild;

  /// Durasi transisi fade antara state shimmer dan konten asli.
  final Duration duration;

  /// Kurva animasi masuk dan keluar pada [AnimatedSwitcher].
  final Curve switchInCurve;
  final Curve switchOutCurve;

  final bool? ignoreContainers;
  final bool? justifyMultiLineText;
  final Color? containersColor;
  final TextBoneBorderRadius? textBoneBorderRadius;

  const AppSkeletonWrapper({
    super.key,
    required this.isLoading,
    required this.child,
    this.skeletonChild,
    this.duration = const Duration(milliseconds: 260),
    this.switchInCurve = Curves.easeOutCubic,
    this.switchOutCurve = Curves.easeInCubic,
    this.ignoreContainers,
    this.justifyMultiLineText,
    this.containersColor,
    this.textBoneBorderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final shimmerEffect = ShimmerEffect(
      baseColor:
          isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBaseLight,
      highlightColor: isDark
          ? AppColors.shimmerHighlightDark
          : AppColors.shimmerHighlightLight,
      duration: const Duration(milliseconds: 1200),
    );

    return AnimatedSwitcher(
      duration: duration,
      reverseDuration: duration,
      switchInCurve: switchInCurve,
      switchOutCurve: switchOutCurve,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      transitionBuilder: (widget, animation) {
        return FadeTransition(
          opacity: animation,
          child: widget,
        );
      },
      child: isLoading
          ? KeyedSubtree(
              key: const ValueKey('app_skeleton_loading'),
              child: Skeletonizer(
                enabled: true,
                effect: shimmerEffect,
                ignoreContainers: ignoreContainers,
                justifyMultiLineText: justifyMultiLineText,
                containersColor: containersColor ??
                    (isDark ? AppColors.cardDark : AppColors.cardLight),
                textBoneBorderRadius: textBoneBorderRadius ??
                    const TextBoneBorderRadius.fromHeightFactor(0.45),
                child: skeletonChild ?? child,
              ),
            )
          : KeyedSubtree(
              key: const ValueKey('app_skeleton_content'),
              child: child,
            ),
    );
  }
}
