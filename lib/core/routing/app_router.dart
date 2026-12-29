import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/analyzer/social_connection_analyzer_screen.dart';
import '../../presentation/screens/clusters/discovery_clusters_screen.dart';
import '../../presentation/screens/compare/compare_people_screen.dart';

import '../../presentation/screens/graph/full_graph_screen.dart';
import '../../presentation/screens/home/linklens_home_screen.dart';
import '../../presentation/screens/notifications/notification_center_screen.dart';
import '../../presentation/screens/path_finder/connection_path_finder_screen.dart';
import '../../presentation/screens/privacy/privacy_center_screen.dart';
import '../../presentation/screens/profile/person_profile_screen.dart';
import '../../presentation/screens/research/research_workspace_screen.dart';
import '../../presentation/screens/saved/saved_research_board_screen.dart';
import '../../presentation/screens/search/universal_search_screen.dart';
import '../../presentation/screens/shell/linklens_scaffold_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      ShellRoute(
        builder: (context, state, child) => LinkLensScaffoldShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const LinkLensHomeScreen(),
          ),
          GoRoute(
            path: '/search',
            builder: (context, state) => const UniversalSearchScreen(),
          ),
          GoRoute(
            path: '/profile/:id',
            builder: (context, state) {
              final id = state.pathParameters['id'] ?? 'alex_morgan';
              return PersonProfileScreen(id: id);
            },
          ),
          GoRoute(
            path: '/graph',
            builder: (context, state) => const FullGraphScreen(),
          ),
          GoRoute(
            path: '/path-finder',
            builder: (context, state) => const ConnectionPathFinderScreen(),
          ),
          GoRoute(
            path: '/compare',
            builder: (context, state) => const ComparePeopleScreen(),
          ),
          GoRoute(
            path: '/analyzer',
            builder: (context, state) => const SocialConnectionAnalyzerScreen(),
          ),
          GoRoute(
            path: '/clusters',

            builder: (context, state) => const DiscoveryClustersScreen(),
          ),
          GoRoute(
            path: '/research',
            builder: (context, state) => const ResearchWorkspaceScreen(),
          ),
          GoRoute(
            path: '/saved',
            builder: (context, state) => const SavedResearchBoardScreen(),
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationCenterScreen(),
          ),
          GoRoute(
            path: '/privacy',
            builder: (context, state) => const PrivacyCenterScreen(),
          ),
        ],
      ),
    ],
  );
});
