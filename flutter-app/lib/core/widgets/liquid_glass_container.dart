import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Container bergaya Liquid Glass untuk ProjectMatch AI.
///
/// Aturan performa 60fps:
/// - Default [useBlur] adalah `false`: merender warna semi-transparan + border
///   putih tipis **tanpa** [BackdropFilter], aman untuk kartu yang ikut
///   bergerak saat scroll atau transisi halaman tanpa jank.
/// - Set [useBlur] ke `true` **HANYA** untuk elemen statis seperti header atau
///   floating bottom navbar agar [BackdropFilter] tidak dirender ulang per
///   frame saat animasi scroll/transisi.
class LiquidGlassContainer extends StatelessWidget {
  final Widget child;

  /// Aktifkan [BackdropFilter] blur.
  ///
  /// Default `false` untuk menjaga 60fps pada kartu yang bergerak.
  /// Gunakan `true` hanya pada elemen statis (header / floating bottom navbar).
  final bool useBlur;

  /// Intensitas gaussian blur ketika [useBlur] bernilai `true`.
  final double blurSigma;

  final BorderRadiusGeometry borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final BoxConstraints? constraints;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final Gradient? gradient;
  final List<BoxShadow>? boxShadow;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.useBlur = false,
    this.blurSigma = 16.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.alignment,
    this.constraints,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.gradient,
    this.boxShadow,
  });

  /// Shortcut eksplisit untuk permukaan statis (header / floating bottom navbar)
  /// yang memanfaatkan [BackdropFilter].
  const LiquidGlassContainer.staticSurface({
    super.key,
    required this.child,
    this.blurSigma = 18.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.alignment,
    this.constraints,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.gradient,
    this.boxShadow,
  }) : useBlur = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final resolvedBackground = backgroundColor ??
        (isDark
            ? (useBlur
                ? AppColors.cardDark.withValues(alpha: 0.72)
                : AppColors.glassDarkFill)
            : (useBlur
                ? AppColors.cardLight.withValues(alpha: 0.76)
                : AppColors.glassLightFill));

    final resolvedBorder = borderColor ??
        (isDark ? AppColors.glassDarkBorder : AppColors.glassLightBorder);

    final resolvedShadows = boxShadow ??
        [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.modalScrim)
                .withValues(alpha: isDark ? 0.24 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ];

    final decoration = BoxDecoration(
      color: gradient == null ? resolvedBackground : null,
      gradient: gradient,
      borderRadius: borderRadius,
      border: Border.all(
        color: resolvedBorder,
        width: borderWidth,
      ),
      boxShadow: resolvedShadows,
    );

    if (!useBlur) {
      return Container(
        width: width,
        height: height,
        margin: margin,
        padding: padding,
        alignment: alignment,
        constraints: constraints,
        decoration: decoration,
        child: child,
      );
    }

    final content = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          alignment: alignment,
          constraints: constraints,
          decoration: decoration,
          child: child,
        ),
      ),
    );

    if (margin != null) {
      return Padding(
        padding: margin!,
        child: content,
      );
    }

    return content;
  }
}
