// LinkLens API Data Transfer Objects (DTOs)
// Strongly typed, JSON deserializable models matching backend FastAPI Pydantic schemas.

class OrganizationApiModel {
  final String id;
  final String name;
  final String? domain;
  final String? description;
  final String? logoUrl;

  OrganizationApiModel({
    required this.id,
    required this.name,
    this.domain,
    this.description,
    this.logoUrl,
  });

  factory OrganizationApiModel.fromJson(Map<String, dynamic> json) {
    return OrganizationApiModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      domain: json['domain'] as String?,
      description: json['description'] as String?,
      logoUrl: json['logo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'domain': domain,
        'description': description,
        'logo_url': logoUrl,
      };
}

class ExternalAccountApiModel {
  final String id;
  final String provider;
  final String username;
  final String profileUrl;
  final String? displayName;
  final String? avatarUrl;
  final String? bio;
  final bool isVerified;
  final double identityConfidence;
  final Map<String, dynamic>? confidenceSignals;

  ExternalAccountApiModel({
    required this.id,
    required this.provider,
    required this.username,
    required this.profileUrl,
    this.displayName,
    this.avatarUrl,
    this.bio,
    this.isVerified = false,
    this.identityConfidence = 1.0,
    this.confidenceSignals,
  });

  factory ExternalAccountApiModel.fromJson(Map<String, dynamic> json) {
    return ExternalAccountApiModel(
      id: json['id'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      username: json['username'] as String? ?? '',
      profileUrl: json['profile_url'] as String? ?? '',
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
      identityConfidence:
          (json['identity_confidence'] as num?)?.toDouble() ?? 1.0,
      confidenceSignals: json['confidence_signals'] as Map<String, dynamic>?,
    );
  }
}

class SourceApiModel {
  final String id;
  final String provider;
  final String url;
  final String? title;
  final String? domain;
  final String? author;
  final DateTime? publishedAt;
  final String freshness;
  final double reliabilityLevel;

  SourceApiModel({
    required this.id,
    required this.provider,
    required this.url,
    this.title,
    this.domain,
    this.author,
    this.publishedAt,
    this.freshness = 'fresh',
    this.reliabilityLevel = 0.90,
  });

  factory SourceApiModel.fromJson(Map<String, dynamic> json) {
    return SourceApiModel(
      id: json['id'] as String? ?? '',
      provider: json['provider'] as String? ?? 'web',
      url: json['url'] as String? ?? '',
      title: json['title'] as String?,
      domain: json['domain'] as String?,
      author: json['author'] as String?,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'] as String)
          : null,
      freshness: json['freshness'] as String? ?? 'fresh',
      reliabilityLevel:
          (json['reliability_level'] as num?)?.toDouble() ?? 0.90,
    );
  }
}

class EvidenceApiModel {
  final String id;
  final String sourceId;
  final String evidenceType;
  final String? excerpt;
  final Map<String, dynamic>? structuredData;
  final double confidence;
  final SourceApiModel? source;
  final DateTime? capturedAt;

  EvidenceApiModel({
    required this.id,
    required this.sourceId,
    required this.evidenceType,
    this.excerpt,
    this.structuredData,
    this.confidence = 0.90,
    this.source,
    this.capturedAt,
  });

  factory EvidenceApiModel.fromJson(Map<String, dynamic> json) {
    return EvidenceApiModel(
      id: json['id'] as String? ?? '',
      sourceId: json['source_id'] as String? ?? '',
      evidenceType: json['evidence_type'] as String? ?? 'general',
      excerpt: json['excerpt'] as String?,
      structuredData: json['structured_data'] as Map<String, dynamic>?,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      source: json['source'] != null && json['source'] is Map<String, dynamic>
          ? SourceApiModel.fromJson(json['source'] as Map<String, dynamic>)
          : null,
      capturedAt: json['captured_at'] != null
          ? DateTime.tryParse(json['captured_at'] as String)
          : null,
    );
  }
}

class ClaimApiModel {
  final String id;
  final String subjectPersonId;
  final String claimType;
  final String claimText;
  final Map<String, dynamic>? valueJson;
  final double confidence;
  final String status; // supported, conflicting, unverified, expired
  final List<EvidenceApiModel> evidenceItems;

  ClaimApiModel({
    required this.id,
    required this.subjectPersonId,
    required this.claimType,
    required this.claimText,
    this.valueJson,
    this.confidence = 0.90,
    this.status = 'supported',
    this.evidenceItems = const [],
  });

  bool get isConflicting => status == 'conflicting';

  factory ClaimApiModel.fromJson(Map<String, dynamic> json) {
    return ClaimApiModel(
      id: json['id'] as String? ?? '',
      subjectPersonId: json['subject_person_id'] as String? ?? '',
      claimType: json['claim_type'] as String? ?? 'statement',
      claimText: json['claim_text'] as String? ?? '',
      valueJson: json['value_json'] as Map<String, dynamic>?,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      status: json['status'] as String? ?? 'supported',
      evidenceItems: (json['evidence_items'] as List<dynamic>? ?? [])
          .map((e) => EvidenceApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PersonApiModel {
  final String id;
  final String canonicalName;
  final String displayName;
  final String? username;
  final String? bio;
  final String? avatarUrl;
  final String? location;
  final String? websiteUrl;
  final String? occupation;
  final String? educationSummary;
  final int? birthYear;
  final String? organizationId;
  final OrganizationApiModel? organization;
  final List<ExternalAccountApiModel> externalAccounts;
  final List<ClaimApiModel> claims;

  PersonApiModel({
    required this.id,
    required this.canonicalName,
    required this.displayName,
    this.username,
    this.bio,
    this.avatarUrl,
    this.location,
    this.websiteUrl,
    this.occupation,
    this.educationSummary,
    this.birthYear,
    this.organizationId,
    this.organization,
    this.externalAccounts = const [],
    this.claims = const [],
  });

  factory PersonApiModel.fromJson(Map<String, dynamic> json) {
    return PersonApiModel(
      id: json['id'] as String? ?? '',
      canonicalName: json['canonical_name'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      username: json['username'] as String?,
      bio: json['bio'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      location: json['location'] as String?,
      websiteUrl: json['website_url'] as String?,
      occupation: json['occupation'] as String?,
      educationSummary: json['education_summary'] as String?,
      birthYear: json['birth_year'] as int?,
      organizationId: json['organization_id'] as String?,
      organization: json['organization'] != null &&
              json['organization'] is Map<String, dynamic>
          ? OrganizationApiModel.fromJson(
              json['organization'] as Map<String, dynamic>)
          : null,
      externalAccounts: (json['external_accounts'] as List<dynamic>? ?? [])
          .map((e) =>
              ExternalAccountApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      claims: (json['claims'] as List<dynamic>? ?? [])
          .map((e) => ClaimApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PersonCoverageApiModel {
  final String personId;
  final int profiles;
  final int sources;
  final int claims;
  final int timelineEvents;
  final int connections;
  final int mediaItems;
  final DateTime? lastUpdated;

  PersonCoverageApiModel({
    required this.personId,
    this.profiles = 0,
    this.sources = 0,
    this.claims = 0,
    this.timelineEvents = 0,
    this.connections = 0,
    this.mediaItems = 0,
    this.lastUpdated,
  });

  factory PersonCoverageApiModel.fromJson(Map<String, dynamic> json) {
    return PersonCoverageApiModel(
      personId: json['person_id'] as String? ?? '',
      profiles: json['profiles'] as int? ?? 0,
      sources: json['sources'] as int? ?? 0,
      claims: json['claims'] as int? ?? 0,
      timelineEvents: json['timeline_events'] as int? ?? 0,
      connections: json['connections'] as int? ?? 0,
      mediaItems: json['media_items'] as int? ?? 0,
      lastUpdated: json['last_updated'] != null
          ? DateTime.tryParse(json['last_updated'] as String)
          : null,
    );
  }
}

class ExplanationReasonApiModel {
  final String type;
  final String label;
  final double confidence;
  final List<String> evidenceIds;
  final List<EvidenceApiModel> evidence;

  ExplanationReasonApiModel({
    required this.type,
    required this.label,
    required this.confidence,
    this.evidenceIds = const [],
    this.evidence = const [],
  });

  factory ExplanationReasonApiModel.fromJson(Map<String, dynamic> json) {
    return ExplanationReasonApiModel(
      type: json['type'] as String? ?? 'general',
      label: json['label'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      evidenceIds: (json['evidence_ids'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      evidence: (json['evidence'] as List<dynamic>? ?? [])
          .map((e) => EvidenceApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PersonExplanationApiModel {
  final String personId;
  final List<ExplanationReasonApiModel> reasons;

  PersonExplanationApiModel({
    required this.personId,
    this.reasons = const [],
  });

  factory PersonExplanationApiModel.fromJson(Map<String, dynamic> json) {
    return PersonExplanationApiModel(
      personId: json['person_id'] as String? ?? '',
      reasons: (json['reasons'] as List<dynamic>? ?? [])
          .map((e) =>
              ExplanationReasonApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ConnectionApiModel {
  final String id;
  final String fromPersonId;
  final String toPersonId;
  final String connectionType;
  final double strength;
  final double confidence;
  final bool isPublic;
  final List<EvidenceApiModel> evidenceItems;

  ConnectionApiModel({
    required this.id,
    required this.fromPersonId,
    required this.toPersonId,
    required this.connectionType,
    required this.strength,
    required this.confidence,
    this.isPublic = true,
    this.evidenceItems = const [],
  });

  factory ConnectionApiModel.fromJson(Map<String, dynamic> json) {
    return ConnectionApiModel(
      id: json['id'] as String? ?? '',
      fromPersonId: json['from_person_id'] as String? ?? '',
      toPersonId: json['to_person_id'] as String? ?? '',
      connectionType: json['connection_type'] as String? ?? 'public_association',
      strength: (json['strength'] as num?)?.toDouble() ?? 1.0,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      isPublic: json['is_public'] as bool? ?? true,
      evidenceItems: (json['evidence_items'] as List<dynamic>? ?? [])
          .map((e) => EvidenceApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class GraphNodeApiModel {
  final String id;
  final String label;
  final String canonicalName;
  final String? avatarUrl;
  final String? occupation;
  final int hop;

  GraphNodeApiModel({
    required this.id,
    required this.label,
    required this.canonicalName,
    this.avatarUrl,
    this.occupation,
    this.hop = 0,
  });

  factory GraphNodeApiModel.fromJson(Map<String, dynamic> json) {
    return GraphNodeApiModel(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      canonicalName: json['canonical_name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      occupation: json['occupation'] as String?,
      hop: json['hop'] as int? ?? 0,
    );
  }
}

class GraphEdgeApiModel {
  final String id;
  final String source;
  final String target;
  final String connectionType;
  final double strength;
  final double confidence;
  final int evidenceCount;

  GraphEdgeApiModel({
    required this.id,
    required this.source,
    required this.target,
    required this.connectionType,
    required this.strength,
    required this.confidence,
    this.evidenceCount = 0,
  });

  factory GraphEdgeApiModel.fromJson(Map<String, dynamic> json) {
    return GraphEdgeApiModel(
      id: json['id'] as String? ?? '',
      source: json['source'] as String? ?? '',
      target: json['target'] as String? ?? '',
      connectionType: json['connection_type'] as String? ?? 'public_association',
      strength: (json['strength'] as num?)?.toDouble() ?? 1.0,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      evidenceCount: json['evidence_count'] as int? ?? 0,
    );
  }
}

class GraphDataApiModel {
  final String rootId;
  final int hops;
  final List<GraphNodeApiModel> nodes;
  final List<GraphEdgeApiModel> edges;

  GraphDataApiModel({
    required this.rootId,
    required this.hops,
    this.nodes = const [],
    this.edges = const [],
  });

  factory GraphDataApiModel.fromJson(Map<String, dynamic> json) {
    return GraphDataApiModel(
      rootId: json['root_id'] as String? ?? '',
      hops: json['hops'] as int? ?? 1,
      nodes: (json['nodes'] as List<dynamic>? ?? [])
          .map((e) => GraphNodeApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      edges: (json['edges'] as List<dynamic>? ?? [])
          .map((e) => GraphEdgeApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class GraphPathApiModel {
  final List<String> path;
  final int pathLength;
  final List<String> relationshipTypes;
  final double confidence;
  final List<EvidenceApiModel> evidence;

  GraphPathApiModel({
    required this.path,
    required this.pathLength,
    this.relationshipTypes = const [],
    this.confidence = 0.90,
    this.evidence = const [],
  });

  factory GraphPathApiModel.fromJson(Map<String, dynamic> json) {
    return GraphPathApiModel(
      path: (json['path'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      pathLength: json['path_length'] as int? ?? 1,
      relationshipTypes: (json['relationship_types'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      evidence: (json['evidence'] as List<dynamic>? ?? [])
          .map((e) => EvidenceApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class GraphPathResponseApiModel {
  final String fromPersonId;
  final String toPersonId;
  final List<GraphPathApiModel> paths;

  GraphPathResponseApiModel({
    required this.fromPersonId,
    required this.toPersonId,
    this.paths = const [],
  });

  factory GraphPathResponseApiModel.fromJson(Map<String, dynamic> json) {
    return GraphPathResponseApiModel(
      fromPersonId: json['from_person_id'] as String? ?? '',
      toPersonId: json['to_person_id'] as String? ?? '',
      paths: (json['paths'] as List<dynamic>? ?? [])
          .map((e) => GraphPathApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SearchResultItemApiModel {
  final String id;
  final String type; // person, organization, place, topic, content
  final String title;
  final String? subtitle;
  final String? avatarUrl;
  final String? url;
  final double relevanceScore;
  final double confidence;
  final Map<String, dynamic>? metadata;

  SearchResultItemApiModel({
    required this.id,
    required this.type,
    required this.title,
    this.subtitle,
    this.avatarUrl,
    this.url,
    this.relevanceScore = 1.0,
    this.confidence = 0.90,
    this.metadata,
  });

  factory SearchResultItemApiModel.fromJson(Map<String, dynamic> json) {
    return SearchResultItemApiModel(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? 'person',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      url: json['url'] as String?,
      relevanceScore: (json['relevance_score'] as num?)?.toDouble() ?? 1.0,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }
}

class SearchResponseApiModel {
  final String query;
  final int totalResults;
  final List<SearchResultItemApiModel> results;

  SearchResponseApiModel({
    required this.query,
    required this.totalResults,
    this.results = const [],
  });

  factory SearchResponseApiModel.fromJson(Map<String, dynamic> json) {
    return SearchResponseApiModel(
      query: json['query'] as String? ?? '',
      totalResults: json['total_results'] as int? ?? 0,
      results: (json['results'] as List<dynamic>? ?? [])
          .map((e) =>
              SearchResultItemApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class TimelineEventApiModel {
  final String id;
  final String personId;
  final String eventType;
  final String title;
  final String? description;
  final DateTime occurredAt;
  final double confidence;
  final String? sourceId;
  final SourceApiModel? source;

  TimelineEventApiModel({
    required this.id,
    required this.personId,
    required this.eventType,
    required this.title,
    this.description,
    required this.occurredAt,
    this.confidence = 0.90,
    this.sourceId,
    this.source,
  });

  factory TimelineEventApiModel.fromJson(Map<String, dynamic> json) {
    return TimelineEventApiModel(
      id: json['id'] as String? ?? '',
      personId: json['person_id'] as String? ?? '',
      eventType: json['event_type'] as String? ?? 'other',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      occurredAt: json['occurred_at'] != null
          ? DateTime.tryParse(json['occurred_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      sourceId: json['source_id'] as String?,
      source: json['source'] != null && json['source'] is Map<String, dynamic>
          ? SourceApiModel.fromJson(json['source'] as Map<String, dynamic>)
          : null,
    );
  }
}

class InterestApiModel {
  final String id;
  final String personId;
  final String topicId;
  final String? topicName;
  final String? topicCategory;
  final String interestLevel;
  final double confidence;
  final DateTime firstSeen;
  final DateTime lastSeen;
  final List<EvidenceApiModel> evidenceItems;

  InterestApiModel({
    required this.id,
    required this.personId,
    required this.topicId,
    this.topicName,
    this.topicCategory,
    this.interestLevel = 'mentioned',
    this.confidence = 0.85,
    required this.firstSeen,
    required this.lastSeen,
    this.evidenceItems = const [],
  });

  factory InterestApiModel.fromJson(Map<String, dynamic> json) {
    final topicMap = json['topic'] as Map<String, dynamic>?;
    return InterestApiModel(
      id: json['id'] as String? ?? '',
      personId: json['person_id'] as String? ?? '',
      topicId: json['topic_id'] as String? ?? '',
      topicName: topicMap?['name'] as String? ?? json['topic_name'] as String?,
      topicCategory: topicMap?['category'] as String?,
      interestLevel: json['interest_level'] as String? ?? 'mentioned',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.85,
      firstSeen: json['first_seen'] != null
          ? DateTime.tryParse(json['first_seen'] as String) ?? DateTime.now()
          : DateTime.now(),
      lastSeen: json['last_seen'] != null
          ? DateTime.tryParse(json['last_seen'] as String) ?? DateTime.now()
          : DateTime.now(),
      evidenceItems: (json['evidence_items'] as List<dynamic>? ?? [])
          .map((e) => EvidenceApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class InterestEvolutionApiModel {
  final String topic;
  final String? category;
  final DateTime firstSeen;
  final DateTime lastSeen;
  final int frequency;
  final int recentFrequency;
  final String trend; // emerging, stable, declining
  final String description;

  InterestEvolutionApiModel({
    required this.topic,
    this.category,
    required this.firstSeen,
    required this.lastSeen,
    this.frequency = 1,
    this.recentFrequency = 1,
    this.trend = 'stable',
    required this.description,
  });

  factory InterestEvolutionApiModel.fromJson(Map<String, dynamic> json) {
    return InterestEvolutionApiModel(
      topic: json['topic'] as String? ?? '',
      category: json['category'] as String?,
      firstSeen: json['first_seen'] != null
          ? DateTime.tryParse(json['first_seen'] as String) ?? DateTime.now()
          : DateTime.now(),
      lastSeen: json['last_seen'] != null
          ? DateTime.tryParse(json['last_seen'] as String) ?? DateTime.now()
          : DateTime.now(),
      frequency: json['frequency'] as int? ?? 1,
      recentFrequency: json['recent_frequency'] as int? ?? 1,
      trend: json['trend'] as String? ?? 'stable',
      description: json['description'] as String? ?? '',
    );
  }
}

class ContentApiModel {
  final String id;
  final String authorPersonId;
  final String contentType;
  final String title;
  final String url;
  final String? excerpt;
  final DateTime? publishedAt;
  final double confidence;

  ContentApiModel({
    required this.id,
    required this.authorPersonId,
    required this.contentType,
    required this.title,
    required this.url,
    this.excerpt,
    this.publishedAt,
    this.confidence = 0.90,
  });

  factory ContentApiModel.fromJson(Map<String, dynamic> json) {
    return ContentApiModel(
      id: json['id'] as String? ?? '',
      authorPersonId: json['author_person_id'] as String? ?? '',
      contentType: json['content_type'] as String? ?? 'article',
      title: json['title'] as String? ?? '',
      url: json['url'] as String? ?? '',
      excerpt: json['excerpt'] as String?,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'] as String)
          : null,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
    );
  }
}

class MediaApiModel {
  final String id;
  final String personId;
  final String mediaType;
  final String title;
  final String url;
  final String? channelOrOutlet;
  final String? excerpt;
  final DateTime? publishedAt;
  final int? viewCount;
  final double confidence;

  MediaApiModel({
    required this.id,
    required this.personId,
    required this.mediaType,
    required this.title,
    required this.url,
    this.channelOrOutlet,
    this.excerpt,
    this.publishedAt,
    this.viewCount,
    this.confidence = 0.90,
  });

  factory MediaApiModel.fromJson(Map<String, dynamic> json) {
    return MediaApiModel(
      id: json['id'] as String? ?? '',
      personId: json['person_id'] as String? ?? '',
      mediaType: json['media_type'] as String? ?? 'video',
      title: json['title'] as String? ?? '',
      url: json['url'] as String? ?? '',
      channelOrOutlet: json['channel_or_outlet'] as String?,
      excerpt: json['excerpt'] as String?,
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'] as String)
          : null,
      viewCount: json['view_count'] as int?,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
    );
  }
}

class AIAskResponseApiModel {
  final String answer;
  final List<String> evidenceIds;
  final List<String> sourceIds;
  final double confidence;
  final String limitations;

  AIAskResponseApiModel({
    required this.answer,
    this.evidenceIds = const [],
    this.sourceIds = const [],
    this.confidence = 0.90,
    this.limitations = 'Based strictly on publicly verified sources in LinkLens.',
  });

  factory AIAskResponseApiModel.fromJson(Map<String, dynamic> json) {
    return AIAskResponseApiModel(
      answer: json['answer'] as String? ?? '',
      evidenceIds: (json['evidence_ids'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      sourceIds: (json['source_ids'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      limitations: json['limitations'] as String? ?? '',
    );
  }
}

class AIExplainResponseApiModel {
  final String claimId;
  final String claimText;
  final String explanation;
  final double confidence;
  final List<EvidenceApiModel> supportingEvidence;
  final List<SourceApiModel> sources;
  final List<EvidenceApiModel> conflictingEvidence;
  final String limitations;

  AIExplainResponseApiModel({
    required this.claimId,
    required this.claimText,
    required this.explanation,
    this.confidence = 0.90,
    this.supportingEvidence = const [],
    this.sources = const [],
    this.conflictingEvidence = const [],
    this.limitations = '',
  });

  factory AIExplainResponseApiModel.fromJson(Map<String, dynamic> json) {
    return AIExplainResponseApiModel(
      claimId: json['claim_id'] as String? ?? '',
      claimText: json['claim_text'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      supportingEvidence: (json['supporting_evidence'] as List<dynamic>? ?? [])
          .map((e) => EvidenceApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      sources: (json['sources'] as List<dynamic>? ?? [])
          .map((e) => SourceApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      conflictingEvidence: (json['conflicting_evidence'] as List<dynamic>? ?? [])
          .map((e) => EvidenceApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      limitations: json['limitations'] as String? ?? '',
    );
  }
}

class AISummarizeResponseApiModel {
  final String personId;
  final String canonicalName;
  final String summary;
  final List<String> keyPublicFacts;
  final List<String> evidenceIds;
  final List<String> sourceIds;
  final double confidence;
  final String limitations;

  AISummarizeResponseApiModel({
    required this.personId,
    required this.canonicalName,
    required this.summary,
    this.keyPublicFacts = const [],
    this.evidenceIds = const [],
    this.sourceIds = const [],
    this.confidence = 0.90,
    this.limitations = '',
  });

  factory AISummarizeResponseApiModel.fromJson(Map<String, dynamic> json) {
    return AISummarizeResponseApiModel(
      personId: json['person_id'] as String? ?? '',
      canonicalName: json['canonical_name'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      keyPublicFacts: (json['key_public_facts'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      evidenceIds: (json['evidence_ids'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      sourceIds: (json['source_ids'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      limitations: json['limitations'] as String? ?? '',
    );
  }
}

class ResearchStatusApiModel {
  final String id;
  final String query;
  final String status; // queued, discovering, fetching, processing, resolving, building_graph, completed, failed, cancelled
  final int progress; // 0..100
  final String currentStep;
  final DateTime startedAt;
  final DateTime? completedAt;
  final String? error;

  ResearchStatusApiModel({
    required this.id,
    required this.query,
    required this.status,
    required this.progress,
    required this.currentStep,
    required this.startedAt,
    this.completedAt,
    this.error,
  });

  bool get isFinished =>
      status == 'completed' || status == 'failed' || status == 'cancelled';

  factory ResearchStatusApiModel.fromJson(Map<String, dynamic> json) {
    return ResearchStatusApiModel(
      id: json['id'] as String? ?? '',
      query: json['query'] as String? ?? '',
      status: json['status'] as String? ?? 'queued',
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      currentStep: json['current_step'] as String? ?? 'Initializing research',
      startedAt: json['started_at'] != null
          ? DateTime.tryParse(json['started_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'] as String)
          : null,
      error: json['error'] as String?,
    );
  }
}

class CommonGroundItemApiModel {
  final String category;
  final String title;
  final String description;
  final List<String> evidenceIds;

  CommonGroundItemApiModel({
    required this.category,
    required this.title,
    required this.description,
    this.evidenceIds = const [],
  });

  factory CommonGroundItemApiModel.fromJson(Map<String, dynamic> json) {
    return CommonGroundItemApiModel(
      category: json['category'] as String? ?? 'shared',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      evidenceIds: (json['evidence_ids'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class CommonGroundResponseApiModel {
  final String personAId;
  final String personBId;
  final String personAName;
  final String personBName;
  final List<CommonGroundItemApiModel> sharedItems;
  final int totalSharedPoints;

  CommonGroundResponseApiModel({
    required this.personAId,
    required this.personBId,
    required this.personAName,
    required this.personBName,
    this.sharedItems = const [],
    this.totalSharedPoints = 0,
  });

  factory CommonGroundResponseApiModel.fromJson(Map<String, dynamic> json) {
    return CommonGroundResponseApiModel(
      personAId: json['person_a_id'] as String? ?? '',
      personBId: json['person_b_id'] as String? ?? '',
      personAName: json['person_a_name'] as String? ?? '',
      personBName: json['person_b_name'] as String? ?? '',
      sharedItems: (json['shared_items'] as List<dynamic>? ?? [])
          .map((e) =>
              CommonGroundItemApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalSharedPoints: json['total_shared_points'] as int? ?? 0,
    );
  }
}

class DifferenceItemApiModel {
  final String category;
  final String? personAValue;
  final String? personBValue;

  DifferenceItemApiModel({
    required this.category,
    this.personAValue,
    this.personBValue,
  });

  factory DifferenceItemApiModel.fromJson(Map<String, dynamic> json) {
    return DifferenceItemApiModel(
      category: json['category'] as String? ?? '',
      personAValue: json['person_a_value'] as String?,
      personBValue: json['person_b_value'] as String?,
    );
  }
}

class ComparisonResponseApiModel {
  final PersonApiModel personA;
  final PersonApiModel personB;
  final PersonCoverageApiModel? personACoverage;
  final PersonCoverageApiModel? personBCoverage;
  final CommonGroundResponseApiModel commonGround;
  final List<DifferenceItemApiModel> differences;
  final double confidence;
  final String evidenceSummary;

  ComparisonResponseApiModel({
    required this.personA,
    required this.personB,
    this.personACoverage,
    this.personBCoverage,
    required this.commonGround,
    this.differences = const [],
    this.confidence = 0.90,
    required this.evidenceSummary,
  });

  factory ComparisonResponseApiModel.fromJson(Map<String, dynamic> json) {
    return ComparisonResponseApiModel(
      personA: PersonApiModel.fromJson(
          json['person_a'] as Map<String, dynamic>? ?? {}),
      personB: PersonApiModel.fromJson(
          json['person_b'] as Map<String, dynamic>? ?? {}),
      personACoverage: json['person_a_coverage'] != null
          ? PersonCoverageApiModel.fromJson(
              json['person_a_coverage'] as Map<String, dynamic>)
          : null,
      personBCoverage: json['person_b_coverage'] != null
          ? PersonCoverageApiModel.fromJson(
              json['person_b_coverage'] as Map<String, dynamic>)
          : null,
      commonGround: CommonGroundResponseApiModel.fromJson(
          json['common_ground'] as Map<String, dynamic>? ?? {}),
      differences: (json['differences'] as List<dynamic>? ?? [])
          .map((e) =>
              DifferenceItemApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      evidenceSummary: json['evidence_summary'] as String? ?? '',
    );
  }
}

class DiscoveryItemApiModel {
  final String id;
  final String canonicalName;
  final String displayName;
  final String? occupation;
  final String? avatarUrl;
  final String? sharedReason;
  final double score;

  DiscoveryItemApiModel({
    required this.id,
    required this.canonicalName,
    required this.displayName,
    this.occupation,
    this.avatarUrl,
    this.sharedReason,
    this.score = 1.0,
  });

  factory DiscoveryItemApiModel.fromJson(Map<String, dynamic> json) {
    return DiscoveryItemApiModel(
      id: json['id'] as String? ?? '',
      canonicalName: json['canonical_name'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      occupation: json['occupation'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      sharedReason: json['shared_reason'] as String? ??
          json['explanation'] as String?,
      score: (json['score'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

class SavedPersonApiModel {
  final String id;
  final String userId;
  final String personId;
  final DateTime createdAt;
  final PersonApiModel? person;

  SavedPersonApiModel({
    required this.id,
    required this.userId,
    required this.personId,
    required this.createdAt,
    this.person,
  });

  factory SavedPersonApiModel.fromJson(Map<String, dynamic> json) {
    return SavedPersonApiModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      personId: json['person_id'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      person: json['person'] != null && json['person'] is Map<String, dynamic>
          ? PersonApiModel.fromJson(json['person'] as Map<String, dynamic>)
          : null,
    );
  }
}

class SavedSourceApiModel {
  final String id;
  final String userId;
  final String sourceId;
  final DateTime createdAt;
  final SourceApiModel? source;

  SavedSourceApiModel({
    required this.id,
    required this.userId,
    required this.sourceId,
    required this.createdAt,
    this.source,
  });

  factory SavedSourceApiModel.fromJson(Map<String, dynamic> json) {
    return SavedSourceApiModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      sourceId: json['source_id'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      source: json['source'] != null && json['source'] is Map<String, dynamic>
          ? SourceApiModel.fromJson(json['source'] as Map<String, dynamic>)
          : null,
    );
  }
}

class NotificationApiModel {
  final String id;
  final String userId;
  final String notificationType;
  final String title;
  final String message;
  final bool isRead;
  final Map<String, dynamic>? dataJson;
  final DateTime createdAt;

  NotificationApiModel({
    required this.id,
    required this.userId,
    required this.notificationType,
    required this.title,
    required this.message,
    required this.isRead,
    this.dataJson,
    required this.createdAt,
  });

  factory NotificationApiModel.fromJson(Map<String, dynamic> json) {
    return NotificationApiModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      notificationType: json['notification_type'] as String? ?? 'general',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
      dataJson: json['data_json'] as Map<String, dynamic>?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class ReportApiModel {
  final String id;
  final String? userId;
  final String targetType;
  final String targetId;
  final String reason;
  final String? description;
  final String status;
  final DateTime createdAt;

  ReportApiModel({
    required this.id,
    this.userId,
    required this.targetType,
    required this.targetId,
    required this.reason,
    this.description,
    required this.status,
    required this.createdAt,
  });

  factory ReportApiModel.fromJson(Map<String, dynamic> json) {
    return ReportApiModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String?,
      targetType: json['target_type'] as String? ?? 'person',
      targetId: json['target_id'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      description: json['description'] as String?,
      status: json['status'] as String? ?? 'open',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class PrivacyPolicyApiModel {
  final List<String> principles;
  final List<String> allowedData;
  final List<String> prohibitedActions;
  final bool optOutAvailable;
  final String contactEmail;

  PrivacyPolicyApiModel({
    this.principles = const [],
    this.allowedData = const [],
    this.prohibitedActions = const [],
    this.optOutAvailable = true,
    this.contactEmail = 'privacy@linklens.app',
  });

  factory PrivacyPolicyApiModel.fromJson(Map<String, dynamic> json) {
    return PrivacyPolicyApiModel(
      principles: (json['principles'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      allowedData: (json['allowed_data'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      prohibitedActions: (json['prohibited_actions'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      optOutAvailable: json['opt_out_available'] as bool? ?? true,
      contactEmail:
          json['contact_email'] as String? ?? 'privacy@linklens.app',
    );
  }
}

class SystemHealthApiModel {
  final String status;
  final String api;
  final String database;
  final String worker;
  final String storage;
  final String app;
  final String env;
  final String version;

  SystemHealthApiModel({
    required this.status,
    required this.api,
    required this.database,
    required this.worker,
    required this.storage,
    required this.app,
    required this.env,
    required this.version,
  });

  bool get isHealthy => status == 'healthy' && api == 'healthy';

  factory SystemHealthApiModel.fromJson(Map<String, dynamic> json) {
    return SystemHealthApiModel(
      status: json['status'] as String? ?? 'unknown',
      api: json['api'] as String? ?? 'unknown',
      database: json['database'] as String? ?? 'unknown',
      worker: json['worker'] as String? ?? 'unknown',
      storage: json['storage'] as String? ?? 'unknown',
      app: json['app'] as String? ?? 'LINKLENS',
      env: json['env'] as String? ?? 'development',
      version: json['version'] as String? ?? '1.0.0',
    );
  }
}
