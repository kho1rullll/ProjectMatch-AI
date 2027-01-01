import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:projectmatch_ai/core/config/app_config.dart';
import 'package:projectmatch_ai/core/data/mock_projects_data.dart';
import 'package:projectmatch_ai/core/data/mock_stage4_data.dart';
import 'package:projectmatch_ai/core/state/app_session_controller.dart';
import 'package:projectmatch_ai/core/theme/app_theme.dart';
import 'package:projectmatch_ai/core/theme/theme_controller.dart';
import 'package:projectmatch_ai/features/auth/auth_screen.dart';
import 'package:projectmatch_ai/features/community/find_peers_screen.dart';
import 'package:projectmatch_ai/features/community/public_profile_screen.dart';
import 'package:projectmatch_ai/features/main/main_shell_screen.dart';
import 'package:projectmatch_ai/features/notifications/notification_screen.dart';
import 'package:projectmatch_ai/features/profile/edit_profile_screen.dart';
import 'package:projectmatch_ai/features/profile/manage_skills_screen.dart';
import 'package:projectmatch_ai/features/profile/project_history_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    AppConfig.useMockMode = true;
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AppSessionController.instance.resetForTesting();
    await AppSessionController.instance.init();
    await ThemeController.instance.setThemeMode(ThemeMode.system);
    MockProjectsController.instance.resetForTesting();
    MockStage4Controller.instance.resetForTesting();
  });

  Widget buildHarness({ThemeMode? initialTheme}) {
    if (initialTheme != null) {
      ThemeController.instance.setThemeMode(initialTheme);
    }
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) {
        return MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeController.instance.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 250),
          home: const MainShellScreen(),
        );
      },
    );
  }

  testWidgets(
      'CommunityScreen (07/07D/07E), PublicProfileScreen (07F without NIM/Settings), and FindPeersScreen (07G)',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildHarness());
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // Switch to Tab 3 (Simpan -> CommunityScreen)
    await tester.tap(find.text('Simpan'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('Komunitas & Kolaborasi'), findsOneWidget);
    expect(find.text('Alya Safitri'), findsOneWidget);
    expect(find.text('Dimas Ramadhan'), findsOneWidget);

    // Switch segmented tab -> Undangan (07D)
    await tester.tap(find.text('Undangan (2)'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(find.text('Undangan Masuk'), findsOneWidget);
    expect(find.text('Alya Safitri mengundangmu'), findsOneWidget);

    // Switch segmented tab -> Tersimpan (07E)
    await tester.tap(find.text('Tersimpan'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(find.textContaining('item tersimpan'), findsOneWidget);

    // Back to Rekomendasi Tim -> open Lihat Profil (07F)
    await tester.tap(find.text('Rekomendasi Tim'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lihat Profil').first);
    await tester.pumpAndSettle();
    expect(find.byType(PublicProfileScreen), findsOneWidget);
    expect(find.text('Sinergi Skill AI'), findsOneWidget);
    // Pastikan tanpa NIM dan tanpa Settings/Keluar
    expect(find.textContaining('NIM'), findsNothing);
    expect(find.text('Keluar'), findsNothing);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    // Open Profil + -> FindPeersScreen (07G)
    await tester.tap(find.byTooltip('Cari & Tambah Rekan'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.byType(FindPeersScreen), findsOneWidget);
    expect(find.text('Cari Rekan Tim'), findsOneWidget);
    expect(find.text('Fajar Alamsyah'), findsOneWidget);
  });

  testWidgets(
      'NotificationScreen (11/11B/11C/11D): Tandai dibaca clears Home badge & Kosongkan shows Empty State 11D',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildHarness());
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget); // Home unread bell badge

    // Tap bell icon -> NotificationScreen
    await tester.tap(find.byIcon(LucideIcons.bell));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationScreen), findsOneWidget);
    expect(find.text('Lamaran Proyek Diterima'), findsOneWidget);

    // Switch to Lamaran (11B) & Proyek (11C)
    await tester.tap(find.text('Lamaran'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(find.text('2 belum dibaca'), findsOneWidget);

    await tester.tap(find.text('Proyek'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(find.text('Pengingat Deadline Milestone'), findsOneWidget);

    // Back to Semua -> tap Tandai dibaca
    await tester.tap(find.text('Semua (5)'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tandai dibaca'));
    await tester.pumpAndSettle();
    expect(AppSessionController.instance.unreadNotifications, 0);

    // Tap Kosongkan -> Empty State 11D
    await tester.tap(find.text('Kosongkan'));
    await tester.pumpAndSettle();
    expect(find.text('Belum Ada Notifikasi'), findsOneWidget);
    expect(find.text('Eksplorasi Proyek →'), findsOneWidget);

    // Back to Home -> badge '3' gone
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsNothing);
  });

  testWidgets(
      'GithubScreen (07B/07C), ManageSkillsScreen (12B) disconnect/reconnect syncs globally, Theme Sheet (08B), Edit Profil (12A), Riwayat Proyek (12C/D/E), and Logout Dialog (12F)',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildHarness());
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // 1. Tab 4 GitHub (07B connected)
    await tester.tap(find.text('GitHub'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.text('GitHub & Analisis AI'), findsOneWidget);
    expect(find.text('Distribusi Skill dari Repo'), findsOneWidget);
    expect(find.text('@rafipratama'), findsOneWidget);

    // 2. Tab 5 Akun (08 Profil Mahasiswa)
    await tester.tap(find.text('Akun'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.text('Profil Mahasiswa'), findsOneWidget);

    // Open Theme Bottom Sheet (08B) -> switch to Mode Gelap
    await tester.tap(find.byTooltip('Pilih Tema Aplikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Tampilan Aplikasi'), findsOneWidget);
    expect(find.text('Ikuti Sistem'), findsOneWidget);
    expect(find.text('Mode Terang'), findsOneWidget);
    expect(find.text('Mode Gelap'), findsOneWidget);

    await tester.tap(find.text('Mode Gelap'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(ThemeController.instance.themeMode, ThemeMode.dark);
    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();

    // 3. Edit Profil (12A)
    await tester.ensureVisible(find.text('Edit Profil'));
    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();
    expect(find.byType(EditProfileScreen), findsOneWidget);
    expect(find.text('Status Siap Kolaborasi'), findsOneWidget);
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    // 4. Kelola Skill AI (12B) -> clear GitHub username & Sinkron -> disconnects globally!
    await tester.ensureVisible(find.text('Kelola Skill AI'));
    await tester.tap(find.text('Kelola Skill AI'));
    await tester.pumpAndSettle();
    expect(find.byType(ManageSkillsScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pump();
    await tester.tap(find.text('Sinkron').last);
    await tester.pumpAndSettle();
    expect(AppSessionController.instance.isGithubConnected, isFalse);

    // Pop back -> switch to GitHub tab -> verify 07C Empty State + CTA
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();

    await tester.tap(find.text('GitHub'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.text('Hubungkan Akun GitHub Anda'), findsOneWidget);
    expect(find.text('Hubungkan di Kelola Skill AI →'), findsOneWidget);

    // Tap CTA on 07C -> opens ManageSkillsScreen (12B) -> enter new username & Sinkron (650ms)
    await tester.ensureVisible(find.text('Hubungkan di Kelola Skill AI →'));
    await tester.tap(find.text('Hubungkan di Kelola Skill AI →'));
    await tester.pumpAndSettle();
    expect(find.byType(ManageSkillsScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'rafidev25');
    await tester.pump();
    await tester.tap(find.text('Sinkron').last);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(AppSessionController.instance.isGithubConnected, isTrue);
    expect(AppSessionController.instance.githubUsername, 'rafidev25');

    // Pop back -> GitHub tab is back to 07B with @rafidev25!
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(find.text('@rafidev25'), findsOneWidget);
    expect(find.text('Distribusi Skill dari Repo'), findsOneWidget);

    // 5. Riwayat Proyek (12C / 12D / 12E)
    await tester.tap(find.text('Akun'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Riwayat Proyek'));
    await tester.tap(find.text('Riwayat Proyek'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectHistoryScreen), findsOneWidget);
    expect(find.text('Semua (7)'), findsOneWidget);
    expect(find.text('Berjalan (2)'), findsOneWidget);
    expect(find.text('Selesai (5)'), findsOneWidget);

    await tester.tap(find.text('Berjalan (2)'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(find.text('2 proyek sedang aktif'), findsOneWidget);

    await tester.tap(find.text('Selesai (5)'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(
      find.text('5 proyek selesai • Portofolio terverifikasi'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();

    // 6. Keluar -> Center Alert Dialog (12F) -> Ya, Keluar -> AuthScreen (Login)
    await tester.ensureVisible(find.text('Keluar'));
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari Akun?'), findsOneWidget);
    expect(find.text('Ya, Keluar'), findsOneWidget);

    await tester.tap(find.text('Ya, Keluar'));
    await tester.pumpAndSettle();
    expect(AppSessionController.instance.isLoggedIn, isFalse);
    expect(find.byType(AuthScreen), findsOneWidget);
  });
}
