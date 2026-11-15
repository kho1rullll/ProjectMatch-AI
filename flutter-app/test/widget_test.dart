import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:projectmatch_ai/core/services/api_service.dart';
import 'package:projectmatch_ai/core/theme/app_theme.dart';
import 'package:projectmatch_ai/features/auth/auth_screen.dart';
import 'package:projectmatch_ai/features/main/main_layout.dart';

String _fakeJwt({required Duration validFor}) {
  final header = base64Url.encode(utf8.encode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'})));
  final exp = (DateTime.now().toUtc().add(validFor).millisecondsSinceEpoch / 1000).round();
  final payload = base64Url.encode(utf8.encode(jsonEncode({
    'sub': 'u-test-1',
    'role': 'mahasiswa',
    'exp': exp,
  })));
  return '$header.$payload.sig';
}

void main() {
  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await ApiService.instance.clearSession();
    await ApiService.instance.init();
  });

  testWidgets('AuthScreen Login, Register slide, and Forgot Password sheet work cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const AuthScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang Kembali!'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Lupa Sandi?'), findsOneWidget);

    await tester.tap(find.text('Lupa Sandi?'));
    await tester.pumpAndSettle();
    expect(find.text('Bantuan Lupa Kata Sandi'), findsOneWidget);

    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
    expect(find.text('Bantuan Lupa Kata Sandi'), findsNothing);

    await tester.tap(find.text('Daftar akun di sini'));
    await tester.pumpAndSettle();
    expect(find.text('Registrasi Mahasiswa'), findsOneWidget);
    expect(find.text('Daftar Akun'), findsOneWidget);

    await tester.ensureVisible(find.text('Masuk di sini'));
    await tester.tap(find.text('Masuk di sini'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat Datang Kembali!'), findsOneWidget);
  });

  testWidgets('MainLayout renders Student Dashboard, 5D Radar, and 5 Student Nav tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MainLayout(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Radar Kompetensi GitHub 5-Dimensi'), findsOneWidget);
    expect(find.text('Rekomendasi Lowongan Tertinggi'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
  });

  test('Persistent session restores valid student token across app restarts', () async {
    final jwt = _fakeJwt(validFor: const Duration(days: 7));
    SharedPreferences.setMockInitialValues({
      'pm_access_token': jwt,
      'pm_user_json': jsonEncode({
        'id': 'u-test-1',
        'email': 'mhs@student.uns.ac.id',
        'role': 'mahasiswa',
        'name': 'Mahasiswa Test',
        'full_name': 'Mahasiswa Test',
        'nim': 'V3925028',
        'github_username': 'kho1rullll',
      }),
    });

    await ApiService.instance.init();
    expect(ApiService.instance.token, equals(jwt));
    expect(ApiService.instance.currentUser.value?.nim, equals('V3925028'));
    expect(ApiService.instance.currentUser.value?.role, equals('mahasiswa'));

    // Clear on explicit logout
    await ApiService.instance.logout();
    expect(ApiService.instance.token, isNull);
    expect(ApiService.instance.currentUser.value, isNull);
  });
}
