// Social Connection Analyzer Data Models
// Matches backend Pydantic schemas in backend/app/schemas/profile.py

class EntityStatisticsModel {
  final int? followers;
  final int? following;
  final int? postsCount;

  EntityStatisticsModel({
    this.followers,
    this.following,
    this.postsCount,
  });

  factory EntityStatisticsModel.fromJson(Map<String, dynamic> json) {
    return EntityStatisticsModel(
      followers: json['followers'] as int?,
      following: json['following'] as int?,
      postsCount: json['posts_count'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'followers': followers,
        'following': following,
        'posts_count': postsCount,
      };
}

class ProfileOrganizationModel {
  final String name;
  final String? role;
  final String? startDate;
  final String? endDate;
  final bool isCurrent;
  final double confidence;
  final String? source;

  ProfileOrganizationModel({
    required this.name,
    this.role,
    this.startDate,
    this.endDate,
    this.isCurrent = false,
    this.confidence = 1.0,
    this.source,
  });

  factory ProfileOrganizationModel.fromJson(Map<String, dynamic> json) {
    return ProfileOrganizationModel(
      name: json['name'] as String? ?? '',
      role: json['role'] as String?,
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      isCurrent: json['is_current'] as bool? ?? false,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
      source: json['source'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'role': role,
        'start_date': startDate,
        'end_date': endDate,
        'is_current': isCurrent,
        'confidence': confidence,
        'source': source,
      };
}

class ProfileEducationModel {
  final String institution;
  final String? degree;
  final String? fieldOfStudy;
  final String? graduationYear;
  final double confidence;
  final String? source;

  ProfileEducationModel({
    required this.institution,
    this.degree,
    this.fieldOfStudy,
    this.graduationYear,
    this.confidence = 1.0,
    this.source,
  });

  factory ProfileEducationModel.fromJson(Map<String, dynamic> json) {
    return ProfileEducationModel(
      institution: json['institution'] as String? ?? '',
      degree: json['degree'] as String?,
      fieldOfStudy: json['field_of_study'] as String?,
      graduationYear: json['graduation_year'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
      source: json['source'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'institution': institution,
        'degree': degree,
        'field_of_study': fieldOfStudy,
        'graduation_year': graduationYear,
        'confidence': confidence,
        'source': source,
      };
}

class NormalizedProfileModel {
  final String platform;
  final String? platformId;
  final String? username;
  final String? displayName;
  final String? bio;
  final String profileUrl;
  final String? avatarUrl;
  final String? website;
  final String? location;
  final List<ProfileOrganizationModel> organizations;
  final List<ProfileEducationModel> education;
  final EntityStatisticsModel statistics;
  final String source;
  final String dataQuality;
  final DateTime? collectedAt;

  NormalizedProfileModel({
    required this.platform,
    this.platformId,
    this.username,
    this.displayName,
    this.bio,
    required this.profileUrl,
    this.avatarUrl,
    this.website,
    this.location,
    this.organizations = const [],
    this.education = const [],
    required this.statistics,
    this.source = 'public_metadata_aggregator',
    this.dataQuality = 'medium',
    this.collectedAt,
  });

  factory NormalizedProfileModel.fromJson(Map<String, dynamic> json) {
    final orgsList = (json['organizations'] as List<dynamic>? ?? [])
        .map((e) => ProfileOrganizationModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final eduList = (json['education'] as List<dynamic>? ?? [])
        .map((e) => ProfileEducationModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final stats = json['statistics'] != null
        ? EntityStatisticsModel.fromJson(json['statistics'] as Map<String, dynamic>)
        : EntityStatisticsModel();

    DateTime? collected;
    if (json['collected_at'] != null) {
      collected = DateTime.tryParse(json['collected_at'].toString());
    }

    return NormalizedProfileModel(
      platform: json['platform'] as String? ?? 'generic',
      platformId: json['platform_id'] as String?,
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      bio: json['bio'] as String?,
      profileUrl: json['profile_url']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString(),
      website: json['website'] as String?,
      location: json['location'] as String?,
      organizations: orgsList,
      education: eduList,
      statistics: stats,
      source: json['source'] as String? ?? 'public_metadata_aggregator',
      dataQuality: json['data_quality'] as String? ?? 'medium',
      collectedAt: collected,
    );
  }

  Map<String, dynamic> toJson() => {
        'platform': platform,
        'platform_id': platformId,
        'username': username,
        'display_name': displayName,
        'bio': bio,
        'profile_url': profileUrl,
        'avatar_url': avatarUrl,
        'website': website,
        'location': location,
        'organizations': organizations.map((e) => e.toJson()).toList(),
        'education': education.map((e) => e.toJson()).toList(),
        'statistics': statistics.toJson(),
        'source': source,
        'data_quality': dataQuality,
        'collected_at': collectedAt?.toIso8601String(),
      };
}

class RelationshipSignalModel {
  final String type; // same_organization, common_education, same_location, mutual_collaboration
  final String? organization;
  final String? location;
  final String confidence; // confirmed, strong_signal, possible, unknown
  final List<String> evidence;

  RelationshipSignalModel({
    required this.type,
    this.organization,
    this.location,
    required this.confidence,
    this.evidence = const [],
  });

  factory RelationshipSignalModel.fromJson(Map<String, dynamic> json) {
    final evList = (json['evidence'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    return RelationshipSignalModel(
      type: json['type'] as String? ?? 'general_signal',
      organization: json['organization'] as String?,
      location: json['location'] as String?,
      confidence: json['confidence'] as String? ?? 'possible',
      evidence: evList,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'organization': organization,
        'location': location,
        'confidence': confidence,
        'evidence': evidence,
      };
}

class AnalysisResultModel {
  final String summary;
  final List<RelationshipSignalModel> relationshipSignals;
  final List<String> uncertainties;

  AnalysisResultModel({
    required this.summary,
    this.relationshipSignals = const [],
    this.uncertainties = const [],
  });

  factory AnalysisResultModel.fromJson(Map<String, dynamic> json) {
    final signals = (json['relationship_signals'] as List<dynamic>? ?? [])
        .map((e) => RelationshipSignalModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final uncerts = (json['uncertainties'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    return AnalysisResultModel(
      summary: json['summary'] as String? ?? '',
      relationshipSignals: signals,
      uncertainties: uncerts,
    );
  }

  Map<String, dynamic> toJson() => {
        'summary': summary,
        'relationship_signals': relationshipSignals.map((e) => e.toJson()).toList(),
        'uncertainties': uncertainties,
      };
}

class AnalysisJobResponseModel {
  final String jobId;
  final String status; // queued, processing, completed, failed
  final int progress; // 0..100
  final String currentStep;
  final NormalizedProfileModel? profileA;
  final NormalizedProfileModel? profileB;
  final AnalysisResultModel? result;
  final String? error;

  AnalysisJobResponseModel({
    required this.jobId,
    required this.status,
    this.progress = 0,
    this.currentStep = '',
    this.profileA,
    this.profileB,
    this.result,
    this.error,
  });

  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isProcessing => status == 'processing' || status == 'queued';

  factory AnalysisJobResponseModel.fromJson(Map<String, dynamic> json) {
    return AnalysisJobResponseModel(
      jobId: json['job_id'] as String? ?? '',
      status: json['status'] as String? ?? 'queued',
      progress: json['progress'] as int? ?? 0,
      currentStep: json['current_step'] as String? ?? '',
      profileA: json['profile_a'] != null
          ? NormalizedProfileModel.fromJson(json['profile_a'] as Map<String, dynamic>)
          : null,
      profileB: json['profile_b'] != null
          ? NormalizedProfileModel.fromJson(json['profile_b'] as Map<String, dynamic>)
          : null,
      result: json['result'] != null
          ? AnalysisResultModel.fromJson(json['result'] as Map<String, dynamic>)
          : null,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'job_id': jobId,
        'status': status,
        'progress': progress,
        'current_step': currentStep,
        'profile_a': profileA?.toJson(),
        'profile_b': profileB?.toJson(),
        'result': result?.toJson(),
        'error': error,
      };
}
