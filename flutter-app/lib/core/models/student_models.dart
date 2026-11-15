import 'dart:convert';

class AuthUser {
  final String id;
  final String email;
  final String role;
  final String name;
  final String fullName;
  final String? nim;
  final String? githubUsername;

  const AuthUser({
    required this.id,
    required this.email,
    required this.role,
    required this.name,
    required this.fullName,
    this.nim,
    this.githubUsername,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final fullName = (json['full_name'] ?? json['name'] ?? 'Mahasiswa').toString();
    final name = (json['name'] ?? json['full_name'] ?? 'Mahasiswa').toString();
    return AuthUser(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'mahasiswa').toString().toLowerCase(),
      name: name,
      fullName: fullName,
      nim: json['nim']?.toString(),
      githubUsername: json['github_username']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'role': role,
        'name': name,
        'full_name': fullName,
        'nim': nim,
        'github_username': githubUsername,
      };

  String toJsonString() => jsonEncode(toJson());
}

class TechnicalSkill {
  final String name;
  final String category;
  final double level;
  final String? evidenceRepo;

  const TechnicalSkill({
    required this.name,
    required this.category,
    required this.level,
    this.evidenceRepo,
  });

  factory TechnicalSkill.fromJson(Map<String, dynamic> json) {
    return TechnicalSkill(
      name: (json['name'] ?? json['skill'] ?? 'Skill').toString(),
      category: (json['category'] ?? 'General').toString(),
      level: ((json['level'] ?? json['required_level'] ?? 75) as num).toDouble(),
      evidenceRepo: json['evidence_repo']?.toString(),
    );
  }
}

class GitHubRepoItem {
  final String name;
  final String description;
  final String language;
  final int stars;
  final List<String> topics;

  const GitHubRepoItem({
    required this.name,
    required this.description,
    required this.language,
    required this.stars,
    required this.topics,
  });

  factory GitHubRepoItem.fromJson(Map<String, dynamic> json) {
    return GitHubRepoItem(
      name: (json['name'] ?? 'repository').toString(),
      description: (json['description'] ?? 'Tidak ada deskripsi').toString(),
      language: (json['language'] ?? 'General').toString(),
      stars: ((json['stars'] ?? 0) as num).toInt(),
      topics: (json['topics'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class GitHubData {
  final String username;
  final int totalRepositories;
  final int totalCommits;
  final Map<String, double> languagesBreakdown;
  final List<GitHubRepoItem> topRepositories;
  final String? source;

  const GitHubData({
    required this.username,
    required this.totalRepositories,
    required this.totalCommits,
    required this.languagesBreakdown,
    required this.topRepositories,
    this.source,
  });

  factory GitHubData.fromJson(Map<String, dynamic> json) {
    final rawLangs = json['languages_breakdown'] as Map<String, dynamic>? ?? {};
    final langs = <String, double>{};
    rawLangs.forEach((k, v) {
      if (v is num) langs[k] = v.toDouble();
    });

    final reposList = (json['top_repositories'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(GitHubRepoItem.fromJson)
        .toList();

    return GitHubData(
      username: (json['username'] ?? '').toString(),
      totalRepositories: ((json['total_repositories'] ?? 0) as num).toInt(),
      totalCommits: ((json['total_commits'] ?? 0) as num).toInt(),
      languagesBreakdown: langs,
      topRepositories: reposList,
      source: json['source']?.toString(),
    );
  }
}

class ExtractedStudentSkills {
  final String headline;
  final List<String> primaryDomains;
  final List<TechnicalSkill> technicalSkills;
  final Map<String, double> radarCompetencies;
  final String strengthsSummary;

  const ExtractedStudentSkills({
    required this.headline,
    required this.primaryDomains,
    required this.technicalSkills,
    required this.radarCompetencies,
    required this.strengthsSummary,
  });

  factory ExtractedStudentSkills.fromJson(Map<String, dynamic> json) {
    final rawRadar = json['radar_competencies'] as Map<String, dynamic>? ?? {};
    final radar = <String, double>{};
    rawRadar.forEach((k, v) {
      if (v is num) radar[k] = v.toDouble();
    });

    final skills = (json['technical_skills'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(TechnicalSkill.fromJson)
        .toList();

    return ExtractedStudentSkills(
      headline: (json['headline'] ?? '').toString(),
      primaryDomains: (json['primary_domains'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      technicalSkills: skills,
      radarCompetencies: radar,
      strengthsSummary: (json['strengths_summary'] ?? '').toString(),
    );
  }
}

class StudentProfile {
  final String id;
  final String userId;
  final String fullName;
  final String nim;
  final String? programStudi;
  final int? angkatan;
  final String githubUsername;
  final GitHubData? githubData;
  final ExtractedStudentSkills? extractedSkills;
  final String processingStatus;

  const StudentProfile({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.nim,
    this.programStudi,
    this.angkatan,
    required this.githubUsername,
    this.githubData,
    this.extractedSkills,
    required this.processingStatus,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    final ghRaw = json['github_data'];
    final skillsRaw = json['extracted_skills'];

    return StudentProfile(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      fullName: (json['full_name'] ?? 'Mahasiswa').toString(),
      nim: (json['nim'] ?? '-').toString(),
      programStudi: json['program_studi']?.toString(),
      angkatan: (json['angkatan'] as num?)?.toInt(),
      githubUsername: (json['github_username'] ?? '').toString(),
      githubData: ghRaw is Map<String, dynamic> ? GitHubData.fromJson(ghRaw) : null,
      extractedSkills:
          skillsRaw is Map<String, dynamic> ? ExtractedStudentSkills.fromJson(skillsRaw) : null,
      processingStatus: (json['processing_status'] ?? 'pending').toString(),
    );
  }
}

class SkillRadarScore {
  final String skill;
  final double studentScore;
  final double requiredScore;
  final String description;

  const SkillRadarScore({
    required this.skill,
    required this.studentScore,
    required this.requiredScore,
    required this.description,
  });

  factory SkillRadarScore.fromJson(Map<String, dynamic> json) {
    return SkillRadarScore(
      skill: (json['skill'] ?? 'General').toString(),
      studentScore: ((json['student_score'] ?? 70) as num).toDouble(),
      requiredScore: ((json['required_score'] ?? 70) as num).toDouble(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

class JobVacancy {
  final String id;
  final String platformSource;
  final String? externalJobId;
  final String jobType;
  final String title;
  final String? companyOrClient;
  final String description;
  final String externalUrl;
  final String? budgetOrSalary;
  final Map<String, dynamic>? extractedSkills;
  final String status;
  final String processingStatus;
  final String createdAt;
  final bool isBookmarked;
  final double? similarityScore;

  const JobVacancy({
    required this.id,
    required this.platformSource,
    this.externalJobId,
    required this.jobType,
    required this.title,
    this.companyOrClient,
    required this.description,
    required this.externalUrl,
    this.budgetOrSalary,
    this.extractedSkills,
    required this.status,
    required this.processingStatus,
    required this.createdAt,
    this.isBookmarked = false,
    this.similarityScore,
  });

  factory JobVacancy.fromJson(Map<String, dynamic> json) {
    return JobVacancy(
      id: (json['id'] ?? '').toString(),
      platformSource: (json['platform_source'] ?? 'manual').toString(),
      externalJobId: json['external_job_id']?.toString(),
      jobType: (json['job_type'] ?? 'freelance').toString(),
      title: (json['title'] ?? '').toString(),
      companyOrClient: json['company_or_client']?.toString(),
      description: (json['description'] ?? '').toString(),
      externalUrl: (json['external_url'] ?? '').toString(),
      budgetOrSalary: json['budget_or_salary']?.toString(),
      extractedSkills: json['extracted_skills'] as Map<String, dynamic>?,
      status: (json['status'] ?? 'open').toString(),
      processingStatus: (json['processing_status'] ?? 'done').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      isBookmarked: json['is_bookmarked'] == true,
      similarityScore: (json['similarity_score'] as num?)?.toDouble(),
    );
  }

  JobVacancy copyWith({
    bool? isBookmarked,
    double? similarityScore,
  }) {
    return JobVacancy(
      id: id,
      platformSource: platformSource,
      externalJobId: externalJobId,
      jobType: jobType,
      title: title,
      companyOrClient: companyOrClient,
      description: description,
      externalUrl: externalUrl,
      budgetOrSalary: budgetOrSalary,
      extractedSkills: extractedSkills,
      status: status,
      processingStatus: processingStatus,
      createdAt: createdAt,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      similarityScore: similarityScore ?? this.similarityScore,
    );
  }

  int? get matchPercentage =>
      similarityScore != null ? (similarityScore! * 100).round() : null;

  String? get estimatedDuration =>
      extractedSkills?['estimated_duration']?.toString();

  Map<String, double>? get radarRequirements {
    final raw = extractedSkills?['radar_requirements'];
    if (raw is! Map) return null;
    final out = <String, double>{};
    raw.forEach((k, v) {
      if (v is num) out[k.toString()] = v.toDouble();
    });
    return out;
  }

  List<String> get requiredSkillTags {
    final raw = extractedSkills?['required_skills'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => (m['skill'] ?? m['name'] ?? '').toString())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}

class RecommendationItem {
  final JobVacancy job;
  final double similarityScore;
  final int matchPercentage;
  final List<SkillRadarScore> scoreBreakdown;

  const RecommendationItem({
    required this.job,
    required this.similarityScore,
    required this.matchPercentage,
    required this.scoreBreakdown,
  });

  factory RecommendationItem.fromJson(Map<String, dynamic> json) {
    final breakdownList = (json['score_breakdown'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(SkillRadarScore.fromJson)
        .toList();

    final sim = ((json['similarity_score'] ?? 0) as num).toDouble();
    return RecommendationItem(
      job: JobVacancy.fromJson(json['job'] as Map<String, dynamic>),
      similarityScore: sim,
      matchPercentage:
          ((json['match_percentage'] ?? (sim * 100).round()) as num).toInt(),
      scoreBreakdown: breakdownList,
    );
  }
}

class MatchDetail {
  final String matchId;
  final String jobId;
  final String jobTitle;
  final String? company;
  final String platformSource;
  final String externalUrl;
  final double similarityScore;
  final int matchPercentage;
  final List<SkillRadarScore> scoreBreakdown;
  final String? summaryReason;

  const MatchDetail({
    required this.matchId,
    required this.jobId,
    required this.jobTitle,
    this.company,
    required this.platformSource,
    required this.externalUrl,
    required this.similarityScore,
    required this.matchPercentage,
    required this.scoreBreakdown,
    this.summaryReason,
  });

  factory MatchDetail.fromJson(Map<String, dynamic> json) {
    final breakdownList = (json['score_breakdown'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(SkillRadarScore.fromJson)
        .toList();

    final sim = ((json['similarity_score'] ?? 0) as num).toDouble();
    return MatchDetail(
      matchId: (json['match_id'] ?? '').toString(),
      jobId: (json['job_id'] ?? '').toString(),
      jobTitle: (json['job_title'] ?? '').toString(),
      company: json['company']?.toString(),
      platformSource: (json['platform_source'] ?? '').toString(),
      externalUrl: (json['external_url'] ?? '').toString(),
      similarityScore: sim,
      matchPercentage:
          ((json['match_percentage'] ?? (sim * 100).round()) as num).toInt(),
      scoreBreakdown: breakdownList,
      summaryReason: json['summary_reason']?.toString(),
    );
  }
}

class AppNotification {
  final String id;
  final String type;
  final String title;
  final String message;
  final String? matchId;
  final bool isRead;
  final String createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.matchId,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? 'system').toString(),
      title: (json['title'] ?? 'Notifikasi').toString(),
      message: (json['message'] ?? '').toString(),
      matchId: json['match_id']?.toString(),
      isRead: json['is_read'] == true,
      createdAt: (json['created_at'] ?? DateTime.now().toIso8601String()).toString(),
    );
  }

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      matchId: matchId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}

