import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/student_models.dart';
import '../services/api_service.dart';
import '../state/app_session_controller.dart';

/// Status undangan kolaborasi atau lamaran proyek pada tab Komunitas (`07`/`07D`).
enum InvitationStatus { pending, accepted, rejected }

/// Kategori notifikasi pada halaman Notifikasi (`11`, `11B`, `11C`, `11D`).
enum NotificationCategory { lamaran, proyek }

/// Jenis ikon visual notifikasi.
enum NotificationIconType { accepted, invite, deadline, review, github }

/// Model rekan mahasiswa untuk Komunitas (`07`), Tersimpan (`07E`),
/// Profil Publik (`07F`), dan Cari Rekan (`07G`).
class MockPeer {
  final String id;
  final String name;
  final String initials;
  final Color avatarColor;
  final String shortMeta;
  final String fullAcademicMeta;
  final String roleHeadline;
  final String githubUsername;
  final int matchScore;
  final List<String> skills;
  final List<String> complementarySkills;
  final List<String> sharedSkills;
  final int activeProjects;
  final int completedProjects;
  final int githubScore;
  final bool readyToCollaborate;
  final bool isSameCampus;
  final String category;
  final bool isFindPeersRoster;
  final bool defaultSaved;
  final String featuredProjectTitle;
  final String featuredProjectRole;
  final String featuredProjectYear;
  final List<String> featuredProjectSkills;
  final String featuredRepoName;
  final int featuredRepoStars;
  final String featuredRepoLanguage;
  final String featuredRepoTag;
  final String featuredRepoDescription;

  const MockPeer({
    required this.id,
    required this.name,
    required this.initials,
    required this.avatarColor,
    required this.shortMeta,
    required this.fullAcademicMeta,
    required this.roleHeadline,
    required this.githubUsername,
    required this.matchScore,
    required this.skills,
    required this.complementarySkills,
    required this.sharedSkills,
    required this.activeProjects,
    required this.completedProjects,
    required this.githubScore,
    this.readyToCollaborate = true,
    this.isSameCampus = true,
    required this.category,
    this.isFindPeersRoster = false,
    this.defaultSaved = false,
    required this.featuredProjectTitle,
    required this.featuredProjectRole,
    required this.featuredProjectYear,
    required this.featuredProjectSkills,
    required this.featuredRepoName,
    required this.featuredRepoStars,
    required this.featuredRepoLanguage,
    required this.featuredRepoTag,
    required this.featuredRepoDescription,
  });
}

/// Model undangan masuk (`07D - Undangan Masuk`).
class MockIncomingInvitation {
  final String id;
  final String senderPeerId;
  final String senderName;
  final String senderInitials;
  final Color avatarColor;
  final String projectTitle;
  final String roleLabel;
  final int matchScore;
  final String? message;
  final String? timeAgo;
  final InvitationStatus status;

  const MockIncomingInvitation({
    required this.id,
    required this.senderPeerId,
    required this.senderName,
    required this.senderInitials,
    required this.avatarColor,
    required this.projectTitle,
    required this.roleLabel,
    required this.matchScore,
    this.message,
    this.timeAgo,
    this.status = InvitationStatus.pending,
  });

  MockIncomingInvitation copyWith({InvitationStatus? status}) {
    return MockIncomingInvitation(
      id: id,
      senderPeerId: senderPeerId,
      senderName: senderName,
      senderInitials: senderInitials,
      avatarColor: avatarColor,
      projectTitle: projectTitle,
      roleLabel: roleLabel,
      matchScore: matchScore,
      message: message,
      timeAgo: timeAgo,
      status: status ?? this.status,
    );
  }
}

/// Model status lamaran / ajakan terkirim (`07` & `07D`).
class MockApplicationStatus {
  final String id;
  final String title;
  final String subtitle;
  final InvitationStatus status;

  const MockApplicationStatus({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
  });
}

/// Model distribusi bahasa/skill dari repo GitHub (`07B`).
class MockSkillDistribution {
  final String label;
  final int percent;
  final Color color;

  const MockSkillDistribution({
    required this.label,
    required this.percent,
    required this.color,
  });
}

/// Model repositori teranalisis GitHub (`07B`).
class MockGithubRepo {
  final String name;
  final String description;
  final String badgeLabel;
  final Color badgeColor;
  final List<String> tags;
  final int stars;
  final String updatedAgo;

  const MockGithubRepo({
    required this.name,
    required this.description,
    required this.badgeLabel,
    required this.badgeColor,
    required this.tags,
    required this.stars,
    required this.updatedAgo,
  });
}

/// Model item notifikasi (`11`, `11B`, `11C`, `11D`).
class MockNotificationItem {
  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final NotificationCategory category;
  final NotificationIconType iconType;
  final String? statusBadge;
  final Color? statusBadgeColor;
  final bool isRead;
  final bool hasInviteActions;
  final bool inviteAccepted;
  final String? relatedProjectId;
  final String? relatedWorkspaceId;

  const MockNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.category,
    required this.iconType,
    this.statusBadge,
    this.statusBadgeColor,
    required this.isRead,
    this.hasInviteActions = false,
    this.inviteAccepted = false,
    this.relatedProjectId,
    this.relatedWorkspaceId,
  });

  MockNotificationItem copyWith({
    bool? isRead,
    bool? inviteAccepted,
    String? statusBadge,
    Color? statusBadgeColor,
  }) {
    return MockNotificationItem(
      id: id,
      title: title,
      body: body,
      timeLabel: timeLabel,
      category: category,
      iconType: iconType,
      statusBadge: statusBadge ?? this.statusBadge,
      statusBadgeColor: statusBadgeColor ?? this.statusBadgeColor,
      isRead: isRead ?? this.isRead,
      hasInviteActions: hasInviteActions,
      inviteAccepted: inviteAccepted ?? this.inviteAccepted,
      relatedProjectId: relatedProjectId,
      relatedWorkspaceId: relatedWorkspaceId,
    );
  }
}

/// Model riwayat proyek mahasiswa (`12C`, `12D`, `12E`).
class MockHistoryProject {
  final String id;
  final String title;
  final String organizationMeta;
  final String roleLabel;
  final bool isOngoing;
  final int progressPercent;
  final bool isEmeraldBar;
  final String? workspaceId;
  final String? milestoneSummary;
  final String? deadlineLabel;
  final List<String> tags;
  final bool shownOnPublicProfile;
  final int yearOrder;

  const MockHistoryProject({
    required this.id,
    required this.title,
    required this.organizationMeta,
    required this.roleLabel,
    required this.isOngoing,
    this.progressPercent = 100,
    this.isEmeraldBar = false,
    this.workspaceId,
    this.milestoneSummary,
    this.deadlineLabel,
    this.tags = const [],
    this.shownOnPublicProfile = true,
    required this.yearOrder,
  });
}

/// State controller terpusat untuk seluruh fitur Tahap 4:
/// Komunitas & Kolaborasi (`07`, `07D–07G`), GitHub Sync (`07B–07C`),
/// Notifikasi (`11`, `11B–11D`), serta Profil & Sub-Menu (`08`, `08B`, `12A–12F`).
class MockStage4Controller extends ChangeNotifier {
  MockStage4Controller._() {
    _resetInternal();
  }

  static final MockStage4Controller instance = MockStage4Controller._();

  // ---------------------------------------------------------------------------
  // Student Profile Defaults (`08`, `12A`, `12B`)
  // ---------------------------------------------------------------------------
  static const String defaultFullName = 'Rafi Pratama';
  static const String defaultNim = 'V3925028';
  static const String defaultAngkatan = '2025';
  static const String defaultProgramStudi =
      'D3 Teknik Informatika • PSDKU Madiun UNS';
  static const String defaultEmail = 'rafipratama@student.uns.ac.id';
  static const String defaultBio =
      'Mahasiswa TI antusias pada AI, Flutter, dan pengembangan backend scalable berbasis FastAPI.';
  static const String defaultPortfolioLink = 'linkedin.com/in/rafipratama';

  static const List<String> availableInterestOptions = [
    'AI / ML',
    'Mobile App',
    'Backend API',
    'IoT & Embedded',
    'Web Fullstack',
    'UI/UX Design',
  ];

  // ---------------------------------------------------------------------------
  // Seed Data: Peers (`07`, `07E`, `07F`, `07G`)
  // ---------------------------------------------------------------------------
  static const List<MockPeer> _seedPeers = [
    MockPeer(
      id: 'peer-alya',
      name: 'Alya Safitri',
      initials: 'AS',
      avatarColor: Color(0xFF2563EB),
      shortMeta: 'D3 TI UNS • AI & NLP Engineer',
      fullAcademicMeta: 'D3 Teknik Informatika • UNS • Angkatan 2025',
      roleHeadline: 'AI & NLP Engineer',
      githubUsername: 'alyasafitri',
      matchScore: 96,
      skills: ['Python', 'PyTorch', 'FastAPI', 'Docker'],
      complementarySkills: ['PyTorch', 'IndoBERT', 'Docker'],
      sharedSkills: ['Python', 'FastAPI'],
      activeProjects: 3,
      completedProjects: 6,
      githubScore: 94,
      readyToCollaborate: true,
      isSameCampus: true,
      category: 'AI/ML',
      featuredProjectTitle: 'Platform Deteksi Hoaks Berita AI',
      featuredProjectRole: 'Lead ML Engineer',
      featuredProjectYear: '2025',
      featuredProjectSkills: ['IndoBERT', 'PyTorch', 'FastAPI'],
      featuredRepoName: 'indobert-campus-qa',
      featuredRepoStars: 19,
      featuredRepoLanguage: 'Python',
      featuredRepoTag: 'QA Chatbot Kampus',
      featuredRepoDescription:
          'Model tanya-jawab otomatis jadwal & aturan akademik UNS...',
    ),
    MockPeer(
      id: 'peer-dimas',
      name: 'Dimas Ramadhan',
      initials: 'DR',
      avatarColor: Color(0xFF059669),
      shortMeta: 'D3 TI UNS • Mobile & UI/UX Dev',
      fullAcademicMeta: 'D3 Teknik Informatika • UNS • Angkatan 2025',
      roleHeadline: 'Mobile & UI/UX Dev',
      githubUsername: 'dimasramadhan',
      matchScore: 91,
      skills: ['Flutter', 'Figma', 'Supabase'],
      complementarySkills: ['Figma', 'Supabase', 'Design System'],
      sharedSkills: ['Flutter', 'Dart'],
      activeProjects: 2,
      completedProjects: 4,
      githubScore: 91,
      readyToCollaborate: true,
      isSameCampus: true,
      category: 'Mobile',
      defaultSaved: true,
      featuredProjectTitle: 'Aplikasi Manajemen Tugas Kampus',
      featuredProjectRole: 'Mobile UI Engineer',
      featuredProjectYear: '2026',
      featuredProjectSkills: ['Flutter', 'Figma', 'Supabase'],
      featuredRepoName: 'flutter-liquid-kit',
      featuredRepoStars: 14,
      featuredRepoLanguage: 'Dart',
      featuredRepoTag: 'UI Kit Kampus',
      featuredRepoDescription:
          'Komponen antarmuka Liquid Glass responsif untuk aplikasi mahasiswa...',
    ),
    MockPeer(
      id: 'peer-nadia',
      name: 'Nadia Putri',
      initials: 'NP',
      avatarColor: Color(0xFF4F46E5),
      shortMeta: 'Informatika • IoT & Backend Dev',
      fullAcademicMeta: 'S1 Informatika • UNS • Angkatan 2024',
      roleHeadline: 'IoT & Backend Dev',
      githubUsername: 'nadiaputri',
      matchScore: 87,
      skills: ['ESP32', 'MQTT', 'FastAPI', 'PostgreSQL'],
      complementarySkills: ['ESP32', 'MQTT', 'PostgreSQL'],
      sharedSkills: ['FastAPI', 'Python'],
      activeProjects: 2,
      completedProjects: 5,
      githubScore: 88,
      readyToCollaborate: true,
      isSameCampus: true,
      category: 'Backend',
      defaultSaved: true,
      featuredProjectTitle: 'Smart Parking IoT Kampus',
      featuredProjectRole: 'IoT & Telemetry Lead',
      featuredProjectYear: '2026',
      featuredProjectSkills: ['ESP32', 'MQTT', 'FastAPI'],
      featuredRepoName: 'esp32-mqtt-gateway',
      featuredRepoStars: 11,
      featuredRepoLanguage: 'C++',
      featuredRepoTag: 'Telemetri Sensor',
      featuredRepoDescription:
          'Firmware gateway sensor ultrasonik real-time berbasis broker MQTT...',
    ),
    // Roster tambahan khusus 07G - Cari & Tambah Rekan Mahasiswa
    MockPeer(
      id: 'peer-fajar',
      name: 'Fajar Alamsyah',
      initials: 'FA',
      avatarColor: Color(0xFF4338CA),
      shortMeta: 'Informatika UNS • Backend & Cloud',
      fullAcademicMeta: 'S1 Informatika • UNS • Angkatan 2024',
      roleHeadline: 'Backend & Cloud Engineer',
      githubUsername: 'fajaralamsyah',
      matchScore: 93,
      skills: ['Go', 'FastAPI', 'Docker'],
      complementarySkills: ['Go', 'Kubernetes', 'Docker'],
      sharedSkills: ['FastAPI', 'Python'],
      activeProjects: 2,
      completedProjects: 5,
      githubScore: 92,
      readyToCollaborate: true,
      isSameCampus: true,
      category: 'Backend',
      isFindPeersRoster: true,
      featuredProjectTitle: 'Gateway Microservice Akademik',
      featuredProjectRole: 'Backend Architect',
      featuredProjectYear: '2026',
      featuredProjectSkills: ['Go', 'Docker', 'PostgreSQL'],
      featuredRepoName: 'go-campus-gateway',
      featuredRepoStars: 16,
      featuredRepoLanguage: 'Go',
      featuredRepoTag: 'API Gateway',
      featuredRepoDescription:
          'Layanan API gateway performa tinggi untuk integrasi SSO kampus...',
    ),
    MockPeer(
      id: 'peer-sinta',
      name: 'Sinta Rahmawati',
      initials: 'SR',
      avatarColor: Color(0xFF0D9488),
      shortMeta: 'D3 TI UNS • UI/UX & Frontend',
      fullAcademicMeta: 'D3 Teknik Informatika • UNS • Angkatan 2025',
      roleHeadline: 'UI/UX & Frontend Designer',
      githubUsername: 'sintarahmawati',
      matchScore: 90,
      skills: ['Figma', 'Next.js', 'Tailwind'],
      complementarySkills: ['Figma', 'Tailwind', 'Prototyping'],
      sharedSkills: ['Next.js', 'TypeScript'],
      activeProjects: 1,
      completedProjects: 4,
      githubScore: 89,
      readyToCollaborate: true,
      isSameCampus: true,
      category: 'UI/UX',
      isFindPeersRoster: true,
      featuredProjectTitle: 'Portal Layanan Mahasiswa Terpadu',
      featuredProjectRole: 'Lead Product Designer',
      featuredProjectYear: '2026',
      featuredProjectSkills: ['Figma', 'Next.js', 'Tailwind'],
      featuredRepoName: 'campus-design-tokens',
      featuredRepoStars: 13,
      featuredRepoLanguage: 'TypeScript',
      featuredRepoTag: 'Design System',
      featuredRepoDescription:
          'Sistem desain token aksesibel untuk web & mobile kampus UNS...',
    ),
    MockPeer(
      id: 'peer-reza',
      name: 'Reza Mahendra',
      initials: 'RZ',
      avatarColor: Color(0xFF2563EB),
      shortMeta: 'Teknik Elektro • IoT & ESP32',
      fullAcademicMeta: 'D3 Teknik Elektro • Politeknik Madiun • Angkatan 2024',
      roleHeadline: 'IoT & Embedded Engineer',
      githubUsername: 'rezamahendra',
      matchScore: 86,
      skills: ['ESP32', 'MQTT', 'C++'],
      complementarySkills: ['ESP32', 'C++', 'PCB Design'],
      sharedSkills: ['MQTT', 'Python'],
      activeProjects: 2,
      completedProjects: 3,
      githubScore: 86,
      readyToCollaborate: true,
      isSameCampus: false,
      category: 'Mobile',
      isFindPeersRoster: true,
      featuredProjectTitle: 'Dashboard Monitoring Smart Grid',
      featuredProjectRole: 'Embedded Firmware Dev',
      featuredProjectYear: '2026',
      featuredProjectSkills: ['ESP32', 'MQTT', 'C++'],
      featuredRepoName: 'smartgrid-sensor-node',
      featuredRepoStars: 9,
      featuredRepoLanguage: 'C++',
      featuredRepoTag: 'Smart Energy',
      featuredRepoDescription:
          'Node pembacaan arus & tegangan panel surya kampus via ESP32...',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Seed Data: GitHub Analytics (`07B`)
  // ---------------------------------------------------------------------------
  static const List<MockSkillDistribution> githubSkillDistributions = [
    MockSkillDistribution(
      label: 'Python',
      percent: 42,
      color: Color(0xFF2563EB),
    ),
    MockSkillDistribution(
      label: 'Dart / Flutter',
      percent: 31,
      color: Color(0xFF0284C7),
    ),
    MockSkillDistribution(
      label: 'TypeScript / Next.js',
      percent: 18,
      color: Color(0xFF6366F1),
    ),
    MockSkillDistribution(
      label: 'C++ / IoT',
      percent: 9,
      color: Color(0xFF10B981),
    ),
  ];

  static const List<String> githubDetectedTags = [
    'FastAPI',
    'PyTorch',
    'Flutter',
    'Next.js',
    'ESP32',
  ];

  static const List<MockGithubRepo> githubAnalyzedRepos = [
    MockGithubRepo(
      name: 'projectmatch-ai-mobile',
      description: 'Aplikasi Flutter skill-to-project matching mahasiswa',
      badgeLabel: 'Terverifikasi',
      badgeColor: Color(0xFF10B981),
      tags: ['Flutter', 'Dart', 'REST API'],
      stars: 12,
      updatedAgo: '2 hari lalu',
    ),
    MockGithubRepo(
      name: 'smart-traffic-anomaly-api',
      description: 'API deteksi anomali trafik berbasis FastAPI & PyTorch',
      badgeLabel: 'Skor Tinggi',
      badgeColor: Color(0xFF2563EB),
      tags: ['Python', 'FastAPI', 'PyTorch'],
      stars: 8,
      updatedAgo: '5 hari lalu',
    ),
    MockGithubRepo(
      name: 'smart-parking-esp32',
      description: 'Telemetri sensor parkir kampus real-time via ESP32 & MQTT',
      badgeLabel: 'IoT',
      badgeColor: Color(0xFF0D9488),
      tags: ['C++', 'ESP32', 'MQTT'],
      stars: 5,
      updatedAgo: '1 minggu lalu',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Seed Data: Project History (`12C`, `12D`, `12E`) — 2 Berjalan + 5 Selesai = 7
  // ---------------------------------------------------------------------------
  static const List<MockHistoryProject> _seedHistoryProjects = [
    MockHistoryProject(
      id: 'hist-chatbot-rag',
      title: 'Chatbot Akademik RAG',
      organizationMeta: 'Lab AI & NLP • UNS Madiun',
      roleLabel: 'Mobile Flutter Dev',
      isOngoing: true,
      progressPercent: 68,
      isEmeraldBar: false,
      workspaceId: 'ws-chatbot-rag',
      milestoneSummary: 'Milestone 2/4 • Integrasi UI & API',
      deadlineLabel: 'Deadline 5 hari lagi',
      yearOrder: 7,
    ),
    MockHistoryProject(
      id: 'hist-smart-parking',
      title: 'Smart Parking IoT Kampus',
      organizationMeta: 'Lab IoT • PSDKU Madiun',
      roleLabel: 'IoT & Dashboard Dev',
      isOngoing: true,
      progressPercent: 82,
      isEmeraldBar: true,
      workspaceId: 'ws-smart-parking',
      milestoneSummary: 'Milestone 3/4 • Kalibrasi Sensor',
      deadlineLabel: 'Deadline 9 hari lagi',
      yearOrder: 6,
    ),
    MockHistoryProject(
      id: 'hist-pariwisata',
      title: 'Sistem Rekomendasi Pariwisata Lokal',
      organizationMeta: 'Proyek Riset Mahasiswa • 2026',
      roleLabel: 'Fullstack Developer',
      isOngoing: false,
      tags: ['Next.js', 'Python'],
      shownOnPublicProfile: true,
      yearOrder: 5,
    ),
    MockHistoryProject(
      id: 'hist-tugas-kampus',
      title: 'Aplikasi Manajemen Tugas Kampus',
      organizationMeta: 'Proyek Mandiri • 2026',
      roleLabel: 'Mobile Developer',
      isOngoing: false,
      tags: ['Flutter', 'SQLite'],
      shownOnPublicProfile: true,
      yearOrder: 4,
    ),
    MockHistoryProject(
      id: 'hist-imunisasi',
      title: 'Dashboard Monitoring Imunisasi Digital',
      organizationMeta: 'Pengabdian Masyarakat • 2026',
      roleLabel: 'Web Developer',
      isOngoing: false,
      tags: ['PHP', 'Tailwind', 'MySQL'],
      shownOnPublicProfile: true,
      yearOrder: 3,
    ),
    MockHistoryProject(
      id: 'hist-ar-adat',
      title: 'AR Pakaian Adat Nusantara',
      organizationMeta: 'Proyek Multimedia • 2026',
      roleLabel: 'AR Developer',
      isOngoing: false,
      tags: ['Unity', 'Vuforia'],
      shownOnPublicProfile: false,
      yearOrder: 2,
    ),
    MockHistoryProject(
      id: 'hist-absensi-qr',
      title: 'Sistem Presensi QR Praktikum Lab',
      organizationMeta: 'Proyek Mata Kuliah • 2025',
      roleLabel: 'Backend Developer',
      isOngoing: false,
      tags: ['FastAPI', 'PostgreSQL'],
      shownOnPublicProfile: true,
      yearOrder: 1,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Mutable Reactive State
  // ---------------------------------------------------------------------------
  late String _fullName;
  late String _nim;
  late String _angkatan;
  late String _programStudi;
  late String _email;
  late String _bio;
  late bool _readyToCollaborate;
  late String _portfolioLink;
  late bool _autoDetectGithubSkills;
  late List<String> _primarySkills;
  late Set<String> _projectInterests;
  late String _lastGithubSyncLabel;

  late Set<String> _savedPeerIds;
  late Set<String> _invitedPeerIds;
  late List<MockIncomingInvitation> _incomingInvitations;
  late List<MockApplicationStatus> _applicationStatuses;
  late List<MockNotificationItem> _notifications;

  late int _githubScore;
  late int _githubRepoCount;
  late int _githubCommitCount;
  late List<MockSkillDistribution> _skillDistributions;
  late List<String> _detectedTags;
  late List<MockGithubRepo> _analyzedRepos;
  bool _isLoadingLive = false;
  bool _hasLoadedLive = false;

  void _resetInternal() {
    if (AppConfig.useMockMode) {
      _fullName = defaultFullName;
      _nim = defaultNim;
      _angkatan = defaultAngkatan;
      _programStudi = defaultProgramStudi;
      _email = defaultEmail;
      _bio = defaultBio;
      _readyToCollaborate = true;
      _portfolioLink = defaultPortfolioLink;
      _autoDetectGithubSkills = true;
      _primarySkills = ['Python', 'Flutter', 'FastAPI', 'ML/AI', 'Docker'];
      _projectInterests = {'AI / ML', 'Mobile App', 'Backend API'};
      _lastGithubSyncLabel = '5 menit lalu';
      _githubScore = 94;
      _githubRepoCount = 14;
      _githubCommitCount = 420;
      _skillDistributions = List<MockSkillDistribution>.from(
        githubSkillDistributions,
      );
      _detectedTags = List<String>.from(githubDetectedTags);
      _analyzedRepos = List<MockGithubRepo>.from(githubAnalyzedRepos);
    } else {
      final user = ApiService.instance.currentUser.value;
      _fullName = (user != null && user.fullName.trim().isNotEmpty)
          ? user.fullName.trim()
          : 'Mahasiswa';
      _nim = (user?.nim != null && user!.nim!.trim().isNotEmpty)
          ? user.nim!.trim()
          : '-';
      _angkatan = '2025';
      _programStudi = 'D3 Teknik Informatika • PSDKU Madiun UNS';
      _email = user?.email ?? '';
      _bio = '';
      _readyToCollaborate = true;
      _portfolioLink = (user?.githubUsername != null &&
              user!.githubUsername!.isNotEmpty)
          ? 'github.com/${user.githubUsername}'
          : '';
      _autoDetectGithubSkills = true;
      _primarySkills = [];
      _projectInterests = {'AI / ML', 'Mobile App', 'Backend API'};
      _lastGithubSyncLabel = 'Belum disinkronkan';
      _githubScore = 0;
      _githubRepoCount = 0;
      _githubCommitCount = 0;
      _skillDistributions = const [];
      _detectedTags = const [];
      _analyzedRepos = const [];
    }

    _savedPeerIds = AppConfig.useMockMode
        ? _seedPeers
            .where((p) => p.defaultSaved)
            .map((p) => p.id)
            .toSet()
        : <String>{};
    _invitedPeerIds = <String>{};

    _incomingInvitations = AppConfig.useMockMode
        ? [
            const MockIncomingInvitation(
              id: 'inv-alya',
              senderPeerId: 'peer-alya',
              senderName: 'Alya Safitri',
              senderInitials: 'AS',
              avatarColor: Color(0xFF2563EB),
              projectTitle: 'Tim Chatbot Akademik RAG',
              roleLabel: 'Mobile Flutter Dev',
              matchScore: 96,
              message: '"Halo Rafi, butuh bantuan integrasi UI Flutter & API."',
            ),
            const MockIncomingInvitation(
              id: 'inv-bagas',
              senderPeerId: 'peer-fajar',
              senderName: 'Bagas Pratama',
              senderInitials: 'BG',
              avatarColor: Color(0xFF4F46E5),
              projectTitle: 'Smart Campus Vision',
              roleLabel: 'Frontend & IoT',
              matchScore: 92,
              timeAgo: '3 jam lalu',
            ),
          ]
        : <MockIncomingInvitation>[];

    _applicationStatuses = AppConfig.useMockMode
        ? [
            const MockApplicationStatus(
              id: 'app-smart-grid',
              title: 'Proyek Smart Grid Dashboard',
              subtitle: 'Lab Rekayasa Energi • Dikirim kemarin',
              status: InvitationStatus.pending,
            ),
            const MockApplicationStatus(
              id: 'app-chatbot-rag',
              title: 'Tim Chatbot Akademik RAG',
              subtitle: 'Kolaborasi Tim • Diterima 2 hari lalu',
              status: InvitationStatus.accepted,
            ),
          ]
        : <MockApplicationStatus>[];

    _notifications = AppConfig.useMockMode
        ? _buildSeedNotifications()
        : <MockNotificationItem>[];
  }

  List<MockNotificationItem> _buildSeedNotifications() {
    final gh = AppSessionController.instance.githubUsername.isNotEmpty
        ? AppSessionController.instance.githubUsername
        : AppSessionController.defaultGithubUsername;
    return [
      const MockNotificationItem(
        id: 'notif-1',
        title: 'Lamaran Proyek Diterima',
        body: 'Selamat! Anda resmi bergabung di tim Chatbot Akademik RAG.',
        timeLabel: '5 menit lalu',
        category: NotificationCategory.lamaran,
        iconType: NotificationIconType.accepted,
        statusBadge: 'Diterima',
        statusBadgeColor: Color(0xFF10B981),
        isRead: false,
        relatedWorkspaceId: 'ws-chatbot-rag',
      ),
      const MockNotificationItem(
        id: 'notif-2',
        title: 'Undangan Tim Baru',
        body:
            'Alya Safitri mengundang Anda ke proyek Deteksi Anomali Trafik Kampus.',
        timeLabel: '32 mnt lalu',
        category: NotificationCategory.lamaran,
        iconType: NotificationIconType.invite,
        statusBadge: 'Baru',
        statusBadgeColor: Color(0xFF2563EB),
        isRead: false,
        hasInviteActions: true,
        relatedProjectId: 'anomali-trafik',
      ),
      const MockNotificationItem(
        id: 'notif-3',
        title: 'Pengingat Deadline Milestone',
        body: 'Milestone 2: Pipeline RAG & Integrasi API berakhir 12 Jan 2027.',
        timeLabel: '2 jam lalu',
        category: NotificationCategory.proyek,
        iconType: NotificationIconType.deadline,
        statusBadge: 'H-2',
        statusBadgeColor: Color(0xFFF59E0B),
        isRead: false,
        relatedWorkspaceId: 'ws-chatbot-rag',
      ),
      const MockNotificationItem(
        id: 'notif-4',
        title: 'Lamaran Sedang Direview',
        body:
            'Lab Rekayasa Energi meninjau berkas untuk Smart Grid Dashboard.',
        timeLabel: 'Kemarin • 14:20',
        category: NotificationCategory.lamaran,
        iconType: NotificationIconType.review,
        statusBadge: 'Direview',
        statusBadgeColor: Color(0xFFF59E0B),
        isRead: true,
        relatedProjectId: 'smart-grid-monitoring',
      ),
      MockNotificationItem(
        id: 'notif-5',
        title: 'Skor AI Match Diperbarui',
        body: 'Sinkronisasi @$gh selesai. Skor profil naik ke 94%.',
        timeLabel: '2 hari lalu',
        category: NotificationCategory.proyek,
        iconType: NotificationIconType.github,
        isRead: true,
      ),
    ];
  }

  @visibleForTesting
  void resetForTesting() {
    _resetInternal();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Profile Getters & Actions
  // ---------------------------------------------------------------------------
  String get fullName => _fullName;
  String get nim => _nim;
  String get angkatan => _angkatan;
  String get programStudi => _programStudi;
  String get prodiShort {
    final lower = _programStudi.toLowerCase();
    if (lower.contains('d3 teknik informatika') && lower.contains('uns')) {
      return 'D3 TI UNS';
    }
    if (_programStudi.length <= 18) return _programStudi;
    return '${_programStudi.substring(0, 15)}...';
  }
  String get email => _email;
  String get bio => _bio;
  bool get readyToCollaborate => _readyToCollaborate;
  String get portfolioLink => _portfolioLink;
  bool get autoDetectGithubSkills => _autoDetectGithubSkills;
  List<String> get primarySkills => List<String>.unmodifiable(_primarySkills);
  Set<String> get projectInterests => Set<String>.unmodifiable(_projectInterests);
  String get lastGithubSyncLabel => _lastGithubSyncLabel;
  int get githubScore => _githubScore;
  int get githubRepoCount => _githubRepoCount;
  int get githubCommitCount => _githubCommitCount;
  List<MockSkillDistribution> get skillDistributions =>
      List<MockSkillDistribution>.unmodifiable(_skillDistributions);
  List<String> get detectedTags => List<String>.unmodifiable(_detectedTags);
  List<MockGithubRepo> get analyzedRepos =>
      List<MockGithubRepo>.unmodifiable(_analyzedRepos);
  bool get isLoadingLive => _isLoadingLive;
  bool get hasLoadedLive => _hasLoadedLive;

  Future<void> loadFromBackend() async {
    if (AppConfig.useMockMode) return;
    if (_isLoadingLive) return;
    _isLoadingLive = true;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        ApiService.instance.getMyProfile(),
        ApiService.instance
            .getNotifications()
            .catchError((_) => <AppNotification>[]),
      ]);

      final profile = results[0] as StudentProfile;
      final apiNotifs = results[1] as List<AppNotification>;
      final user = ApiService.instance.currentUser.value;

      _fullName = profile.fullName.trim().isNotEmpty
          ? profile.fullName.trim()
          : (user?.fullName ?? 'Mahasiswa');
      _nim = profile.nim.trim().isNotEmpty ? profile.nim.trim() : '-';
      _angkatan = (profile.angkatan ?? 2025).toString();
      _programStudi = (profile.programStudi != null &&
              profile.programStudi!.trim().isNotEmpty)
          ? profile.programStudi!.trim()
          : 'D3 Teknik Informatika • PSDKU Madiun UNS';
      _email = user?.email ?? _email;

      final gh = profile.githubData;
      final extracted = profile.extractedSkills;

      if (extracted != null) {
        if (extracted.strengthsSummary.trim().isNotEmpty) {
          _bio = extracted.strengthsSummary.trim();
        } else if (extracted.headline.trim().isNotEmpty) {
          _bio = extracted.headline.trim();
        }
        if (extracted.technicalSkills.isNotEmpty) {
          _primarySkills = extracted.technicalSkills
              .map((s) => s.name)
              .where((s) => s.trim().isNotEmpty)
              .toList();
          _detectedTags = _primarySkills.take(10).toList();
        }
        if (extracted.radarCompetencies.isNotEmpty) {
          final vals = extracted.radarCompetencies.values;
          final avg = vals.reduce((a, b) => a + b) / vals.length;
          _githubScore = avg.round().clamp(0, 100);
        } else if (extracted.technicalSkills.isNotEmpty) {
          final avg = extracted.technicalSkills
                  .map((s) => s.level)
                  .reduce((a, b) => a + b) /
              extracted.technicalSkills.length;
          _githubScore = avg.round().clamp(0, 100);
        }
      }

      if (gh != null) {
        _githubRepoCount = gh.totalRepositories;
        _githubCommitCount = gh.totalCommits;
        const palette = [
          Color(0xFF2563EB),
          Color(0xFF06B6D4),
          Color(0xFF6366F1),
          Color(0xFF10B981),
          Color(0xFFF59E0B),
        ];
        final entries = gh.languagesBreakdown.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final totalVal = entries.fold<double>(0, (acc, e) => acc + e.value);
        var idx = 0;
        _skillDistributions = entries.take(5).map((e) {
          final pct = totalVal > 0 && e.value <= 1.01
              ? (e.value * 100).round()
              : (totalVal > 0 ? ((e.value / totalVal) * 100).round() : 0);
          final color = palette[idx % palette.length];
          idx++;
          return MockSkillDistribution(
            label: e.key,
            percent: pct.clamp(1, 100),
            color: color,
          );
        }).toList();

        _analyzedRepos = gh.topRepositories.map((r) {
          return MockGithubRepo(
            name: r.name,
            description: r.description,
            badgeLabel: r.language.isNotEmpty ? r.language : 'Repo',
            badgeColor: const Color(0xFF2563EB),
            tags: r.topics.isNotEmpty ? r.topics.take(4).toList() : [r.language],
            stars: r.stars,
            updatedAgo: 'Sinkron',
          );
        }).toList();
      }

      final ghUsername = profile.githubUsername.trim().isNotEmpty
          ? profile.githubUsername.trim()
          : (gh?.username ?? '');
      if (ghUsername.isNotEmpty) {
        _portfolioLink = 'github.com/$ghUsername';
        _lastGithubSyncLabel = profile.processingStatus == 'done'
            ? 'Tersinkronisasi'
            : (profile.processingStatus == 'processing'
                ? 'Sedang diproses AI'
                : 'Menunggu sinkronisasi');
        await AppSessionController.instance.completeLogin(
          githubUsername: ghUsername,
        );
      } else {
        await AppSessionController.instance.setGithubConnected(false);
      }

      _notifications = apiNotifs.map((n) {
        return MockNotificationItem(
          id: n.id,
          title: n.title,
          body: n.message,
          timeLabel: _formatTimeLabel(n.createdAt),
          category: n.type == 'match_result'
              ? NotificationCategory.proyek
              : NotificationCategory.lamaran,
          iconType: n.type == 'match_result'
              ? NotificationIconType.github
              : NotificationIconType.accepted,
          isRead: n.isRead,
        );
      }).toList();

      await AppSessionController.instance.setUnreadNotifications(
        _notifications.where((n) => !n.isRead).length,
      );
      _hasLoadedLive = true;
    } catch (_) {
      // Tetap pertahankan data terakhir jika jaringan bermasalah
    } finally {
      _isLoadingLive = false;
      notifyListeners();
    }
  }

  static String _formatTimeLabel(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return 'Baru saja';
    final diff = DateTime.now().difference(parsed.toLocal());
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
    if (diff.inDays < 1) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }

  String get initials {
    final parts = _fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'RP';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  int get profileStrengthPercent {
    final isGithubConnected = AppSessionController.instance.isGithubConnected;
    if (!AppConfig.useMockMode) {
      return isGithubConnected ? _githubScore : 0;
    }
    if (!isGithubConnected) {
      return (48 + (_primarySkills.length * 4)).clamp(45, 72);
    }
    final bonus = (_primarySkills.length - 5) * 3;
    return (94 + bonus).clamp(78, 100);
  }

  void updateProfile({
    required String fullName,
    required String angkatan,
    required String programStudi,
    required String email,
    required String bio,
    required bool readyToCollaborate,
    required String portfolioLink,
  }) {
    _fullName = fullName.trim().isEmpty ? defaultFullName : fullName.trim();
    _angkatan = angkatan.trim().isEmpty ? defaultAngkatan : angkatan.trim();
    _programStudi = programStudi.trim().isEmpty
        ? defaultProgramStudi
        : programStudi.trim();
    _email = email.trim().isEmpty ? defaultEmail : email.trim();
    _bio = bio.trim();
    _readyToCollaborate = readyToCollaborate;
    _portfolioLink = portfolioLink.trim();
    notifyListeners();

    if (!AppConfig.useMockMode) {
      ApiService.instance
          .updateMyProfile(
            fullName: _fullName,
            programStudi: _programStudi,
            angkatan: int.tryParse(_angkatan),
          )
          .catchError((_) => StudentProfile(
                id: '',
                userId: '',
                fullName: _fullName,
                nim: _nim,
                githubUsername: AppSessionController.instance.githubUsername,
                processingStatus: 'done',
              ));
    }
  }

  void setAutoDetectGithubSkills(bool value) {
    if (_autoDetectGithubSkills == value) return;
    _autoDetectGithubSkills = value;
    notifyListeners();
  }

  void addPrimarySkill(String skill) {
    final cleaned = skill.trim();
    if (cleaned.isEmpty) return;
    if (_primarySkills.any((s) => s.toLowerCase() == cleaned.toLowerCase())) {
      return;
    }
    _primarySkills.add(cleaned);
    notifyListeners();
  }

  void removePrimarySkill(String skill) {
    if (_primarySkills.remove(skill)) {
      notifyListeners();
    }
  }

  void toggleProjectInterest(String interest) {
    if (_projectInterests.contains(interest)) {
      if (_projectInterests.length > 1) {
        _projectInterests.remove(interest);
      }
    } else {
      _projectInterests.add(interest);
    }
    notifyListeners();
  }

  void markGithubSyncedJustNow() {
    _lastGithubSyncLabel = 'Baru saja';
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Community & Peers Getters & Actions
  // ---------------------------------------------------------------------------
  List<MockPeer> get recommendedPeers =>
      _seedPeers.where((p) => !p.isFindPeersRoster).toList();

  List<MockPeer> get findPeersList =>
      _seedPeers.where((p) => p.isFindPeersRoster).toList();

  List<MockPeer> get allPeers => _seedPeers;

  List<MockPeer> get savedPeers =>
      _seedPeers.where((p) => _savedPeerIds.contains(p.id)).toList();

  bool isPeerSaved(String peerId) => _savedPeerIds.contains(peerId);

  bool isPeerInvited(String peerId) => _invitedPeerIds.contains(peerId);

  void toggleSavePeer(String peerId) {
    if (_savedPeerIds.contains(peerId)) {
      _savedPeerIds.remove(peerId);
    } else {
      _savedPeerIds.add(peerId);
    }
    notifyListeners();
  }

  void sendCollabInviteToPeer(MockPeer peer) {
    if (_invitedPeerIds.add(peer.id)) {
      _applicationStatuses.insert(
        0,
        MockApplicationStatus(
          id: 'invite-${peer.id}-${DateTime.now().millisecondsSinceEpoch}',
          title: 'Ajakan Kolaborasi • ${peer.name}',
          subtitle: '${peer.roleHeadline} • Baru saja dikirim',
          status: InvitationStatus.pending,
        ),
      );
      notifyListeners();
    }
  }

  List<MockIncomingInvitation> get pendingInvitations => _incomingInvitations
      .where((inv) => inv.status == InvitationStatus.pending)
      .toList();

  int get pendingInvitationsCount => pendingInvitations.length;

  List<MockApplicationStatus> get applicationStatuses =>
      List<MockApplicationStatus>.unmodifiable(_applicationStatuses);

  void respondToInvitation(String invitationId, {required bool accept}) {
    final idx = _incomingInvitations.indexWhere((i) => i.id == invitationId);
    if (idx == -1) return;
    final inv = _incomingInvitations[idx];
    _incomingInvitations[idx] = inv.copyWith(
      status: accept ? InvitationStatus.accepted : InvitationStatus.rejected,
    );
    if (accept) {
      _applicationStatuses.insert(
        0,
        MockApplicationStatus(
          id: 'accepted-${inv.id}',
          title: inv.projectTitle,
          subtitle: 'Kolaborasi Tim bersama ${inv.senderName} • Baru diterima',
          status: InvitationStatus.accepted,
        ),
      );
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Notifications Getters & Actions (`11`, `11B`, `11C`, `11D`)
  // ---------------------------------------------------------------------------
  List<MockNotificationItem> get notifications =>
      List<MockNotificationItem>.unmodifiable(_notifications);

  int get unreadNotificationItemsCount =>
      _notifications.where((n) => !n.isRead).length;

  Future<void> markAllNotificationsAsRead() async {
    final unreadIds = _notifications.where((n) => !n.isRead).map((n) => n.id).toList();
    _notifications = _notifications
        .map((n) => n.isRead ? n : n.copyWith(isRead: true))
        .toList();
    notifyListeners();
    await AppSessionController.instance.markAllNotificationsRead();
    if (!AppConfig.useMockMode) {
      for (final id in unreadIds) {
        ApiService.instance.markNotificationAsRead(id).catchError((_) {});
      }
    }
  }

  Future<void> markNotificationRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1 || _notifications[idx].isRead) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    notifyListeners();
    await AppSessionController.instance.setUnreadNotifications(
      unreadNotificationItemsCount,
    );
    if (!AppConfig.useMockMode) {
      ApiService.instance.markNotificationAsRead(id).catchError((_) {});
    }
  }

  Future<void> acceptNotificationInvite(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    _notifications[idx] = _notifications[idx].copyWith(
      isRead: true,
      inviteAccepted: true,
      statusBadge: 'Diterima',
      statusBadgeColor: const Color(0xFF10B981),
    );
    notifyListeners();
    await AppSessionController.instance.setUnreadNotifications(
      unreadNotificationItemsCount,
    );
  }

  Future<void> clearAllNotifications() async {
    if (_notifications.isEmpty) return;
    _notifications = [];
    notifyListeners();
    await AppSessionController.instance.markAllNotificationsRead();
  }

  Future<void> restoreSampleNotifications() async {
    _notifications = _buildSeedNotifications();
    notifyListeners();
    await AppSessionController.instance.setUnreadNotifications(
      unreadNotificationItemsCount,
    );
  }

  // ---------------------------------------------------------------------------
  // Project History Getters (`12C`, `12D`, `12E`)
  // ---------------------------------------------------------------------------
  List<MockHistoryProject> get allHistoryProjects => _seedHistoryProjects;

  List<MockHistoryProject> get ongoingHistoryProjects =>
      _seedHistoryProjects.where((p) => p.isOngoing).toList();

  List<MockHistoryProject> get completedHistoryProjects =>
      _seedHistoryProjects.where((p) => !p.isOngoing).toList();
}
