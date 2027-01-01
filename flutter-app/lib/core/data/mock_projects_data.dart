import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import '../models/student_models.dart';
import '../services/api_service.dart';

/// Status tahapan milestone pada Workspace Proyek (`10`).
enum MilestoneStatus { done, active, upcoming }

/// Model proyek dummy 100% sesuai desain FigCraft (05, 05B, 06, 06B, 13, 14, 09, 09B).
class MockProject {
  final String id;
  final String title;
  final String organization;
  final String shortOrganization;
  final String category;
  final int matchScore;
  final String matchLabel;
  final String nonGithubBadge;
  final String? homePopularBadge;
  final int quotaFilled;
  final int quotaTotal;
  final String deadline;
  final String shortDeadline;
  final List<String> skills;
  final List<String> matchedSkills;
  final List<String> learnableSkills;
  final String learnEstimate;
  final String shortSnippet;
  final String fullDescription;
  final String mentorName;
  final String mentorInitials;
  final String mentorRole;
  final List<String> teamInitials;
  final String shareUrl;
  final bool isHeroRecommendation;
  final bool isAiQuickPick;
  final bool defaultBookmarked;

  const MockProject({
    required this.id,
    required this.title,
    required this.organization,
    required this.shortOrganization,
    required this.category,
    required this.matchScore,
    required this.matchLabel,
    required this.nonGithubBadge,
    this.homePopularBadge,
    required this.quotaFilled,
    required this.quotaTotal,
    required this.deadline,
    required this.shortDeadline,
    required this.skills,
    required this.matchedSkills,
    required this.learnableSkills,
    required this.learnEstimate,
    required this.shortSnippet,
    required this.fullDescription,
    required this.mentorName,
    required this.mentorInitials,
    required this.mentorRole,
    required this.teamInitials,
    required this.shareUrl,
    this.isHeroRecommendation = false,
    this.isAiQuickPick = false,
    this.defaultBookmarked = false,
  });

  int get openSlots => (quotaTotal - quotaFilled).clamp(0, quotaTotal);
}

/// Model tahapan milestone di Workspace (`10`).
class MockMilestone {
  final String id;
  final String title;
  final String meta;
  final MilestoneStatus status;

  const MockMilestone({
    required this.id,
    required this.title,
    required this.meta,
    required this.status,
  });

  String get badgeLabel {
    switch (status) {
      case MilestoneStatus.done:
        return 'Selesai';
      case MilestoneStatus.active:
        return 'Berjalan';
      case MilestoneStatus.upcoming:
        return 'Mendatang';
    }
  }
}

/// Model item checklist tugas mahasiswa di Workspace (`10`).
class MockChecklistTask {
  final String id;
  final String title;
  final bool isDone;
  final String? dueBadge;

  const MockChecklistTask({
    required this.id,
    required this.title,
    required this.isDone,
    this.dueBadge,
  });

  MockChecklistTask copyWith({bool? isDone}) {
    return MockChecklistTask(
      id: id,
      title: title,
      isDone: isDone ?? this.isDone,
      dueBadge: dueBadge,
    );
  }
}

/// Model proyek aktif & workspace mahasiswa (`05` dan `10`).
class MockActiveWorkspace {
  final String id;
  final String title;
  final String milestoneSummary;
  final String sprintMeta;
  final int baseProgressPercent;
  final int completedMilestones;
  final int totalMilestones;
  final String deadlineLabel;
  final String daysRemainingLabel;
  final String teamLabel;
  final String activeMembersLabel;
  final List<String> teamInitials;
  final bool isEmeraldAccent;
  final List<MockMilestone> milestones;
  final List<MockChecklistTask> tasks;

  const MockActiveWorkspace({
    required this.id,
    required this.title,
    required this.milestoneSummary,
    required this.sprintMeta,
    required this.baseProgressPercent,
    required this.completedMilestones,
    required this.totalMilestones,
    required this.deadlineLabel,
    required this.daysRemainingLabel,
    required this.teamLabel,
    required this.activeMembersLabel,
    required this.teamInitials,
    required this.isEmeraldAccent,
    required this.milestones,
    required this.tasks,
  });

  int get completedTasksCount => tasks.where((t) => t.isDone).length;

  /// Persentase dinamis mengikuti checklist awal FigCraft (68% / 82%) dan
  /// menyesuaikan halus bila mahasiswa mencentang atau melepas tugas.
  int get dynamicProgressPercent {
    final defaultDone = id == 'ws-chatbot-rag' ? 2 : 2;
    final delta = completedTasksCount - defaultDone;
    return (baseProgressPercent + (delta * 6)).clamp(0, 100);
  }

  MockActiveWorkspace copyWith({List<MockChecklistTask>? tasks}) {
    return MockActiveWorkspace(
      id: id,
      title: title,
      milestoneSummary: milestoneSummary,
      sprintMeta: sprintMeta,
      baseProgressPercent: baseProgressPercent,
      completedMilestones: completedMilestones,
      totalMilestones: totalMilestones,
      deadlineLabel: deadlineLabel,
      daysRemainingLabel: daysRemainingLabel,
      teamLabel: teamLabel,
      activeMembersLabel: activeMembersLabel,
      teamInitials: teamInitials,
      isEmeraldAccent: isEmeraldAccent,
      milestones: milestones,
      tasks: tasks ?? this.tasks,
    );
  }
}

/// Controller state dummy terpusat untuk Tahap 3 (sinkron lintas Beranda,
/// Eksplorasi, Pencarian, Detail Proyek, dan Workspace).
class MockProjectsController extends ChangeNotifier {
  MockProjectsController._() {
    _resetInternal();
  }

  static final MockProjectsController instance = MockProjectsController._();

  static const String studentName = 'Rafi Pratama';
  static const String studentProdiShort = 'D3 TI UNS';
  static const int totalAvailableExploreProjects = 18;

  static const List<String> popularTopics = [
    'AI / Machine Learning',
    'Flutter',
    'Next.js',
    'IoT ESP32',
    'Computer Vision',
    'UI/UX Design',
  ];

  static const List<MockProject> _seedProjects = [
    MockProject(
      id: 'anomali-trafik',
      title: 'Sistem Deteksi Anomali Trafik Kampus',
      organization: 'Lab AI & Jaringan • UNS Madiun',
      shortOrganization: 'Lab AI & Jaringan',
      category: 'AI/ML',
      matchScore: 94,
      matchLabel: 'Sangat Cocok',
      nonGithubBadge: 'Populer',
      quotaFilled: 3,
      quotaTotal: 5,
      deadline: '12 Jan 2027',
      shortDeadline: '12 Jan',
      skills: ['Python', 'PyTorch', 'FastAPI', 'Docker', 'Grafana'],
      matchedSkills: ['Python', 'PyTorch', 'FastAPI', 'Docker'],
      learnableSkills: ['Grafana'],
      learnEstimate: 'Estimasi belajar ±3 hari',
      shortSnippet:
          'Pipeline deep learning real-time dengan Python dan PyTorch untuk deteksi anomali trafik jaringan kampus.',
      fullDescription:
          'Membangun pipeline deteksi anomali trafik jaringan kampus secara real-time berbasis deep learning serta dashboard monitoring terintegrasi API FastAPI dan visualisasi alert otomatis.',
      mentorName: 'Dr. Dedi Prakoso, M.Kom',
      mentorInitials: 'DP',
      mentorRole: 'Dosen Pembimbing • AI & Jaringan',
      teamInitials: ['AS', 'DR', 'NP'],
      shareUrl: 'projectmatch.ai/p/anomali-trafik',
      isHeroRecommendation: true,
      isAiQuickPick: true,
      defaultBookmarked: true,
    ),
    MockProject(
      id: 'deteksi-hoaks-ai',
      title: 'Platform Deteksi Hoaks Berita AI',
      organization: 'Lab Natural Language Processing • UNS',
      shortOrganization: 'Lab NLP • UNS',
      category: 'AI/ML',
      matchScore: 94,
      matchLabel: 'Sangat Cocok',
      nonGithubBadge: 'Populer',
      homePopularBadge: 'Populer',
      quotaFilled: 3,
      quotaTotal: 5,
      deadline: '18 Jan 2027',
      shortDeadline: '18 Jan',
      skills: ['Python', 'IndoBERT', 'FastAPI'],
      matchedSkills: ['Python', 'FastAPI'],
      learnableSkills: ['IndoBERT'],
      learnEstimate: 'Estimasi belajar ±4 hari',
      shortSnippet:
          'Klasifikasi berita otomatis berbasis IndoBERT dengan API FastAPI untuk verifikasi cepat di lingkungan kampus.',
      fullDescription:
          'Membangun platform klasifikasi berita otomatis berbasis IndoBERT dengan layanan REST API FastAPI untuk verifikasi informasi cepat serta dashboard transparansi sumber bagi mahasiswa.',
      mentorName: 'Dr. Ratna Sari, M.Cs',
      mentorInitials: 'RS',
      mentorRole: 'Dosen Pembimbing • NLP & AI',
      teamInitials: ['RP', 'MA', 'NK'],
      shareUrl: 'projectmatch.ai/p/deteksi-hoaks-ai',
      defaultBookmarked: false,
    ),
    MockProject(
      id: 'smart-grid-monitoring',
      title: 'Dashboard Monitoring Smart Grid',
      organization: 'Lab Rekayasa Energi • Politeknik Madiun',
      shortOrganization: 'Lab Rekayasa Energi',
      category: 'IoT',
      matchScore: 89,
      matchLabel: 'Cocok Tinggi',
      nonGithubBadge: 'Terbaru',
      homePopularBadge: 'Baru',
      quotaFilled: 2,
      quotaTotal: 4,
      deadline: '22 Jan 2027',
      shortDeadline: '22 Jan',
      skills: ['Flutter', 'MQTT', 'Supabase'],
      matchedSkills: ['Flutter', 'Supabase'],
      learnableSkills: ['MQTT'],
      learnEstimate: 'Estimasi belajar ±2 hari',
      shortSnippet:
          'Monitoring beban listrik dan panel surya kampus secara real-time memakai Flutter, protokol MQTT, dan Supabase.',
      fullDescription:
          'Mengembangkan aplikasi dashboard monitoring jaringan smart grid dan energi terbarukan kampus secara real-time menggunakan Flutter, protokol telemetri MQTT, serta sinkronisasi cloud Supabase.',
      mentorName: 'Ir. Hendra Wijaya, M.T',
      mentorInitials: 'HW',
      mentorRole: 'Dosen Pembimbing • Rekayasa Energi',
      teamInitials: ['BS', 'FA'],
      shareUrl: 'projectmatch.ai/p/smart-grid',
      defaultBookmarked: true,
    ),
    MockProject(
      id: 'absensi-biometrik',
      title: 'Aplikasi Absensi Kampus Biometrik',
      organization: 'UPT TIK & Lab Mobile • UNS Madiun',
      shortOrganization: 'UPT TIK & Lab Mobile',
      category: 'Mobile',
      matchScore: 84,
      matchLabel: 'Cocok Tinggi',
      nonGithubBadge: 'Slot Terbuka',
      quotaFilled: 4,
      quotaTotal: 6,
      deadline: '29 Jan 2027',
      shortDeadline: '29 Jan',
      skills: ['Kotlin', 'TensorFlow', 'PostgreSQL'],
      matchedSkills: ['TensorFlow', 'PostgreSQL'],
      learnableSkills: ['Kotlin'],
      learnEstimate: 'Estimasi belajar ±5 hari',
      shortSnippet:
          'Aplikasi presensi perkuliahan dengan verifikasi wajah on-device berbasis TensorFlow Lite dan geofencing ruang kelas.',
      fullDescription:
          'Merancang aplikasi presensi mahasiswa berbasis biometrik wajah on-device menggunakan Android Kotlin, TensorFlow Lite untuk anti-spoofing, serta integrasi basis data PostgreSQL UPT TIK.',
      mentorName: 'Budi Santoso, M.Kom',
      mentorInitials: 'BS',
      mentorRole: 'Koordinator • UPT TIK & Mobile',
      teamInitials: ['AD', 'RK', 'LN'],
      shareUrl: 'projectmatch.ai/p/absensi-biometrik',
      defaultBookmarked: false,
    ),
    MockProject(
      id: 'rekomendasi-pariwisata',
      title: 'Sistem Rekomendasi Pariwisata Lokal',
      organization: 'Pusat Inovasi Digital • Pemkot Madiun',
      shortOrganization: 'Pusat Inovasi Digital',
      category: 'Web',
      matchScore: 79,
      matchLabel: 'Cukup Cocok',
      nonGithubBadge: 'Slot Terbuka',
      quotaFilled: 2,
      quotaTotal: 5,
      deadline: '04 Feb 2027',
      shortDeadline: '04 Feb',
      skills: ['Next.js', 'Python', 'PostgreSQL'],
      matchedSkills: ['Python', 'PostgreSQL'],
      learnableSkills: ['Next.js'],
      learnEstimate: 'Estimasi belajar ±4 hari',
      shortSnippet:
          'Portal eksplorasi pariwisata Kota Madiun dengan rekomendasi itinerary personalisasi berbasis machine learning.',
      fullDescription:
          'Membangun portal web pariwisata cerdas Kota Madiun yang merekomendasikan destinasi, kuliner, dan rute kunjungan berdasarkan preferensi wisatawan memakai Next.js, Python, dan PostgreSQL.',
      mentorName: 'Siti Rahayu, M.T',
      mentorInitials: 'SR',
      mentorRole: 'Mentor Mitra • Pemkot Madiun',
      teamInitials: ['DW', 'AR'],
      shareUrl: 'projectmatch.ai/p/pariwisata-lokal',
      defaultBookmarked: false,
    ),
    MockProject(
      id: 'asisten-akademik-llm',
      title: 'Asisten Akademik LLM Mahasiswa',
      organization: 'Lab Sistem Cerdas • UNS Madiun',
      shortOrganization: 'Lab Sistem Cerdas',
      category: 'AI/ML',
      matchScore: 89,
      matchLabel: 'Cocok Tinggi',
      nonGithubBadge: 'Terbaru',
      quotaFilled: 2,
      quotaTotal: 4,
      deadline: '26 Jan 2027',
      shortDeadline: '26 Jan',
      skills: ['Python', 'Next.js', 'FastAPI'],
      matchedSkills: ['Python', 'FastAPI'],
      learnableSkills: ['Next.js'],
      learnEstimate: 'Estimasi belajar ±3 hari',
      shortSnippet:
          'Asisten percakapan berbasis LLM untuk membantu mahasiswa menelusuri silabus, KRS, dan peraturan akademik.',
      fullDescription:
          'Mengembangkan asisten virtual berbasis Large Language Model dengan retrieval dokumen akademik kampus menggunakan backend Python FastAPI dan antarmuka web Next.js.',
      mentorName: 'Dr. Dedi Prakoso, M.Kom',
      mentorInitials: 'DP',
      mentorRole: 'Dosen Pembimbing • Sistem Cerdas',
      teamInitials: ['RP', 'DR'],
      shareUrl: 'projectmatch.ai/p/asisten-llm',
      defaultBookmarked: false,
    ),
    MockProject(
      id: 'smart-campus-vision',
      title: 'Smart Campus Vision',
      organization: 'Capstone AI • UNS Madiun',
      shortOrganization: 'Capstone AI',
      category: 'AI/ML',
      matchScore: 91,
      matchLabel: 'Sangat Cocok',
      nonGithubBadge: 'Populer',
      quotaFilled: 3,
      quotaTotal: 4,
      deadline: '20 Jan 2027',
      shortDeadline: '20 Jan',
      skills: ['Python', 'PyTorch', 'Computer Vision', 'FastAPI'],
      matchedSkills: ['Python', 'PyTorch', 'FastAPI'],
      learnableSkills: ['Computer Vision'],
      learnEstimate: 'Estimasi belajar ±3 hari',
      shortSnippet:
          'Analisis okupansi ruang kuliah dan kepadatan area parkir kampus secara real-time memakai computer vision.',
      fullDescription:
          'Membangun sistem computer vision berbasis PyTorch untuk memantau okupansi ruang kelas, perpustakaan, serta area parkir kampus secara anonim dengan API FastAPI.',
      mentorName: 'Dr. Arif Nugroho, M.Cs',
      mentorInitials: 'AN',
      mentorRole: 'Dosen Pembimbing • Capstone AI',
      teamInitials: ['AS', 'NP', 'FA'],
      shareUrl: 'projectmatch.ai/p/smart-campus-vision',
      isAiQuickPick: true,
      defaultBookmarked: false,
    ),
  ];

  static const List<MockActiveWorkspace> _seedWorkspaces = [
    MockActiveWorkspace(
      id: 'ws-chatbot-rag',
      title: 'Chatbot Akademik RAG',
      milestoneSummary: 'Milestone 2/4 • Integrasi UI & API',
      sprintMeta: 'Sprint 2  •  Tenggat 18 Jan 2027',
      baseProgressPercent: 68,
      completedMilestones: 2,
      totalMilestones: 4,
      deadlineLabel: 'Deadline: 5 hari lagi',
      daysRemainingLabel: '5 hari tersisa',
      teamLabel: 'Tim 4 mahasiswa',
      activeMembersLabel: '4 anggota aktif',
      teamInitials: ['RP', 'AS', 'DR', 'NP'],
      isEmeraldAccent: false,
      milestones: [
        MockMilestone(
          id: 'm1',
          title: '1. Riset & Dataset Dokumen',
          meta: 'Deadline: 2 Jan 2027  •  100% rampung',
          status: MilestoneStatus.done,
        ),
        MockMilestone(
          id: 'm2',
          title: '2. Pipeline RAG & Integrasi API',
          meta: 'Deadline: 12 Jan 2027  •  Sprint aktif',
          status: MilestoneStatus.active,
        ),
        MockMilestone(
          id: 'm3',
          title: '3. Evaluasi Akurasi & Uji Kampus',
          meta: 'Deadline: 24 Jan 2027  •  Tahap M3',
          status: MilestoneStatus.upcoming,
        ),
        MockMilestone(
          id: 'm4',
          title: '4. Deployment & Presentasi Akhir',
          meta: 'Deadline: 30 Jan 2027  •  Tahap M4',
          status: MilestoneStatus.upcoming,
        ),
      ],
      tasks: [
        MockChecklistTask(
          id: 't1',
          title: 'Chunking PDF pedoman akademik',
          isDone: true,
        ),
        MockChecklistTask(
          id: 't2',
          title: 'Setup endpoint FastAPI /query',
          isDone: true,
        ),
        MockChecklistTask(
          id: 't3',
          title: 'Integrasi halaman chat Flutter',
          isDone: false,
          dueBadge: 'Hari ini',
        ),
        MockChecklistTask(
          id: 't4',
          title: 'Review akurasi bersama mentor',
          isDone: false,
        ),
      ],
    ),
    MockActiveWorkspace(
      id: 'ws-smart-parking',
      title: 'Smart Parking IoT Kampus',
      milestoneSummary: 'Milestone 3/4 • Kalibrasi Sensor',
      sprintMeta: 'Sprint 3  •  Tenggat 22 Jan 2027',
      baseProgressPercent: 82,
      completedMilestones: 3,
      totalMilestones: 4,
      deadlineLabel: 'Deadline: 9 hari lagi',
      daysRemainingLabel: '9 hari tersisa',
      teamLabel: 'Tim 3 mahasiswa',
      activeMembersLabel: '3 anggota aktif',
      teamInitials: ['RP', 'BS', 'FA'],
      isEmeraldAccent: true,
      milestones: [
        MockMilestone(
          id: 'sp-m1',
          title: '1. Skematik ESP32 & Sensor Ultrasonik',
          meta: 'Deadline: 28 Des 2026  •  100% rampung',
          status: MilestoneStatus.done,
        ),
        MockMilestone(
          id: 'sp-m2',
          title: '2. Broker MQTT & Backend Telemetri',
          meta: 'Deadline: 6 Jan 2027  •  100% rampung',
          status: MilestoneStatus.done,
        ),
        MockMilestone(
          id: 'sp-m3',
          title: '3. Kalibrasi Sensor & Uji Lapangan',
          meta: 'Deadline: 16 Jan 2027  •  Sprint aktif',
          status: MilestoneStatus.active,
        ),
        MockMilestone(
          id: 'sp-m4',
          title: '4. Integrasi Peta Slot & Serah Terima',
          meta: 'Deadline: 22 Jan 2027  •  Tahap M4',
          status: MilestoneStatus.upcoming,
        ),
      ],
      tasks: [
        MockChecklistTask(
          id: 'sp-t1',
          title: 'Kalibrasi jarak ultrasonik blok A1–A8',
          isDone: true,
        ),
        MockChecklistTask(
          id: 'sp-t2',
          title: 'Uji stabilitas koneksi Wi-Fi ESP32',
          isDone: true,
        ),
        MockChecklistTask(
          id: 'sp-t3',
          title: 'Sinkronisasi status slot ke aplikasi',
          isDone: false,
          dueBadge: 'Hari ini',
        ),
        MockChecklistTask(
          id: 'sp-t4',
          title: 'Dokumentasi pengujian bersama lab',
          isDone: false,
        ),
      ],
    ),
  ];

  late Set<String> _bookmarkedIds;
  late Set<String> _appliedIds;
  late List<String> _recentSearches;
  late List<MockActiveWorkspace> _workspaces;
  List<MockProject> _liveProjects = const [];
  bool _hasLoadedLive = false;
  bool _isLoadingLive = false;

  void _resetInternal() {
    _bookmarkedIds = AppConfig.useMockMode
        ? _seedProjects
            .where((p) => p.defaultBookmarked)
            .map((p) => p.id)
            .toSet()
        : <String>{};
    _appliedIds = <String>{};
    _recentSearches = <String>[
      'Flutter AI',
      'FastAPI',
      'Next.js',
    ];
    _workspaces = AppConfig.useMockMode
        ? List<MockActiveWorkspace>.from(_seedWorkspaces)
        : <MockActiveWorkspace>[];
    _liveProjects = const [];
    _hasLoadedLive = false;
    _isLoadingLive = false;
  }

  @visibleForTesting
  void resetForTesting() {
    _resetInternal();
    notifyListeners();
  }

  bool get isLoadingLive => _isLoadingLive;
  bool get hasLoadedLive => _hasLoadedLive;

  List<MockProject> get _activeSource =>
      AppConfig.useMockMode ? _seedProjects : _liveProjects;

  int get exploreTotalCount =>
      AppConfig.useMockMode ? totalAvailableExploreProjects : _liveProjects.length;

  List<MockProject> get allProjects => _activeSource;

  /// Urutan eksplorasi sesuai FigCraft `06` / `06B`.
  List<MockProject> get exploreProjects {
    if (!AppConfig.useMockMode) {
      return List<MockProject>.unmodifiable(_liveProjects);
    }
    const orderedIds = [
      'deteksi-hoaks-ai',
      'smart-grid-monitoring',
      'absensi-biometrik',
      'rekomendasi-pariwisata',
      'anomali-trafik',
      'smart-campus-vision',
      'asisten-akademik-llm',
    ];
    return orderedIds
        .map((id) => _seedProjects.firstWhere((p) => p.id == id))
        .toList();
  }

  MockProject? get heroRecommendationOrNull {
    final source = _activeSource;
    if (source.isEmpty) return null;
    return source.firstWhere(
      (p) => p.isHeroRecommendation,
      orElse: () => source.first,
    );
  }

  MockProject get heroRecommendation =>
      heroRecommendationOrNull ?? _seedProjects.first;

  List<MockProject> get homePopularProjects {
    final source = _activeSource;
    if (!AppConfig.useMockMode) {
      if (source.length <= 1) return const [];
      return source.skip(1).take(4).toList();
    }
    return source.where((p) => p.homePopularBadge != null).toList();
  }

  List<MockProject> get aiQuickSuggestions {
    final source = _activeSource;
    if (!AppConfig.useMockMode) {
      return source.take(3).toList();
    }
    return source.where((p) => p.isAiQuickPick).toList();
  }

  List<MockProject> get bookmarkedProjects =>
      _activeSource.where((p) => _bookmarkedIds.contains(p.id)).toList();

  Future<void> loadFromBackend({bool refreshLive = false}) async {
    if (AppConfig.useMockMode) return;
    if (_isLoadingLive) return;
    _isLoadingLive = true;
    notifyListeners();

    try {
      if (refreshLive) {
        try {
          await ApiService.instance.refreshLiveJobs();
        } catch (_) {}
      }

      final results = await Future.wait<dynamic>([
        ApiService.instance
            .getMyRecommendations()
            .catchError((_) => <RecommendationItem>[]),
        ApiService.instance.getJobs().catchError((_) => <JobVacancy>[]),
        ApiService.instance
            .getMyBookmarks()
            .catchError((_) => <JobVacancy>[]),
      ]);

      final recs = results[0] as List<RecommendationItem>;
      final jobs = results[1] as List<JobVacancy>;
      final bookmarks = results[2] as List<JobVacancy>;

      final recByJobId = <String, RecommendationItem>{
        for (final r in recs) r.job.id: r,
      };
      final bookmarkedSet = <String>{
        for (final b in bookmarks) b.id,
      };

      final mergedJobs = <String, JobVacancy>{};
      for (final r in recs) {
        mergedJobs[r.job.id] = r.job;
      }
      for (final j in jobs) {
        mergedJobs.putIfAbsent(j.id, () => j);
        if (j.isBookmarked) bookmarkedSet.add(j.id);
      }

      final mapped = <MockProject>[];
      final jobList = mergedJobs.values.toList();
      jobList.sort((a, b) {
        final sa = recByJobId[a.id]?.matchPercentage ?? a.matchPercentage ?? 0;
        final sb = recByJobId[b.id]?.matchPercentage ?? b.matchPercentage ?? 0;
        return sb.compareTo(sa);
      });

      for (var i = 0; i < jobList.length; i++) {
        final job = jobList[i];
        final rec = recByJobId[job.id];
        final score = rec?.matchPercentage ?? job.matchPercentage ?? 0;
        final skills = job.requiredSkillTags;
        final matched = <String>[];
        final learnable = <String>[];
        if (rec != null && rec.scoreBreakdown.isNotEmpty) {
          for (final item in rec.scoreBreakdown) {
            if (item.studentScore >= item.requiredScore) {
              matched.add(item.skill);
            } else {
              learnable.add(item.skill);
            }
          }
        }
        if (matched.isEmpty && learnable.isEmpty && skills.isNotEmpty) {
          matched.addAll(skills.take(2));
          learnable.addAll(skills.skip(2));
        }

        final org = (job.companyOrClient != null &&
                job.companyOrClient!.trim().isNotEmpty)
            ? job.companyOrClient!.trim()
            : job.platformSource.toUpperCase();
        final matchLabel = score >= 80
            ? 'Sangat Cocok'
            : (score >= 60
                ? 'Cocok Tinggi'
                : (score >= 40 ? 'Cukup Cocok' : 'Relevan'));

        mapped.add(
          MockProject(
            id: job.id,
            title: job.title,
            organization: '$org • ${job.platformSource.toUpperCase()}',
            shortOrganization: org,
            category: _inferCategory(job),
            matchScore: score,
            matchLabel: matchLabel,
            nonGithubBadge: job.platformSource.toUpperCase(),
            homePopularBadge: i == 1 ? 'Populer' : (i == 2 ? 'Baru' : null),
            quotaFilled: 1,
            quotaTotal: 5,
            deadline: job.budgetOrSalary ?? job.jobType.toUpperCase(),
            shortDeadline: job.budgetOrSalary ?? job.platformSource.toUpperCase(),
            skills: skills.isNotEmpty ? skills : [job.platformSource.toUpperCase()],
            matchedSkills: matched,
            learnableSkills: learnable,
            learnEstimate: 'Estimasi adaptasi ±3 hari',
            shortSnippet: job.description,
            fullDescription: job.description,
            mentorName: org,
            mentorInitials: _initialsOf(org),
            mentorRole: '${job.platformSource.toUpperCase()} • ${job.jobType}',
            teamInitials: const ['PM', 'AI'],
            shareUrl: job.externalUrl,
            isHeroRecommendation: i == 0,
            isAiQuickPick: i < 3,
            defaultBookmarked: bookmarkedSet.contains(job.id),
          ),
        );
      }

      _liveProjects = mapped;
      _bookmarkedIds = bookmarkedSet;
      _hasLoadedLive = true;
    } finally {
      _isLoadingLive = false;
      notifyListeners();
    }
  }

  static String _inferCategory(JobVacancy job) {
    final text =
        '${job.title} ${job.description} ${job.requiredSkillTags.join(' ')}'
            .toLowerCase();
    if (text.contains('ai') ||
        text.contains('llm') ||
        text.contains('ml') ||
        text.contains('python') ||
        text.contains('pytorch')) {
      return 'AI/ML';
    }
    if (text.contains('flutter') ||
        text.contains('android') ||
        text.contains('ios') ||
        text.contains('mobile')) {
      return 'Mobile';
    }
    if (text.contains('iot') || text.contains('esp32')) {
      return 'IoT';
    }
    return 'Web';
  }

  static String _initialsOf(String text) {
    final parts = text
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PM';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  List<MockActiveWorkspace> get activeWorkspaces =>
      List<MockActiveWorkspace>.unmodifiable(_workspaces);

  List<String> get recentSearches => List<String>.unmodifiable(_recentSearches);

  bool isBookmarked(String projectId) => _bookmarkedIds.contains(projectId);

  bool isApplied(String projectId) => _appliedIds.contains(projectId);

  Future<void> toggleBookmark(String projectId) async {
    final wasBookmarked = _bookmarkedIds.contains(projectId);
    if (wasBookmarked) {
      _bookmarkedIds.remove(projectId);
    } else {
      _bookmarkedIds.add(projectId);
    }
    notifyListeners();

    if (!AppConfig.useMockMode) {
      try {
        if (wasBookmarked) {
          await ApiService.instance.removeBookmark(projectId);
        } else {
          await ApiService.instance.bookmarkJob(projectId);
        }
      } catch (_) {
        if (wasBookmarked) {
          _bookmarkedIds.add(projectId);
        } else {
          _bookmarkedIds.remove(projectId);
        }
        notifyListeners();
      }
    }
  }

  void markApplied(String projectId) {
    if (_appliedIds.add(projectId)) {
      notifyListeners();
    }
  }

  void addRecentSearch(String query) {
    final cleaned = query.trim();
    if (cleaned.isEmpty) return;
    _recentSearches.removeWhere(
      (item) => item.toLowerCase() == cleaned.toLowerCase(),
    );
    _recentSearches.insert(0, cleaned);
    if (_recentSearches.length > 6) {
      _recentSearches = _recentSearches.sublist(0, 6);
    }
    notifyListeners();
  }

  void removeRecentSearch(String query) {
    _recentSearches.remove(query);
    notifyListeners();
  }

  void clearRecentSearches() {
    if (_recentSearches.isEmpty) return;
    _recentSearches.clear();
    notifyListeners();
  }

  MockActiveWorkspace getWorkspaceById(String id) {
    return _workspaces.firstWhere(
      (w) => w.id == id,
      orElse: () => _workspaces.first,
    );
  }

  void toggleWorkspaceTask(String workspaceId, String taskId) {
    final index = _workspaces.indexWhere((w) => w.id == workspaceId);
    if (index == -1) return;
    final ws = _workspaces[index];
    final updatedTasks = ws.tasks.map((task) {
      if (task.id != taskId) return task;
      return task.copyWith(isDone: !task.isDone);
    }).toList();
    _workspaces[index] = ws.copyWith(tasks: updatedTasks);
    notifyListeners();
  }

  /// Pencarian cerdas berdasarkan query & cakupan (`Semua`, `Proyek`, `Skill`, `Lab/Instansi`).
  List<MockProject> searchProjects(
    String rawQuery, {
    String scope = 'Semua',
  }) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return const [];

    final tokens = query
        .split(RegExp(r'[\s+,/]+'))
        .where((token) => token.trim().isNotEmpty)
        .toList();

    final matches = _activeSource.where((project) {
      final title = project.title.toLowerCase();
      final org = project.organization.toLowerCase();
      final skills = project.skills.map((s) => s.toLowerCase()).toList();
      final snippet = project.shortSnippet.toLowerCase();
      final category = project.category.toLowerCase();

      bool tokenMatches(String token) {
        switch (scope) {
          case 'Proyek':
            return title.contains(token) || snippet.contains(token);
          case 'Skill':
            return skills.any((s) => s.contains(token)) ||
                category.contains(token);
          case 'Lab/Instansi':
            return org.contains(token);
          default:
            return title.contains(token) ||
                org.contains(token) ||
                skills.any((s) => s.contains(token)) ||
                snippet.contains(token) ||
                category.contains(token);
        }
      }

      return tokens.any(tokenMatches);
    }).toList();

    // Urutkan sesuai FigCraft `14`: saat query mengandung AI / Python,
    // pastikan Platform Deteksi Hoaks Berita AI -> Anomali Trafik -> Asisten LLM tampil paling atas.
    matches.sort((a, b) {
      int scoreFor(MockProject p) {
        var score = p.matchScore;
        final title = p.title.toLowerCase();
        final skills = p.skills.map((s) => s.toLowerCase()).toList();
        for (final token in tokens) {
          if (title.contains(token)) score += 6;
          if (skills.any((s) => s == token || s.contains(token))) score += 5;
        }
        if (p.id == 'deteksi-hoaks-ai' && query.contains('ai')) score += 4;
        if (p.id == 'anomali-trafik' && query.contains('python')) score += 3;
        return score;
      }

      return scoreFor(b).compareTo(scoreFor(a));
    });

    return matches;
  }
}
