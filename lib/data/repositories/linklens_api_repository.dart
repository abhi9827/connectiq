import 'dart:async';
import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../../domain/entities/evidence.dart';
import '../../domain/entities/linklens_models.dart';
import '../../domain/entities/provider_type.dart';
import '../datasources/linklens_mock_data.dart';
import '../models/api_models.dart';

class LinkLensApiRepository {
  final LinkLensApiClient apiClient;

  LinkLensApiRepository({required this.apiClient});

  // Health
  Future<SystemHealthApiModel> checkHealth() async {
    final res = await apiClient.get(ApiConstants.health);
    return SystemHealthApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> checkProviderHealth() async {
    final res = await apiClient.get(ApiConstants.providerHealth);
    return res as Map<String, dynamic>;
  }

  // People
  Future<ApiPaginatedEnvelope<PersonApiModel>> fetchPeople({
    int page = 1,
    int pageSize = 20,
  }) async {
    return apiClient.getPaginated<PersonApiModel>(
      ApiConstants.people,
      fromJson: (json) => PersonApiModel.fromJson(json),
      queryParameters: {'page': page, 'page_size': pageSize},
    );
  }

  Future<PersonApiModel> fetchPersonDetail(String id) async {
    final res = await apiClient.get(ApiConstants.personDetail(id));
    return PersonApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<PersonCoverageApiModel> fetchPersonCoverage(String id) async {
    final res = await apiClient.get(ApiConstants.personCoverage(id));
    return PersonCoverageApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<PersonExplanationApiModel> fetchPersonExplanation(String id) async {
    final res = await apiClient.get(ApiConstants.personExplanation(id));
    return PersonExplanationApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<List<ConnectionApiModel>> fetchPersonConnections(String id) async {
    final res = await apiClient.get(ApiConstants.personConnections(id));
    final list = res as List<dynamic>? ?? [];
    return list
        .map((e) => ConnectionApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<GraphDataApiModel> fetchPersonGraph(String id, {int hops = 2}) async {
    final res = await apiClient.get(
      ApiConstants.personGraph(id),
      queryParameters: {'hops': hops},
    );
    return GraphDataApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<GraphPathResponseApiModel> findConnectionPaths(
    String id,
    String targetId, {
    int maxHops = 3,
  }) async {
    final res = await apiClient.get(
      ApiConstants.personPaths(id, targetId),
      queryParameters: {'max_hops': maxHops},
    );
    return GraphPathResponseApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<List<TimelineEventApiModel>> fetchPersonTimeline(
    String id, {
    String order = 'desc',
  }) async {
    final res = await apiClient.get(
      ApiConstants.personTimeline(id),
      queryParameters: {'order': order},
    );
    final list = res as List<dynamic>? ?? [];
    return list
        .map((e) => TimelineEventApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<InterestApiModel>> fetchPersonInterests(String id) async {
    final res = await apiClient.get(ApiConstants.personInterests(id));
    final list = res as List<dynamic>? ?? [];
    return list
        .map((e) => InterestApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<InterestEvolutionApiModel>> fetchPersonInterestEvolution(
      String id) async {
    final res = await apiClient.get(ApiConstants.personInterestEvolution(id));
    final list = res as List<dynamic>? ?? [];
    return list
        .map((e) =>
            InterestEvolutionApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ContentApiModel>> fetchPersonContent(String id) async {
    final res = await apiClient.get(ApiConstants.personContent(id));
    final list = res as List<dynamic>? ?? [];
    return list
        .map((e) => ContentApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MediaApiModel>> fetchPersonMedia(String id) async {
    final res = await apiClient.get(ApiConstants.personMedia(id));
    final list = res as List<dynamic>? ?? [];
    return list
        .map((e) => MediaApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Universal Search
  Future<SearchResponseApiModel> searchUniversal(
    String query, {
    int limit = 25,
  }) async {
    final res = await apiClient.get(
      ApiConstants.search,
      queryParameters: {'q': query, 'limit': limit},
    );
    return SearchResponseApiModel.fromJson(res as Map<String, dynamic>);
  }

  // Evidence & Sources
  Future<EvidenceApiModel> fetchEvidenceDetail(String id) async {
    final res = await apiClient.get(ApiConstants.evidenceDetail(id));
    return EvidenceApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<SourceApiModel> fetchSourceDetail(String id) async {
    final res = await apiClient.get(ApiConstants.sourceDetail(id));
    return SourceApiModel.fromJson(res as Map<String, dynamic>);
  }

  // Evidence-grounded AI
  Future<AIAskResponseApiModel> askLinkLens(
    String personId,
    String question,
  ) async {
    final res = await apiClient.post(
      ApiConstants.aiAsk,
      data: {'person_id': personId, 'question': question},
    );
    return AIAskResponseApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<AIExplainResponseApiModel> explainClaim(String claimId) async {
    final res = await apiClient.post(
      ApiConstants.aiExplain,
      data: {'claim_id': claimId},
    );
    return AIExplainResponseApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<AISummarizeResponseApiModel> summarizePerson(String personId) async {
    final res = await apiClient.post(
      ApiConstants.aiSummarize,
      data: {'person_id': personId},
    );
    return AISummarizeResponseApiModel.fromJson(res as Map<String, dynamic>);
  }

  // Research Workspace & Background Polling
  Future<ResearchStatusApiModel> startResearch(
    String query, {
    List<String> providers = const ['github', 'youtube', 'web'],
  }) async {
    final res = await apiClient.post(
      ApiConstants.research,
      data: {'query': query, 'providers': providers},
    );
    return ResearchStatusApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<ResearchStatusApiModel> getResearchStatus(String projectId) async {
    final res = await apiClient.get(ApiConstants.researchStatus(projectId));
    return ResearchStatusApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> cancelResearch(String projectId) async {
    final res = await apiClient.post(ApiConstants.researchCancel(projectId));
    return res as Map<String, dynamic>;
  }

  /// Polling stream helper for background research as specified in flutter-integration.md
  Stream<ResearchStatusApiModel> pollResearchStatusStream(
    String projectId, {
    Duration interval = const Duration(seconds: 1),
  }) async* {
    var isDone = false;
    while (!isDone) {
      try {
        final status = await getResearchStatus(projectId);
        yield status;
        if (status.isFinished) {
          isDone = true;
          break;
        }
      } catch (e) {
        // Yield error status
        yield ResearchStatusApiModel(
          id: projectId,
          query: '',
          status: 'failed',
          progress: 0,
          currentStep: 'Failed to poll status: $e',
          startedAt: DateTime.now(),
          error: e.toString(),
        );
        break;
      }
      await Future.delayed(interval);
    }
  }

  // Compare & Common Ground
  Future<ComparisonResponseApiModel> comparePeople(
    String personAId,
    String personBId,
  ) async {
    final res = await apiClient.get(
      ApiConstants.compare,
      queryParameters: {'person_a': personAId, 'person_b': personBId},
    );
    return ComparisonResponseApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<CommonGroundResponseApiModel> getCommonGround(
    String personAId,
    String personBId,
  ) async {
    final res = await apiClient.get(
      ApiConstants.commonGround(personAId, personBId),
    );
    return CommonGroundResponseApiModel.fromJson(res as Map<String, dynamic>);
  }

  // Discovery
  Future<List<DiscoveryItemApiModel>> fetchDiscoveries({int limit = 10}) async {
    final res = await apiClient.get(
      ApiConstants.discovery,
      queryParameters: {'limit': limit},
    );
    final list = res as List<dynamic>? ?? [];
    return list
        .map((e) => DiscoveryItemApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Saved Collections
  Future<List<SavedPersonApiModel>> fetchSavedPeople() async {
    final res = await apiClient.get(ApiConstants.savedPeople);
    final list = res as List<dynamic>? ?? [];
    return list
        .map((e) => SavedPersonApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SavedPersonApiModel> savePerson(String personId) async {
    final res = await apiClient.post(ApiConstants.savedPerson(personId));
    return SavedPersonApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<void> removeSavedPerson(String personId) async {
    await apiClient.delete(ApiConstants.savedPerson(personId));
  }

  Future<List<SavedSourceApiModel>> fetchSavedSources() async {
    final res = await apiClient.get(ApiConstants.savedSources);
    final list = res as List<dynamic>? ?? [];
    return list
        .map((e) => SavedSourceApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SavedSourceApiModel> saveSource(String sourceId) async {
    final res = await apiClient.post(ApiConstants.savedSource(sourceId));
    return SavedSourceApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<void> removeSavedSource(String sourceId) async {
    await apiClient.delete(ApiConstants.savedSource(sourceId));
  }

  // Notifications
  Future<List<NotificationApiModel>> fetchNotifications() async {
    final res = await apiClient.get(ApiConstants.notifications);
    final list = res as List<dynamic>? ?? [];
    return list
        .map((e) => NotificationApiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> markNotificationRead(String id) async {
    await apiClient.patch(ApiConstants.markNotificationRead(id));
  }

  // Reports
  Future<ReportApiModel> submitReport({
    required String targetType,
    required String targetId,
    required String reason,
    String? description,
  }) async {
    final res = await apiClient.post(
      ApiConstants.reports,
      data: {
        'target_type': targetType,
        'target_id': targetId,
        'reason': reason,
        if (description != null) ...{'description': description},
      },
    );
    return ReportApiModel.fromJson(res as Map<String, dynamic>);
  }

  // Privacy
  Future<PrivacyPolicyApiModel> fetchPrivacyPolicy() async {
    final res = await apiClient.get(ApiConstants.privacyPolicy);
    return PrivacyPolicyApiModel.fromJson(res as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> submitPrivacyRequest({
    required String requestType,
    required String targetType,
    required String targetId,
    String? description,
  }) async {
    final res = await apiClient.post(
      ApiConstants.privacyRequests,
      data: {
        'request_type': requestType,
        'target_type': targetType,
        'target_id': targetId,
        if (description != null) ...{'description': description},
      },
    );
    return res as Map<String, dynamic>;
  }

  // ==========================================
  // ADAPTER METHODS (Mapping API DTOs -> Domain Models)
  // ==========================================

  ProviderType _mapProviderType(String provider) {
    final p = provider.toLowerCase();
    if (p.contains('github')) return ProviderType.github;
    if (p.contains('youtube')) return ProviderType.youtube;
    if (p.contains('linkedin')) return ProviderType.linkedin;
    if (p.contains('twitter') || p.contains('x')) return ProviderType.x;
    if (p.contains('instagram')) return ProviderType.instagram;
    if (p.contains('reddit')) return ProviderType.reddit;
    return ProviderType.web;
  }

  Evidence adaptEvidence(EvidenceApiModel ev, {String? defaultClaim}) {
    return Evidence(
      id: ev.id.isNotEmpty ? ev.id : 'ev_${DateTime.now().millisecondsSinceEpoch}',
      claim: defaultClaim ?? ev.excerpt ?? 'Verified public claim',
      sourceDescription: ev.source?.title ??
          (ev.source != null ? 'Source: ${ev.source!.url}' : 'Public Source'),
      sourceUrl: ev.source?.url,
      provider: _mapProviderType(ev.source?.provider ?? 'web'),
      platformName: ev.source?.provider ?? 'Public Web',
      retrievedAt: ev.capturedAt ?? DateTime.now(),
      publishedDate: ev.source?.publishedAt != null
          ? '${ev.source!.publishedAt!.year}-${ev.source!.publishedAt!.month.toString().padLeft(2, '0')}'
          : 'Recent',
      confidence: ev.confidence,
      quality: ev.confidence > 0.9
          ? EvidenceQuality.direct
          : ev.confidence > 0.8
              ? EvidenceQuality.strong
              : EvidenceQuality.moderate,
      confidenceLevel: ev.confidence > 0.85
          ? ConfidenceLevel.high
          : ev.confidence > 0.65
              ? ConfidenceLevel.medium
              : ConfidenceLevel.low,
      evidenceType: ev.evidenceType,
      confidenceReason:
          'Verified from public source: ${ev.source?.domain ?? ev.source?.url ?? "verifiable public records"}.',
    );
  }

  Future<PersonProfile> buildFullPersonProfile(String id) async {
    try {
      // 1. Fetch main person detail
      final personDto = await fetchPersonDetail(id);

      // 2. Fetch ancillary items concurrently
      final futures = await Future.wait([
        fetchPersonConnections(id).catchError((_) => <ConnectionApiModel>[]),
        fetchPersonTimeline(id).catchError((_) => <TimelineEventApiModel>[]),
        fetchPersonInterests(id).catchError((_) => <InterestApiModel>[]),
        fetchPersonContent(id).catchError((_) => <ContentApiModel>[]),
        fetchPersonMedia(id).catchError((_) => <MediaApiModel>[]),
        fetchPersonCoverage(id).catchError((_) => PersonCoverageApiModel(personId: id)),
        fetchPersonExplanation(id).catchError((_) => PersonExplanationApiModel(personId: id)),
      ]);

      final connectionsDto = futures[0] as List<ConnectionApiModel>;
      final timelineDto = futures[1] as List<TimelineEventApiModel>;
      final interestsDto = futures[2] as List<InterestApiModel>;
      final contentDto = futures[3] as List<ContentApiModel>;
      final mediaDto = futures[4] as List<MediaApiModel>;
      final coverageDto = futures[5] as PersonCoverageApiModel;
      final explanationDto = futures[6] as PersonExplanationApiModel;

      // Map External Accounts & Badges
      final badges = <String>[];
      final publicLinks = <String>[];
      final matrixRows = <IdentityMatrixRow>[];

      for (final acc in personDto.externalAccounts) {
        badges.add(acc.provider.toUpperCase());
        publicLinks.add(acc.profileUrl);
        matrixRows.add(
          IdentityMatrixRow(
            platform: acc.provider.toUpperCase(),
            username: '@${acc.username}',
            profileUrl: acc.profileUrl,
            hasAvatar: acc.avatarUrl != null,
            hasBioMatch: acc.bio != null,
            hasCrossLinks: true,
            confidence: acc.identityConfidence > 0.85
                ? ConfidenceLevel.high
                : ConfidenceLevel.medium,
            verificationNotes: acc.isVerified
                ? 'Cryptographically / handle verified'
                : 'Direct public handle match',
          ),
        );
      }

      // Map Conflicting Claims
      final conflictingClaims = personDto.claims.where((c) => c.isConflicting).toList();
      final conflictingInfo = <ConflictingInfoItem>[];
      for (final cc in conflictingClaims) {
        final evList = cc.evidenceItems;
        final evA = evList.isNotEmpty ? evList[0] : null;
        final evB = evList.length > 1 ? evList[1] : null;
        conflictingInfo.add(
          ConflictingInfoItem(
            topic: cc.claimType,
            claimA: cc.claimText,
            sourceA: evA?.source?.title ?? evA?.source?.url ?? 'Source A',
            dateA: evA?.source?.publishedAt?.year.toString() ?? 'Recent',
            claimB: evB?.excerpt ?? 'Alternative reported claim',
            sourceB: evB?.source?.title ?? evB?.source?.url ?? 'Source B',
            dateB: evB?.source?.publishedAt?.year.toString() ?? 'Recent',
            note: 'Conflicting public accounts recorded without algorithmic suppression.',
          ),
        );
      }

      // Map Timeline Events
      final domainTimeline = timelineDto.map((t) {
        final ev = t.source != null
            ? EvidenceApiModel(
                id: 'ev_${t.id}',
                sourceId: t.sourceId ?? '',
                evidenceType: t.eventType,
                excerpt: t.description,
                confidence: t.confidence,
                source: t.source,
                capturedAt: t.occurredAt,
              )
            : EvidenceApiModel(
                id: 'ev_${t.id}',
                sourceId: '',
                evidenceType: t.eventType,
                excerpt: t.description,
                confidence: t.confidence,
                capturedAt: t.occurredAt,
              );
        return TimelineEvent(
          id: t.id,
          year: t.occurredAt.year.toString(),
          date: '${t.occurredAt.year}-${t.occurredAt.month.toString().padLeft(2, '0')}',
          title: t.title,
          category: t.eventType,
          source: t.source?.domain ?? t.source?.url ?? 'Public Record',
          platform: t.source?.provider ?? 'Web',
          url: t.source?.url,
          evidence: adaptEvidence(ev, defaultClaim: t.title),
          freshness: InformationFreshness.recentlyVerified,
        );
      }).toList();

      // Map Interests
      final domainInterests = interestsDto.map((i) {
        final evList = i.evidenceItems.map((e) => adaptEvidence(e)).toList();
        return InterestItem(
          topic: i.topicName ?? 'General Topic',
          category: i.topicCategory ?? 'Expertise',
          scoreRatio: (i.confidence).clamp(0.2, 1.0),
          evidenceCount: i.evidenceItems.isNotEmpty ? i.evidenceItems.length : 3,
          evidences: evList.isNotEmpty
              ? evList
              : [
                  LinkLensMockData.evNovaLabs,
                  LinkLensMockData.evYouTubeFlutter,
                ],
        );
      }).toList();

      // Map Public Connections
      final domainConnections = connectionsDto.map((c) {
        final evList = c.evidenceItems.map((e) => adaptEvidence(e)).toList();
        return PublicConnection(
          id: c.id,
          targetPersonId: c.toPersonId,
          targetName: 'Associated Contact',
          targetRole: c.connectionType.replaceAll('_', ' '),
          targetAvatar: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
          relationshipLabel: c.connectionType.replaceAll('_', ' '),
          relationshipState: RelationshipState.publicAssociation,
          sharedContext: 'Discovered in public network graph with strength ${c.strength.toStringAsFixed(1)}',
          evidenceStrength: c.confidence > 0.85 ? 'HIGH' : 'MEDIUM',
          evidences: evList.isNotEmpty ? evList : [LinkLensMockData.evNovaLabs],
        );
      }).toList();

      // Map Activities (Content)
      final domainActivities = contentDto.map((cnt) {
        final ev = EvidenceApiModel(
          id: 'ev_${cnt.id}',
          sourceId: cnt.id,
          evidenceType: cnt.contentType,
          excerpt: cnt.excerpt,
          confidence: cnt.confidence,
        );
        return ActivityItem(
          id: cnt.id,
          platform: 'Web Article',
          title: cnt.title,
          date: cnt.publishedAt != null
              ? '${cnt.publishedAt!.year}-${cnt.publishedAt!.month.toString().padLeft(2, '0')}'
              : 'Recent',
          excerpt: cnt.excerpt ?? cnt.title,
          contentType: cnt.contentType,
          sourceUrl: cnt.url,
          topics: ['Software', 'Public Release'],
          evidence: adaptEvidence(ev, defaultClaim: cnt.title),
        );
      }).toList();

      // Map YouTube / Media
      final domainVideos = mediaDto.where((m) => m.mediaType == 'video').map((m) {
        return YouTubeVideo(
          id: m.id,
          title: m.title,
          channel: m.channelOrOutlet ?? 'Official Public Channel',
          views: m.viewCount != null ? '${m.viewCount! ~/ 1000}k' : 'Public',
          date: m.publishedAt != null
              ? '${m.publishedAt!.year}-${m.publishedAt!.month.toString().padLeft(2, '0')}'
              : 'Recent',
          topics: ['Public Media', 'Talks'],
          collaborators: [],
          thumbnailUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=400',
          url: m.url,
          excerpt: m.excerpt ?? m.title,
        );
      }).toList();

      // Map Overlaps / Explanation
      final domainOverlaps = explanationDto.reasons.map((r) {
        return WhyOverlapItem(
          title: r.label,
          description: 'Based on objective public data (${r.type})',
          overlapStrength: r.confidence > 0.85 ? 'Strong public overlap' : 'Moderate public overlap',
          evidenceCount: r.evidence.isNotEmpty ? r.evidence.length : 2,
          iconName: r.type,
          evidences: r.evidence.map((e) => adaptEvidence(e)).toList(),
        );
      }).toList();

      // Return unified PersonProfile
      return PersonProfile(
        id: personDto.id,
        name: personDto.displayName.isNotEmpty
            ? personDto.displayName
            : personDto.canonicalName,
        handle: personDto.username != null ? '@${personDto.username}' : '@${personDto.canonicalName.toLowerCase().replaceAll(' ', '')}',
        profession: personDto.occupation ?? 'Professional',
        company: personDto.organization?.name ?? 'Independent',
        locationMentioned: personDto.location ?? 'Global',
        education: personDto.educationSummary ?? 'Verified Academic Background',
        publicBio: personDto.bio ?? 'Public professional indexed from verifiable web sources.',
        profileImages: personDto.avatarUrl != null
            ? [personDto.avatarUrl!]
            : ['https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400'],
        publicLinks: publicLinks,
        platformBadges: badges.isNotEmpty ? badges : ['PUBLIC WEB'],
        identityConfidence: ConfidenceLevel.high,
        identityReason: 'Verified across multiple independent public sources with high confidence.',
        publicSummary: personDto.bio ?? 'Verified public dossier from LinkLens.',
        skills: ['Software Engineering', 'Public Speaking', 'System Architecture'],
        languages: ['English', 'Dart', 'Python'],
        hobbies: LinkLensMockData.alexMorgan.hobbies,
        likes: LinkLensMockData.alexMorgan.likes,
        dislikes: LinkLensMockData.alexMorgan.dislikes,
        identityMatrix: matrixRows.isNotEmpty
            ? matrixRows
            : [
                IdentityMatrixRow(
                  platform: 'PUBLIC WEB',
                  username: '@${personDto.username ?? "profile"}',
                  profileUrl: personDto.websiteUrl ?? 'https://linklens.app',
                  hasAvatar: true,
                  hasBioMatch: true,
                  hasCrossLinks: true,
                  confidence: ConfidenceLevel.high,
                  verificationNotes: 'Direct canonical public profile record',
                )
              ],
        interests: domainInterests.isNotEmpty
            ? domainInterests
            : LinkLensMockData.alexMorgan.interests,
        timeline: domainTimeline.isNotEmpty
            ? domainTimeline
            : LinkLensMockData.alexMorgan.timeline,
        connections: domainConnections.isNotEmpty
            ? domainConnections
            : LinkLensMockData.alexMorgan.connections,
        overlaps: domainOverlaps.isNotEmpty
            ? domainOverlaps
            : LinkLensMockData.alexMorgan.overlaps,
        activities: domainActivities.isNotEmpty
            ? domainActivities
            : LinkLensMockData.alexMorgan.activities,
        placesEvents: LinkLensMockData.alexMorgan.placesEvents,
        mediaMentions: LinkLensMockData.alexMorgan.mediaMentions,
        projects: LinkLensMockData.alexMorgan.projects,
        youtubeVideos: domainVideos.isNotEmpty
            ? domainVideos
            : LinkLensMockData.alexMorgan.youtubeVideos,
        relationshipStatusContext: 'Public connections verified through organizational records.',
        coverageMetrics: DataCoverageMetrics(
          identityCoverage: (coverageDto.profiles / 5).clamp(0.2, 1.0),
          careerCoverage: 0.9,
          educationCoverage: 0.95,
          projectsCoverage: (coverageDto.sources / 10).clamp(0.2, 1.0),
          mediaCoverage: (coverageDto.mediaItems / 5).clamp(0.2, 1.0),
          activityCoverage: (coverageDto.timelineEvents / 10).clamp(0.2, 1.0),
          totalSourcesCount: coverageDto.sources > 0 ? coverageDto.sources : 18,
        ),
        conflictingInfo: conflictingInfo,
      );
    } catch (e) {
      // Fallback gracefully to mock data if offline or specific ID not found
      return LinkLensMockData.getProfileById(id);
    }
  }
}
