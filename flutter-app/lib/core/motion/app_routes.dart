import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Helper Motion System untuk ProjectMatch AI.
///
/// Menyediakan pola transisi halaman, modal bottom sheet, dan center dialog
/// yang seragam sesuai desain FigCraft:
/// - [cupertinoRoute]: transisi halaman detail/sub-menu (`250-300 ms`) + swipe-back.
/// - [showAppBottomSheet]: slide-up (`250 ms`), scrim `#0F172A` opacity `0.55`,
///   top radius `32`, dan drag handle pill di tengah atas.
/// - [showAppDialog]: center alert dialog dengan micro scale (`0.92 -> 1.0`) +
///   fade in (`180-200 ms`) + scrim `#0F172A` opacity `0.55`.
class AppMotion {
  AppMotion._();

  static const Duration routeDuration = Duration(milliseconds: 280);
  static const Duration routeReverseDuration = Duration(milliseconds: 260);
  static const Duration bottomSheetDuration = Duration(milliseconds: 250);
  static const Duration bottomSheetReverseDuration = Duration(milliseconds: 220);
  static const Duration dialogDuration = Duration(milliseconds: 190);
  static const double modalScrimOpacity = 0.55;
  static const double bottomSheetTopRadius = 32.0;

  static Color get modalBarrierColor =>
      AppColors.modalScrim.withValues(alpha: modalScrimOpacity);
}

class _AppCupertinoPageRoute<T> extends CupertinoPageRoute<T> {
  final Duration _transitionDuration;
  final Duration _reverseTransitionDuration;

  _AppCupertinoPageRoute({
    required super.builder,
    super.settings,
    super.fullscreenDialog,
    Duration transitionDuration = AppMotion.routeDuration,
    Duration reverseTransitionDuration = AppMotion.routeReverseDuration,
  })  : _transitionDuration = transitionDuration,
        _reverseTransitionDuration = reverseTransitionDuration;

  @override
  Duration get transitionDuration => _transitionDuration;

  @override
  Duration get reverseTransitionDuration => _reverseTransitionDuration;
}

/// Membuat [CupertinoPageRoute] untuk navigasi halaman detail atau sub-menu
/// dengan durasi `250-300 ms` (default `280 ms`) dan dukungan gestur swipe-back.
Route<T> cupertinoRoute<T>(
  Widget page, {
  RouteSettings? settings,
  bool fullscreenDialog = false,
  Duration transitionDuration = AppMotion.routeDuration,
  Duration reverseTransitionDuration = AppMotion.routeReverseDuration,
}) {
  return _AppCupertinoPageRoute<T>(
    builder: (_) => page,
    settings: settings,
    fullscreenDialog: fullscreenDialog,
    transitionDuration: transitionDuration,
    reverseTransitionDuration: reverseTransitionDuration,
  );
}

/// Menampilkan modal bottom sheet slide-up (`250 ms`), dimmed scrim `#0F172A`
/// opacity `0.55`, top corner radius `32`, dan drag handle pill di tengah atas.
///
/// Menggunakan `backgroundColor: Colors.transparent` pada [showModalBottomSheet]
/// dan meletakkan warna permukaan adaptif pada [AnimatedContainer] di dalam
/// `builder` agar perubahan tema (Terang/Gelap/Ikuti Sistem) langsung terlihat
/// live tanpa mismatch warna.
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
  bool isScrollControlled = true,
  bool showDragHandle = true,
  bool useSafeArea = true,
  bool useRootNavigator = false,
  Color? backgroundColor,
  EdgeInsetsGeometry? contentPadding,
  RouteSettings? routeSettings,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    backgroundColor: Colors.transparent,
    barrierColor: AppMotion.modalBarrierColor,
    elevation: 0,
    clipBehavior: Clip.none,
    sheetAnimationStyle: const AnimationStyle(
      duration: AppMotion.bottomSheetDuration,
      reverseDuration: AppMotion.bottomSheetReverseDuration,
    ),
    builder: (sheetContext) {
      final sheetTheme = Theme.of(sheetContext);
      final isDark = sheetTheme.brightness == Brightness.dark;
      final resolvedBg = backgroundColor ??
          (isDark ? AppColors.cardDark : sheetTheme.colorScheme.surface);
      final handleColor = isDark
          ? Colors.white.withValues(alpha: 0.24)
          : AppColors.textMuted.withValues(alpha: 0.30);
      final child = builder(sheetContext);

      return AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: resolvedBg,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppMotion.bottomSheetTopRadius),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDragHandle)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: handleColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            Flexible(
              child: contentPadding != null
                  ? Padding(padding: contentPadding, child: child)
                  : child,
            ),
          ],
        ),
      );
    },
  );
}

/// Menampilkan center alert dialog menggunakan [showGeneralDialog] dengan
/// animasi micro scale (`0.92 -> 1.0`) + fade in (`180-200 ms`, default `190 ms`)
/// serta dimmed scrim `#0F172A` opacity `0.55`.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? barrierLabel,
  bool useRootNavigator = true,
  Duration transitionDuration = AppMotion.dialogDuration,
  RouteSettings? routeSettings,
}) {
  final resolvedLabel = barrierLabel ??
      MaterialLocalizations.of(context).modalBarrierDismissLabel;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: resolvedLabel,
    barrierColor: AppMotion.modalBarrierColor,
    transitionDuration: transitionDuration,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return SafeArea(
        child: Center(
          child: builder(dialogContext),
        ),
      );
    },
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      final scaleAnimation = Tween<double>(
        begin: 0.92,
        end: 1.0,
      ).animate(curved);

      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: scaleAnimation,
          child: child,
        ),
      );
    },
  );
}
