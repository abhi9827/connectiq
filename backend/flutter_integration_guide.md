# LINKLENS Flutter Integration Guide

This guide details how to integrate your Flutter frontend with the LINKLENS FastAPI backend.

---

## 1. Architecture Overview

```
Flutter Mobile App (Dio + Supabase Auth)
       ↓ (Bearer JWT Token)
FastAPI Backend (Port 8000)
       ↓
PostgreSQL / Supabase (Evidence Graph, Recursive CTEs, RLS)
```

---

## 2. API Response Envelope

All API endpoints return standard envelopes:

### Success Format:
```json
{
  "data": { ... },
  "meta": {
    "request_id": "a98402db-a1e1-456c-ba31-e0c1f5440d99",
    "timestamp": "2026-09-27T16:21:00.000Z"
  }
}
```

### Paginated Format:
```json
{
  "items": [ ... ],
  "page": 1,
  "page_size": 20,
  "total": 100,
  "has_next": true,
  "meta": {
    "request_id": "a98402db-a1e1-456c-ba31-e0c1f5440d99",
    "timestamp": "2026-09-27T16:21:00.000Z"
  }
}
```

### Error Format:
```json
{
  "error": {
    "code": "PERSON_NOT_FOUND",
    "message": "Person with identifier '123' was not found.",
    "details": { "entity": "Person", "id": "123" }
  },
  "meta": {
    "request_id": "a98402db-a1e1-456c-ba31-e0c1f5440d99"
  }
}
```

---

## 3. Dio HTTP Client Setup in Flutter

```dart
import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LinkLensApiClient {
  static const String baseUrl = 'http://localhost:8000/api/v1';
  final Dio dio;

  LinkLensApiClient()
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Attach Supabase Auth Bearer Token if available
          final session = Supabase.instance.client.auth.currentSession;
          if (session?.accessToken != null) {
            options.headers['Authorization'] = 'Bearer ${session!.accessToken}';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          // Centralized error handling
          if (error.response?.data != null && error.response?.data['error'] != null) {
            final errCode = error.response?.data['error']['code'];
            final errMsg = error.response?.data['error']['message'];
            print('LinkLens API Error: [$errCode] $errMsg');
          }
          return handler.next(error);
        },
      ),
    );
  }
}
```

---

## 4. Flutter Dart Models (Freezed & json_serializable Compatible)

### Person & External Accounts
```dart
class PersonModel {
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
  final List<ExternalAccountModel> externalAccounts;

  PersonModel({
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
    this.externalAccounts = const [],
  });

  factory PersonModel.fromJson(Map<String, dynamic> json) {
    return PersonModel(
      id: json['id'] as String,
      canonicalName: json['canonical_name'] as String,
      displayName: json['display_name'] as String,
      username: json['username'] as String?,
      bio: json['bio'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      location: json['location'] as String?,
      websiteUrl: json['website_url'] as String?,
      occupation: json['occupation'] as String?,
      educationSummary: json['education_summary'] as String?,
      externalAccounts: (json['external_accounts'] as List<dynamic>? ?? [])
          .map((e) => ExternalAccountModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ExternalAccountModel {
  final String id;
  final String provider;
  final String username;
  final String profileUrl;
  final bool isVerified;
  final double identityConfidence;

  ExternalAccountModel({
    required this.id,
    required this.provider,
    required this.username,
    required this.profileUrl,
    required this.isVerified,
    required this.identityConfidence,
  });

  factory ExternalAccountModel.fromJson(Map<String, dynamic> json) {
    return ExternalAccountModel(
      id: json['id'] as String,
      provider: json['provider'] as String,
      username: json['username'] as String,
      profileUrl: json['profile_url'] as String,
      isVerified: json['is_verified'] as bool? ?? false,
      identityConfidence: (json['identity_confidence'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
```

### Evidence & Sources
```dart
class SourceModel {
  final String id;
  final String provider;
  final String url;
  final String? title;
  final String? domain;
  final String freshness; // fresh, recent, stale, unknown

  SourceModel({
    required this.id,
    required this.provider,
    required this.url,
    this.title,
    this.domain,
    required this.freshness,
  });

  factory SourceModel.fromJson(Map<String, dynamic> json) {
    return SourceModel(
      id: json['id'] as String,
      provider: json['provider'] as String,
      url: json['url'] as String,
      title: json['title'] as String?,
      domain: json['domain'] as String?,
      freshness: json['freshness'] as String? ?? 'fresh',
    );
  }
}

class EvidenceModel {
  final String id;
  final String sourceId;
  final String evidenceType;
  final String? excerpt;
  final double confidence;
  final SourceModel? source;

  EvidenceModel({
    required this.id,
    required this.sourceId,
    required this.evidenceType,
    this.excerpt,
    required this.confidence,
    this.source,
  });

  factory EvidenceModel.fromJson(Map<String, dynamic> json) {
    return EvidenceModel(
      id: json['id'] as String,
      sourceId: json['source_id'] as String,
      evidenceType: json['evidence_type'] as String,
      excerpt: json['excerpt'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      source: json['source'] != null ? SourceModel.fromJson(json['source']) : null,
    );
  }
}
```

### Connection Graph (1, 2, 3 Hops)
```dart
class GraphDataModel {
  final String rootId;
  final int hops;
  final List<GraphNodeModel> nodes;
  final List<GraphEdgeModel> edges;

  GraphDataModel({
    required this.rootId,
    required this.hops,
    required this.nodes,
    required this.edges,
  });

  factory GraphDataModel.fromJson(Map<String, dynamic> json) {
    return GraphDataModel(
      rootId: json['root_id'] as String,
      hops: json['hops'] as int,
      nodes: (json['nodes'] as List<dynamic>? ?? [])
          .map((e) => GraphNodeModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      edges: (json['edges'] as List<dynamic>? ?? [])
          .map((e) => GraphEdgeModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class GraphNodeModel {
  final String id;
  final String label;
  final String canonicalName;
  final String? avatarUrl;
  final String? occupation;
  final int hop;

  GraphNodeModel({
    required this.id,
    required this.label,
    required this.canonicalName,
    this.avatarUrl,
    this.occupation,
    required this.hop,
  });

  factory GraphNodeModel.fromJson(Map<String, dynamic> json) {
    return GraphNodeModel(
      id: json['id'] as String,
      label: json['label'] as String,
      canonicalName: json['canonical_name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      occupation: json['occupation'] as String?,
      hop: json['hop'] as int? ?? 0,
    );
  }
}

class GraphEdgeModel {
  final String id;
  final String source;
  final String target;
  final String connectionType;
  final double strength;
  final double confidence;
  final int evidenceCount;

  GraphEdgeModel({
    required this.id,
    required this.source,
    required this.target,
    required this.connectionType,
    required this.strength,
    required this.confidence,
    required this.evidenceCount,
  });

  factory GraphEdgeModel.fromJson(Map<String, dynamic> json) {
    return GraphEdgeModel(
      id: json['id'] as String,
      source: json['source'] as String,
      target: json['target'] as String,
      connectionType: json['connection_type'] as String,
      strength: (json['strength'] as num?)?.toDouble() ?? 1.0,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.90,
      evidenceCount: json['evidence_count'] as int? ?? 0,
    );
  }
}
```

### Research Project Polling
```dart
class ResearchStatusModel {
  final String id;
  final String query;
  final String status; // queued, discovering, fetching, processing, resolving, building_graph, completed, failed
  final int progress; // 0 - 100
  final String currentStep;
  final String? error;

  ResearchStatusModel({
    required this.id,
    required this.query,
    required this.status,
    required this.progress,
    required this.currentStep,
    this.error,
  });

  factory ResearchStatusModel.fromJson(Map<String, dynamic> json) {
    return ResearchStatusModel(
      id: json['id'] as String,
      query: json['query'] as String,
      status: json['status'] as String,
      progress: json['progress'] as int,
      currentStep: json['current_step'] as String,
      error: json['error'] as String?,
    );
  }
}
```

---

## 5. Sample Backend Calls

### Universal Search:
```dart
Future<List<SearchResultItem>> search(String query) async {
  final response = await dio.get('/search', queryParameters: {'q': query});
  final results = response.data['data']['results'] as List<dynamic>;
  return results.map((r) => SearchResultItem.fromJson(r)).toList();
}
```

### Subgraph Traversal:
```dart
Future<GraphDataModel> getGraph(String personId, {int hops = 2}) async {
  final response = await dio.get('/people/$personId/graph', queryParameters: {'hops': hops});
  return GraphDataModel.fromJson(response.data['data']);
}
```

### Ask LinkLens (Evidence-Grounded AI):
```dart
Future<AIAnswerModel> askQuestion(String personId, String question) async {
  final response = await dio.post(
    '/ai/ask',
    data: {
      'person_id': personId,
      'question': question,
    },
  );
  return AIAnswerModel.fromJson(response.data['data']);
}
```
