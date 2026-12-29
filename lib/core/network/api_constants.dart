import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConstants {
  // Configurable base URL: Defaults to local FastAPI backend
  // For iOS Simulator & Desktop (macOS/Windows/Linux/Web): http://localhost:8000/api/v1
  // For Android Emulator: http://10.0.2.2:8000/api/v1
  static const String fallbackAndroidEmulatorUrl = 'http://10.0.2.2:8000/api/v1';

  static String get defaultBaseUrl {
    if (!kIsWeb && Platform.isAndroid) {
      return fallbackAndroidEmulatorUrl;
    }
    return 'http://localhost:8000/api/v1';
  }


  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 20);

  // Endpoints
  static const String health = '/health';
  static const String providerHealth = '/health/providers';
  
  // Auth
  static const String authMe = '/auth/me';

  // People & Profiles
  static const String people = '/people';
  static String personDetail(String id) => '/people/$id';
  static const String searchPeople = '/people/search';
  static String personCoverage(String id) => '/people/$id/coverage';
  static String personExplanation(String id) => '/people/$id/explanation';
  static String personConnections(String id) => '/people/$id/connections';
  static String personGraph(String id) => '/people/$id/graph';
  static String personPaths(String id, String targetId) => '/people/$id/paths/$targetId';
  static String personTimeline(String id) => '/people/$id/timeline';
  static String personInterests(String id) => '/people/$id/interests';
  static String personInterestEvolution(String id) => '/people/$id/interests/evolution';
  static String personContent(String id) => '/people/$id/content';
  static String personMedia(String id) => '/people/$id/media';

  // Universal Search
  static const String search = '/search';

  // Evidence & Sources
  static String evidenceDetail(String id) => '/evidence/$id';
  static String sourceDetail(String id) => '/sources/$id';

  // Evidence-grounded AI
  static const String aiAsk = '/ai/ask';
  static const String aiExplain = '/ai/explain';
  static const String aiSummarize = '/ai/summarize';

  // Research Workspace & Background Polling
  static const String research = '/research';
  static const String researchPerson = '/research/person';
  static String researchProject(String id) => '/research/$id';
  static String researchStatus(String id) => '/research/$id/status';
  static String researchCancel(String id) => '/research/$id/cancel';
  static String researchDiff(String id) => '/research/$id/diff';

  // Comparison & Common Ground
  static const String compare = '/compare';
  static String commonGround(String personA, String personB) =>
      '/people/$personA/common-ground/$personB';

  // Discovery
  static const String discovery = '/discovery';

  // Saved Collections
  static const String savedPeople = '/saved/people';
  static String savedPerson(String id) => '/saved/people/$id';
  static const String savedSources = '/saved/sources';
  static String savedSource(String id) => '/saved/sources/$id';

  // Notifications
  static const String notifications = '/notifications';
  static String markNotificationRead(String id) => '/notifications/$id/read';

  // Reports & Corrections
  static const String reports = '/reports';

  // Privacy
  static const String privacyPolicy = '/privacy';
  static const String privacyRequests = '/privacy/requests';
  static const String privacyRemoveRequest = '/privacy/remove-request';

  // Social Connection Analyzer
  static const String analyzeProfile = '/analyze/profile';
  static const String analyzeConnections = '/analyze/connections';
  static String analyzeJob(String id) => '/analyze/jobs/$id';
}

