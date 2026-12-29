import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:connectiq/presentation/app/app.dart';
import 'package:connectiq/presentation/screens/profile/person_profile_screen.dart';
import 'package:connectiq/presentation/screens/path_finder/connection_path_finder_screen.dart';
import 'package:connectiq/presentation/screens/research/research_workspace_screen.dart';
import 'package:connectiq/presentation/screens/notifications/notification_center_screen.dart';
import 'package:connectiq/presentation/common/ask_linklens_modal.dart';

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _MockHttpClient();
  }
}

class _MockHttpClient implements HttpClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpClientRequest();
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => _MockHttpClientRequest();
}

class _MockHttpClientRequest implements HttpClientRequest {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  final HttpHeaders headers = _MockHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockHttpClientResponse();
}

class _MockHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MockHttpClientResponse extends Stream<List<int>> implements HttpClientResponse {
  static final List<int> _kTransparentImage = [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  int get statusCode => 200;
  @override
  int get contentLength => _kTransparentImage.length;
  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;
  @override
  HttpHeaders get headers => _MockHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_kTransparentImage]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _TestHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = null;
  });

  testWidgets('LinkLensApp mounts and displays brand tagline and search bar', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: LinkLensApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify brand title, headline, engines and profile cards from screenshot
    expect(find.text('LinkLens'), findsWidgets);
    expect(find.text('AUTHORIZED EXPLORER'), findsWidgets);
    expect(find.text('Who do you want to\nunderstand?'), findsOneWidget);
    expect(find.text('Privacy First Guarantee'), findsOneWidget);
    expect(find.text('Intelligence Engines'), findsOneWidget);
    expect(find.text('Analyze Profile'), findsOneWidget);
    expect(find.text('Find Connections'), findsOneWidget);
    expect(find.text('Recently Analyzed'), findsOneWidget);
    expect(find.text('Maya Sharma'), findsOneWidget);
    expect(find.text('Rohan Adhikari'), findsOneWidget);
  });

  testWidgets('PersonProfileScreen renders simple Facebook-style profile with interests, hobbies, likes and dislikes', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: PersonProfileScreen(id: 'maya_sharma'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Facebook-style profile header and Intro/Preferences sections
    expect(find.text('Maya Sharma'), findsWidgets);
    expect(find.text('LinkLens'), findsWidgets);
    expect(find.text('Public Profile'), findsOneWidget);
    expect(find.text('Intro'), findsOneWidget);
    expect(find.text('Interests'), findsWidgets);
    expect(find.text('Hobbies'), findsOneWidget);
    expect(find.text('Likes'), findsOneWidget);
    expect(find.text('Dislikes'), findsOneWidget);
    expect(find.text('High-Altitude Trekking'), findsOneWidget);
    expect(find.text('Pour-Over Coffee'), findsOneWidget);
    expect(find.text('Traffic Jams'), findsOneWidget);

    // Tap on Timeline Tab
    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    expect(find.text('Timeline'), findsWidgets);

    // Tap on Sources Tab
    await tester.tap(find.text('Sources'));
    await tester.pumpAndSettle();
    expect(find.text('Connected Sources'), findsOneWidget);
  });

  testWidgets('ConnectionPathFinderScreen renders multi-hop route and provenance citations', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ConnectionPathFinderScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PUBLIC CONNECTION PATH FINDER'), findsOneWidget);
    expect(find.text('ORIGIN ENTITY'), findsOneWidget);
    expect(find.text('TARGET ENTITY'), findsOneWidget);
    expect(find.text('2 HOPS DISCOVERED'), findsOneWidget);
    expect(find.text('Supporting Provenance & Evidence Citations'), findsOneWidget);
  });

  testWidgets('ResearchWorkspaceScreen renders canvas metrics, filter chips, and node inspector', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ResearchWorkspaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('RESEARCH WORKSPACE'), findsOneWidget);
    expect(find.text('PEOPLE'), findsOneWidget);
    expect(find.text('COMPANIES'), findsOneWidget);
    expect(find.text('NODE INSPECTOR'), findsOneWidget);
    expect(find.text('RESEARCH NOTES & CITATIONS'), findsOneWidget);
  });

  testWidgets('NotificationCenterScreen renders public notifications and allows marking all as read', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: NotificationCenterScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PUBLIC ACTIVITY NOTIFICATIONS'), findsOneWidget);
    expect(find.text('Mark all as read'), findsOneWidget);
    expect(find.text('Alex Morgan published a new YouTube tutorial'), findsOneWidget);

    await tester.tap(find.text('Mark all as read'));
    await tester.pumpAndSettle();
    expect(find.text('All public activity alerts marked as read.'), findsOneWidget);
  });

  testWidgets('AskLinkLensModal displays AI research prompt and grounded Q&A with evidence citations', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => AskLinkLensModal.show(context),
                child: const Text('Open Modal'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Modal'));
    await tester.pumpAndSettle();

    expect(find.text('Ask LINKLENS'), findsWidgets);
    expect(find.textContaining('I am LINKLENS Intelligence Assistant'), findsOneWidget);
    expect(find.text('What public information connects Alex to F1Soft?'), findsOneWidget);
  });
}
