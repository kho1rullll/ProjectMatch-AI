import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:projectmatch_ai/core/motion/app_routes.dart';
import 'package:projectmatch_ai/core/motion/app_scroll_behavior.dart';
import 'package:projectmatch_ai/core/theme/app_colors.dart';
import 'package:projectmatch_ai/core/theme/app_theme.dart';
import 'package:projectmatch_ai/core/theme/theme_controller.dart';
import 'package:projectmatch_ai/core/widgets/app_skeleton_wrapper.dart';
import 'package:projectmatch_ai/core/widgets/liquid_glass_container.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  test('ThemeController defaults to system and persists light/dark/system', () async {
    final controller = ThemeController.testable();
    await controller.init();
    expect(controller.themeMode, ThemeMode.system);

    await controller.setThemeMode(ThemeMode.dark);
    expect(controller.themeMode, ThemeMode.dark);

    final restored = ThemeController.testable();
    await restored.init();
    expect(restored.themeMode, ThemeMode.dark);

    await restored.setThemeMode(ThemeMode.light);
    final restoredLight = ThemeController.testable();
    await restoredLight.init();
    expect(restoredLight.themeMode, ThemeMode.light);
  });

  testWidgets('AppTheme defines Royal Blue light and dark palettes',
      (WidgetTester tester) async {
    final light = AppTheme.lightTheme;
    final dark = AppTheme.darkTheme;

    expect(light.colorScheme.primary, AppColors.royalBlue);
    expect(light.scaffoldBackgroundColor, AppColors.backgroundLight);
    expect(light.cardColor, AppColors.cardLight);

    expect(dark.scaffoldBackgroundColor, AppColors.backgroundDark);
    expect(dark.cardColor, AppColors.cardDark);
    expect(dark.colorScheme.primary, AppColors.royalBlueAdaptive);

    await tester.pumpWidget(
      MaterialApp(
        theme: light,
        darkTheme: dark,
        themeMode: ThemeMode.dark,
        themeAnimationDuration: const Duration(milliseconds: 250),
        scrollBehavior: const AppScrollBehavior(),
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );
    expect(find.byType(Scaffold), findsOneWidget);
  });

  test('AppScrollBehavior enables mouse, touch, and trackpad drag devices', () {
    const behavior = AppScrollBehavior();
    expect(
      behavior.dragDevices,
      containsAll(<PointerDeviceKind>{
        PointerDeviceKind.mouse,
        PointerDeviceKind.touch,
        PointerDeviceKind.trackpad,
      }),
    );
  });

  testWidgets('LiquidGlassContainer skips BackdropFilter by default and enables it when useBlur is true',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Column(
            children: [
              LiquidGlassContainer(
                child: Text('Moving Card'),
              ),
              LiquidGlassContainer(
                useBlur: true,
                child: Text('Static Header'),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Moving Card'), findsOneWidget);
    expect(find.text('Static Header'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('AppSkeletonWrapper transitions cleanly from loading shimmer to content',
      (WidgetTester tester) async {
    var isLoading = true;
    late StateSetter setModalState;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              setModalState = setState;
              return AppSkeletonWrapper(
                isLoading: isLoading,
                child: const Text('Loaded Content'),
              );
            },
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('app_skeleton_loading')), findsOneWidget);

    setModalState(() => isLoading = false);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('app_skeleton_content')), findsOneWidget);
    expect(find.text('Loaded Content'), findsOneWidget);
  });

  testWidgets('Motion helpers cupertinoRoute, showAppBottomSheet, and showAppDialog work cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    cupertinoRoute(const Scaffold(body: Text('Detail Page'))),
                  ),
                  child: const Text('Open Detail'),
                ),
                ElevatedButton(
                  onPressed: () => showAppBottomSheet<void>(
                    context: context,
                    builder: (_) => const SizedBox(
                      height: 160,
                      child: Center(child: Text('Sheet Body')),
                    ),
                  ),
                  child: const Text('Open Sheet'),
                ),
                ElevatedButton(
                  onPressed: () => showAppDialog<void>(
                    context: context,
                    builder: (_) => const AlertDialog(
                      title: Text('Dialog Title'),
                    ),
                  ),
                  child: const Text('Open Dialog'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // 1. Test showAppBottomSheet
    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Sheet Body'), findsOneWidget);
    Navigator.of(tester.element(find.text('Sheet Body'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Sheet Body'), findsNothing);

    // 2. Test showAppDialog
    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();
    expect(find.text('Dialog Title'), findsOneWidget);
    Navigator.of(tester.element(find.text('Dialog Title'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Dialog Title'), findsNothing);

    // 3. Test cupertinoRoute
    await tester.tap(find.text('Open Detail'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Page'), findsOneWidget);
  });
}
