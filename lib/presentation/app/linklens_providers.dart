import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../core/network/api_client.dart';
import '../../data/datasources/linklens_mock_data.dart';
import '../../data/models/api_models.dart';
import '../../data/repositories/linklens_api_repository.dart';
import '../../domain/entities/evidence.dart';
import '../../domain/entities/linklens_models.dart';

// ============================================================================
// Core API & Repository Providers
// ============================================================================

final apiClientProvider = Provider<LinkLensApiClient>((ref) {
  return LinkLensApiClient();
});

final linklensRepositoryProvider = Provider<LinkLensApiRepository>((ref) {
  final client = ref.watch(apiClientProvider);
  return LinkLensApiRepository(apiClient: client);
});

final systemHealthProvider = FutureProvider<SystemHealthApiModel>((ref) async {
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    return await repo.checkHealth();
  } catch (e) {
    return SystemHealthApiModel(
      status: 'offline',
      api: 'unavailable',
      database: 'unavailable',
      worker: 'unavailable',
      storage: 'unavailable',
      app: 'LINKLENS',
      env: 'local_fallback',
      version: '1.0.0',
    );
  }
});

// UI State
final activeEvidenceProvider = StateProvider<Evidence?>((ref) => null);
final isEvidenceDrawerOpenProvider = StateProvider<bool>((ref) => false);
final activePersonIdProvider = StateProvider<String>((ref) => 'alex_morgan');
final searchQueryProvider = StateProvider<String>((ref) => '');
final searchCategoryProvider = StateProvider<String>((ref) => 'All');

// ============================================================================
// People & Profile Providers
// ============================================================================

final peopleListProvider = FutureProvider<List<PersonApiModel>>((ref) async {
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    final paginated = await repo.fetchPeople(page: 1, pageSize: 20);
    return paginated.items;
  } catch (_) {
    // Return empty list on failure, screens will fall back smoothly
    return [];
  }
});

/// Live profile fetched from API, with graceful fallback to mock data
final liveProfileProvider =
    FutureProvider.family<PersonProfile, String>((ref, id) async {
  final repo = ref.watch(linklensRepositoryProvider);
  return repo.buildFullPersonProfile(id);
});

/// Synchronous profile provider for components requiring non-async PersonProfile
final currentProfileProvider = Provider<PersonProfile>((ref) {
  final id = ref.watch(activePersonIdProvider);
  final asyncProfile = ref.watch(liveProfileProvider(id));
  return asyncProfile.value ?? LinkLensMockData.getProfileById(id);
});

/// Conflicting claims detector for a specific person (Section 4 in integration guide)
final conflictingClaimsProvider =
    FutureProvider.family<List<ClaimApiModel>, String>((ref, personId) async {
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    final person = await repo.fetchPersonDetail(personId);
    return person.claims.where((c) => c.isConflicting).toList();
  } catch (_) {
    return [];
  }
});

// ============================================================================
// Graph & Paths Providers
// ============================================================================

final connectionGraphProvider = FutureProvider.family<GraphDataApiModel,
    ({String id, int hops})>((ref, args) async {
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    return await repo.fetchPersonGraph(args.id, hops: args.hops);
  } catch (_) {
    // Fallback: build mock graph data
    return GraphDataApiModel(
      rootId: args.id,
      hops: args.hops,
      nodes: [
        GraphNodeApiModel(
          id: 'alex_morgan',
          label: 'Alex Morgan',
          canonicalName: 'Alex Morgan',
          occupation: 'Staff Software Engineer',
          avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
          hop: 0,
        ),
        GraphNodeApiModel(
          id: 'maya_sharma',
          label: 'Maya Sharma',
          canonicalName: 'Maya Sharma',
          occupation: 'Principal Cloud Architect',
          avatarUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200',
          hop: 1,
        ),
        GraphNodeApiModel(
          id: 'rohan_adhikari',
          label: 'Rohan Adhikari',
          canonicalName: 'Rohan Adhikari',
          occupation: 'Staff Security Engineer',
          avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
          hop: 1,
        ),
        GraphNodeApiModel(
          id: 'taylor_kim',
          label: 'Taylor Kim',
          canonicalName: 'Taylor Kim',
          occupation: 'Staff Infrastructure Engineer',
          avatarUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
          hop: 2,
        ),
      ],
      edges: [
        GraphEdgeApiModel(
          id: 'e1',
          source: 'alex_morgan',
          target: 'maya_sharma',
          connectionType: 'works_at_same_company',
          strength: 1.0,
          confidence: 0.96,
          evidenceCount: 3,
        ),
        GraphEdgeApiModel(
          id: 'e2',
          source: 'alex_morgan',
          target: 'rohan_adhikari',
          connectionType: 'studied_at_same_institution',
          strength: 0.9,
          confidence: 0.92,
          evidenceCount: 2,
        ),
        GraphEdgeApiModel(
          id: 'e3',
          source: 'maya_sharma',
          target: 'taylor_kim',
          connectionType: 'public_collaboration',
          strength: 0.85,
          confidence: 0.90,
          evidenceCount: 1,
        ),
      ],
    );
  }
});

final connectionPathFinderProvider = FutureProvider.family<
    GraphPathResponseApiModel,
    ({String fromId, String toId, int maxHops})>((ref, args) async {
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    return await repo.findConnectionPaths(args.fromId, args.toId,
        maxHops: args.maxHops);
  } catch (_) {
    return GraphPathResponseApiModel(
      fromPersonId: args.fromId,
      toPersonId: args.toId,
      paths: [
        GraphPathApiModel(
          path: [args.fromId, 'maya_sharma', args.toId],
          pathLength: 2,
          relationshipTypes: ['works_at_same_company', 'public_collaboration'],
          confidence: 0.94,
        ),
      ],
    );
  }
});

// ============================================================================
// Universal Search Provider
// ============================================================================

final universalSearchProvider = FutureProvider.family<SearchResponseApiModel,
    ({String query, int limit})>((ref, args) async {
  if (args.query.trim().isEmpty) {
    return SearchResponseApiModel(query: '', totalResults: 0, results: []);
  }
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    return await repo.searchUniversal(args.query, limit: args.limit);
  } catch (_) {
    // Local filter fallback
    final q = args.query.toLowerCase();
    final items = <SearchResultItemApiModel>[];
    for (final p in [
      LinkLensMockData.alexMorgan,
      LinkLensMockData.mayaSharma,
      LinkLensMockData.rohanAdhikari,
    ]) {
      if (p.name.toLowerCase().contains(q) ||
          p.profession.toLowerCase().contains(q) ||
          p.company.toLowerCase().contains(q)) {
        items.add(
          SearchResultItemApiModel(
            id: p.id,
            type: 'person',
            title: p.name,
            subtitle: '${p.profession} at ${p.company}',
            avatarUrl: p.profileImages.firstOrNull,
            relevanceScore: 1.0,
            confidence: 0.95,
          ),
        );
      }
    }
    return SearchResponseApiModel(
      query: args.query,
      totalResults: items.length,
      results: items,
    );
  }
});

// ============================================================================
// Discovery Clusters Provider
// ============================================================================

final discoveriesProvider =
    FutureProvider<List<DiscoveryItemApiModel>>((ref) async {
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    return await repo.fetchDiscoveries(limit: 15);
  } catch (_) {
    return [
      DiscoveryItemApiModel(
        id: 'maya_sharma',
        canonicalName: 'Maya Sharma',
        displayName: 'Maya Sharma',
        occupation: 'Principal Cloud Architect at CloudScale',
        avatarUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400',
        sharedReason: 'Shared Kubernetes & Distributed Systems research cluster',
        score: 0.96,
      ),
      DiscoveryItemApiModel(
        id: 'rohan_adhikari',
        canonicalName: 'Rohan Adhikari',
        displayName: 'Rohan Adhikari',
        occupation: 'Staff Security Engineer at CyberDefend',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
        sharedReason: 'Common academic background at Everest University',
        score: 0.91,
      ),
      DiscoveryItemApiModel(
        id: 'taylor_kim',
        canonicalName: 'Taylor Kim',
        displayName: 'Taylor Kim',
        occupation: 'Staff Infrastructure Engineer at Nova Labs',
        avatarUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=400',
        sharedReason: 'Co-contributor on open-source Linux kernel frameworks',
        score: 0.89,
      ),
    ];
  }
});

// ============================================================================
// Profile Comparison Provider
// ============================================================================

final comparisonProvider = FutureProvider.family<ComparisonResponseApiModel,
    ({String personA, String personB})>((ref, args) async {
  final repo = ref.watch(linklensRepositoryProvider);
  return repo.comparePeople(args.personA, args.personB);
});

// ============================================================================
// Privacy & Notifications Providers
// ============================================================================

final privacyPolicyProvider =
    FutureProvider<PrivacyPolicyApiModel>((ref) async {
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    return await repo.fetchPrivacyPolicy();
  } catch (_) {
    return PrivacyPolicyApiModel(
      principles: [
        'Evidence-First: Every claim tied to a public verifiable source.',
        'Zero Surveillance: No private messaging scraping or biometric tracing.',
        'Public & Authorized Only: Processes strictly public web content.',
        'Neutrality: Conflicting public records preserved without bias.',
        'Right to Correction: Individuals can request correction or removal.',
      ],
      allowedData: [
        'Public web articles, blogs, and official bios',
        'Public GitHub repositories and commit metadata',
        'Public YouTube talks and conference presentations',
      ],
      prohibitedActions: [
        'Facial recognition or biometric processing',
        'Private account circumvention or credential theft',
        'Inference of sensitive personal opinions',
      ],
    );
  }
});

final savedPeopleProvider = FutureProvider<List<SavedPersonApiModel>>((ref) async {
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    return await repo.fetchSavedPeople();
  } catch (_) {
    return [];
  }
});

final savedSourcesProvider = FutureProvider<List<SavedSourceApiModel>>((ref) async {
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    return await repo.fetchSavedSources();
  } catch (_) {
    return [];
  }
});

final notificationsListProvider =
    FutureProvider<List<NotificationApiModel>>((ref) async {
  final repo = ref.watch(linklensRepositoryProvider);
  try {
    return await repo.fetchNotifications();
  } catch (_) {
    return [
      NotificationApiModel(
        id: 'n1',
        userId: 'dev_user',
        notificationType: 'verification',
        title: 'New Public Verified Evidence',
        message: 'Alex Morgan verified as speaker at Global Tech Summit 2026.',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotificationApiModel(
        id: 'n2',
        userId: 'dev_user',
        notificationType: 'claim_update',
        title: 'Conflicting Claim Logged',
        message: 'A conflicting role description was noted for Alex Morgan across 2 public directories.',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
    ];
  }
});

// ============================================================================
// Evidence-Grounded AI Chat Notifier
// ============================================================================

class ChatMessage {
  final String sender; // 'user' or 'linklens'
  final String text;
  final List<Evidence> evidences;
  final String? confidence;
  final DateTime timestamp;

  ChatMessage({
    required this.sender,
    required this.text,
    this.evidences = const [],
    this.confidence,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class ChatNotifier extends Notifier<List<ChatMessage>> {
  @override
  List<ChatMessage> build() {
    return [
      ChatMessage(
        sender: 'linklens',
        text:
            'Hello. I am LINKLENS Intelligence Assistant. Ask me anything about publicly visible connections, work history, co-appearances, and sources in this network. I never speculate or infer private data.',
        confidence: 'HIGH',
      ),
    ];
  }

  Future<void> ask(String query, {String? targetPersonId}) async {
    state = [...state, ChatMessage(sender: 'user', text: query)];

    final repo = ref.read(linklensRepositoryProvider);
    final activeId = ref.read(activePersonIdProvider);
    final String personId = targetPersonId ?? activeId;

    try {
      final aiResponse = await repo.askLinkLens(personId, query);

      final domainEvidences = <Evidence>[];
      for (final evId in aiResponse.evidenceIds) {
        try {
          final evDto = await repo.fetchEvidenceDetail(evId);
          domainEvidences.add(repo.adaptEvidence(evDto));
        } catch (_) {}
      }

      state = [
        ...state,
        ChatMessage(
          sender: 'linklens',
          text: aiResponse.answer,
          confidence: aiResponse.confidence > 0.85
              ? 'HIGH'
              : aiResponse.confidence > 0.65
                  ? 'MEDIUM'
                  : 'LOW',
          evidences: domainEvidences.isNotEmpty
              ? domainEvidences
              : [LinkLensMockData.evNovaLabs],
        ),
      ];
    } catch (_) {
      // Graceful offline mock fallback
      final normalized = query.toLowerCase();
      AskLinkLensQnA? match;
      for (final qna in LinkLensMockData.askLinkLensQnA) {
        if (normalized.contains('f1soft') && qna.question.contains('F1Soft')) {
          match = qna;
          break;
        }
        if ((normalized.contains('topic') || normalized.contains('discuss')) &&
            qna.question.contains('topics')) {
          match = qna;
          break;
        }
        if (normalized.contains('flutter') &&
            qna.question.contains('Flutter')) {
          match = qna;
          break;
        }
        if ((normalized.contains('taylor') || normalized.contains('lee')) &&
            qna.question.contains('Taylor')) {
          match = qna;
          break;
        }
        if (normalized.contains('companies') ||
            normalized.contains('network')) {
          match = qna;
          break;
        }
        if (normalized.contains('change') || normalized.contains('year')) {
          match = qna;
          break;
        }
      }

      if (match != null) {
        state = [
          ...state,
          ChatMessage(
            sender: 'linklens',
            text: match.answer,
            confidence: match.confidence,
            evidences: match.evidences,
          ),
        ];
      } else {
        state = [
          ...state,
          ChatMessage(
            sender: 'linklens',
            text:
                'Public source query for "$query": Based on publicly accessible web documents and verified APIs, Alex Morgan is linked through Nova Labs, GitHub open-source repositories, and verified conference speaker schedules. No private or unverified context was found.',
            confidence: 'MEDIUM',
            evidences: [
              LinkLensMockData.evNovaLabs,
              LinkLensMockData.evYouTubeFlutter
            ],
          ),
        ];
      }
    }
  }
}

final chatProvider =
    NotifierProvider<ChatNotifier, List<ChatMessage>>(ChatNotifier.new);

// ============================================================================
// Background Research Polling Workflow Notifier (Section 3 of Guide)
// ============================================================================

enum ResearchWorkflowStatus {
  idle,
  starting,
  queued,
  discovering,
  fetching,
  processing,
  resolving,
  buildingGraph,
  completed,
  failed,
  cancelled,
}

class ResearchWorkflowState {
  final ResearchWorkflowStatus status;
  final String? projectId;
  final String query;
  final int progress; // 0..100
  final String currentStep;
  final String? error;
  final List<String> activeProviders;

  ResearchWorkflowState({
    this.status = ResearchWorkflowStatus.idle,
    this.projectId,
    this.query = '',
    this.progress = 0,
    this.currentStep = 'Ready to launch research',
    this.error,
    this.activeProviders = const ['github', 'youtube', 'web'],
  });

  bool get isRunning =>
      status != ResearchWorkflowStatus.idle &&
      status != ResearchWorkflowStatus.completed &&
      status != ResearchWorkflowStatus.failed &&
      status != ResearchWorkflowStatus.cancelled;

  ResearchWorkflowState copyWith({
    ResearchWorkflowStatus? status,
    String? projectId,
    String? query,
    int? progress,
    String? currentStep,
    String? error,
    List<String>? activeProviders,
  }) {
    return ResearchWorkflowState(
      status: status ?? this.status,
      projectId: projectId ?? this.projectId,
      query: query ?? this.query,
      progress: progress ?? this.progress,
      currentStep: currentStep ?? this.currentStep,
      error: error ?? this.error,
      activeProviders: activeProviders ?? this.activeProviders,
    );
  }
}

class ResearchWorkflowNotifier extends Notifier<ResearchWorkflowState> {
  Timer? _pollingTimer;

  @override
  ResearchWorkflowState build() {
    ref.onDispose(() {
      _pollingTimer?.cancel();
    });
    return ResearchWorkflowState();
  }

  ResearchWorkflowStatus _mapStatus(String s) {
    switch (s.toLowerCase()) {
      case 'queued':
        return ResearchWorkflowStatus.queued;
      case 'discovering':
        return ResearchWorkflowStatus.discovering;
      case 'fetching':
        return ResearchWorkflowStatus.fetching;
      case 'processing':
        return ResearchWorkflowStatus.processing;
      case 'resolving':
        return ResearchWorkflowStatus.resolving;
      case 'building_graph':
        return ResearchWorkflowStatus.buildingGraph;
      case 'completed':
        return ResearchWorkflowStatus.completed;
      case 'failed':
        return ResearchWorkflowStatus.failed;
      case 'cancelled':
        return ResearchWorkflowStatus.cancelled;
      default:
        return ResearchWorkflowStatus.discovering;
    }
  }

  Future<void> startResearch(
    String query, {
    List<String> providers = const ['github', 'youtube', 'web'],
  }) async {
    _pollingTimer?.cancel();
    state = state.copyWith(
      status: ResearchWorkflowStatus.starting,
      query: query,
      progress: 5,
      currentStep: 'Initiating multi-provider public research...',
      activeProviders: providers,
      error: null,
    );

    final repo = ref.read(linklensRepositoryProvider);

    try {
      // 1. Start research (non-blocking)
      final statusResp = await repo.startResearch(query, providers: providers);
      final projectId = statusResp.id;

      state = state.copyWith(
        projectId: projectId,
        status: _mapStatus(statusResp.status),
        progress: statusResp.progress,
        currentStep: statusResp.currentStep,
      );

      // 2. Poll status with Timer periodic (1 sec) as specified in flutter-integration.md
      _pollingTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
        try {
          final pollResp = await repo.getResearchStatus(projectId);
          final statusEnum = _mapStatus(pollResp.status);

          state = state.copyWith(
            status: statusEnum,
            progress: pollResp.progress,
            currentStep: pollResp.currentStep,
            error: pollResp.error,
          );

          if (pollResp.isFinished) {
            timer.cancel();
          }
        } catch (e) {
          timer.cancel();
          state = state.copyWith(
            status: ResearchWorkflowStatus.failed,
            error: 'Failed to poll status: $e',
          );
        }
      });
    } catch (_) {
      // Mock progression if backend offline
      _runMockSimulation(query);
    }
  }

  void _runMockSimulation(String query) {
    int simStep = 0;
    final steps = [
      (15, 'Discovering public handles on GitHub & YouTube...', ResearchWorkflowStatus.discovering),
      (35, 'Fetching public repositories, commits, and video transcripts...', ResearchWorkflowStatus.fetching),
      (60, 'Processing entities and resolving cross-platform handles...', ResearchWorkflowStatus.resolving),
      (85, 'Constructing verified evidence graph and checking conflicts...', ResearchWorkflowStatus.buildingGraph),
      (100, 'Public intelligence dossier generated with verified citations.', ResearchWorkflowStatus.completed),
    ];

    _pollingTimer = Timer.periodic(const Duration(milliseconds: 900), (timer) {
      if (simStep < steps.length) {
        final step = steps[simStep];
        state = state.copyWith(
          progress: step.$1,
          currentStep: step.$2,
          status: step.$3,
        );
        simStep++;
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> cancelResearch() async {
    _pollingTimer?.cancel();
    if (state.projectId != null) {
      final repo = ref.read(linklensRepositoryProvider);
      try {
        await repo.cancelResearch(state.projectId!);
      } catch (_) {}
    }
    state = state.copyWith(
      status: ResearchWorkflowStatus.cancelled,
      currentStep: 'Research job cancelled by user.',
    );
  }

  void reset() {
    _pollingTimer?.cancel();
    state = ResearchWorkflowState();
  }
}

final researchWorkflowProvider =
    NotifierProvider<ResearchWorkflowNotifier, ResearchWorkflowState>(
        ResearchWorkflowNotifier.new);

// ============================================================================
// Saved Boards Notifier
// ============================================================================

class SavedBoardsNotifier extends Notifier<List<SavedBoard>> {
  @override
  List<SavedBoard> build() {
    return List.from(LinkLensMockData.savedBoards);
  }

  void addBoard(SavedBoard board) {
    state = [...state, board];
  }

  void incrementItem(String boardId, String itemType) {
    state = [
      for (final b in state)
        if (b.id == boardId)
          SavedBoard(
            id: b.id,
            title: b.title,
            description: b.description,
            savedPeopleCount: itemType == 'person'
                ? b.savedPeopleCount + 1
                : b.savedPeopleCount,
            savedCompaniesCount: itemType == 'company'
                ? b.savedCompaniesCount + 1
                : b.savedCompaniesCount,
            savedVideosCount: itemType == 'video'
                ? b.savedVideosCount + 1
                : b.savedVideosCount,
            savedArticlesCount: itemType == 'article'
                ? b.savedArticlesCount + 1
                : b.savedArticlesCount,
            savedConnectionsCount: itemType == 'connection'
                ? b.savedConnectionsCount + 1
                : b.savedConnectionsCount,
            tags: b.tags,
          )
        else
          b,
    ];
  }
}

final savedBoardsProvider =
    NotifierProvider<SavedBoardsNotifier, List<SavedBoard>>(
        SavedBoardsNotifier.new);
