import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:projectmatch_ai/core/config/app_config.dart';
import 'package:projectmatch_ai/core/data/mock_projects_data.dart';
import 'package:projectmatch_ai/core/state/app_session_controller.dart';
import 'package:projectmatch_ai/core/theme/app_theme.dart';
import 'package:projectmatch_ai/features/main/main_shell_screen.dart';
import 'package:projectmatch_ai/features/projects/project_detail_screen.dart';
import 'package:projectmatch_ai/features/projects/workspace_screen.dart';
import 'package:projectmatch_ai/features/search/search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    AppConfig.useMockMode = true;
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AppSessionController.instance.resetForTesting();
    await AppSessionController.instance.init();
    MockProjectsController.instance.resetForTesting();
  });

  testWidgets(
      'MainShellScreen renders 05 connected & 05B disconnected states, notification badge, and IndexedStack navbar',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const MainShellScreen(animateNavbarEntrance: true),
      ),
    );

    // Wait for 650ms initial skeleton + fade
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.byType(IndexedStack), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);

    // 05 - Connected GitHub assertions
    expect(find.textContaining('Halo, Rafi Pratama'), findsOneWidget);
    expect(find.text('Sistem Deteksi Anomali Trafik Kampus'), findsOneWidget);
    expect(find.text('94% Cocok'), findsWidgets);
    expect(find.text('Chatbot Akademik RAG'), findsOneWidget);
    expect(find.text('68%'), findsOneWidget);
    expect(find.text('Smart Parking IoT Kampus'), findsOneWidget);
    expect(find.text('82%'), findsOneWidget);
    expect(find.text('3'), findsOneWidget); // Unread badge

    // Hide notification badge when unreadNotifications == 0
    await AppSessionController.instance.setUnreadNotifications(0);
    await tester.pumpAndSettle();
    expect(find.text('3'), findsNothing);

    // Switch GitHub state -> false (05B)
    await AppSessionController.instance.setGithubConnected(false);
    await tester.pumpAndSettle();
    expect(
      find.text('Hubungkan GitHub untuk Rekomendasi Proyek Akurat'),
      findsOneWidget,
    );
    expect(find.text('Belum Sync'), findsOneWidget);
    expect(find.text('Proyek Populer Minggu Ini'), findsOneWidget);

    // Switch to Proyek tab -> 06B (disconnected)
    await tester.tap(find.text('Proyek'));
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pumpAndSettle();
    expect(find.text('Eksplorasi Proyek'), findsOneWidget);
    expect(find.text('Hubungkan'), findsOneWidget);
    expect(find.text('Populer'), findsWidgets);
    expect(find.text('Terbaru'), findsWidgets);

    // Reconnect GitHub -> 06 (connected)
    await AppSessionController.instance.setGithubConnected(true);
    await tester.pumpAndSettle();
    expect(find.text('Urut: Kecocokan AI'), findsOneWidget);
    expect(find.text('94% Cocok'), findsWidgets);
  });

  testWidgets('SearchScreen transitions from 13 (Focus & Suggestions) to 14 (Search Results)',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const MainShellScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // Tap Search Bar on Beranda -> opens SearchScreen (13)
    await tester.tap(find.text('Cari proyek AI, Web, Mobile...'));
    await tester.pumpAndSettle();

    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.text('Pencarian Terakhir'), findsOneWidget);
    expect(find.text('Skill & Topik Populer'), findsOneWidget);
    expect(find.text('Saran Cepat AI Untukmu'), findsOneWidget);

    // Select a topic chip -> triggers Shimmer -> Fade -> Results (14)
    await tester.tap(find.text('AI / Machine Learning'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.textContaining('Semua ('), findsOneWidget);
    expect(find.textContaining('Proyek ('), findsOneWidget);
    expect(find.text('Lab/Instansi'), findsOneWidget);
  });

  testWidgets(
      'Detail Proyek (09), Share Sheet (09B), and Workspace (10) work smoothly via cupertinoRoute',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MainShellScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // 1. Open Hero recommendation -> ProjectDetailScreen (09)
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
    expect(find.text('AI Match Breakdown'), findsOneWidget);
    expect(find.text('Dr. Dedi Prakoso, M.Kom'), findsOneWidget);

    // 2. Tap Share icon -> Share Sheet (09B)
    await tester.tap(find.byTooltip('Bagikan Proyek'));
    await tester.pumpAndSettle();
    expect(find.text('Bagikan Proyek'), findsOneWidget);
    expect(find.text('projectmatch.ai/p/anomali-trafik'), findsOneWidget);
    expect(find.text('Salin'), findsOneWidget);
    expect(find.text('Kirim ke Rekan Tim ProjectMatch'), findsOneWidget);

    // Dismiss share sheet & pop detail screen
    await tester.tap(find.text('Salin'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    // 3. Open Active Project on Beranda -> WorkspaceScreen (10)
    await tester.ensureVisible(find.text('Chatbot Akademik RAG'));
    await tester.tap(find.text('Chatbot Akademik RAG'));
    await tester.pumpAndSettle();
    expect(find.byType(WorkspaceScreen), findsOneWidget);
    expect(find.text('Progress Keseluruhan'), findsOneWidget);
    expect(find.text('Checklist Tugas Mahasiswa'), findsOneWidget);
    expect(find.text('2/4 selesai'), findsOneWidget);

    // Toggle checklist task -> count updates to 3/4 selesai
    await tester.ensureVisible(find.text('Integrasi halaman chat Flutter'));
    await tester.tap(find.text('Integrasi halaman chat Flutter'));
    await tester.pumpAndSettle();
    expect(find.text('3/4 selesai'), findsOneWidget);
  });
}
