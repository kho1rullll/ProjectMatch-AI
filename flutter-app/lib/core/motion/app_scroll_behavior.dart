import 'dart:ui';
import 'package:flutter/material.dart';

/// Custom [MaterialScrollBehavior] agar interaksi drag/swipe (`PageView`,
/// `ListView`, dan smooth scrolling) bekerja mulus menggunakan mouse, touch,
/// dan trackpad saat preview di Flutter Web / Desktop maupun Mobile.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.mouse,
        PointerDeviceKind.touch,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}
