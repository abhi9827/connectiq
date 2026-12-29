import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../app/linklens_providers.dart';
import '../../common/ask_linklens_modal.dart';
import '../../common/evidence_drawer.dart';

class LinkLensScaffoldShell extends ConsumerWidget {
  final Widget child;

  const LinkLensScaffoldShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1024;
    final isEvidenceOpen = ref.watch(isEvidenceDrawerOpenProvider);
    final activeEvidence = ref.watch(activeEvidenceProvider);
    final currentPath = GoRouterState.of(context).uri.toString();

    if (!isDesktop) {
      // Mobile / Tablet Layout
      return Scaffold(
        backgroundColor: AppTheme.obsidianBg,
        appBar: AppBar(
          backgroundColor: AppTheme.darkCanvas,
          elevation: 0,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryNeon, AppTheme.secondaryNeon],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.hub_rounded, size: 16, color: Colors.white),
              ),
              const SizedBox(width: 8),
              const Text(
                'LINKLENS',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: AppTheme.textHighEmphasis,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.auto_awesome, color: AppTheme.primaryNeon, size: 20),
              tooltip: 'Ask LINKLENS AI',
              onPressed: () => AskLinkLensModal.show(context),
            ),
            IconButton(
              icon: const Badge(
                label: Text('4'),
                backgroundColor: AppTheme.primaryNeon,
                child: Icon(Icons.notifications_outlined, size: 20),
              ),
              tooltip: 'Public Notifications',
              onPressed: () => context.push('/notifications'),
            ),
            IconButton(
              icon: const Icon(Icons.shield_outlined, size: 20),
              tooltip: 'Privacy Center',
              onPressed: () => context.push('/privacy'),
            ),
          ],
        ),
        body: Stack(
          children: [
            child,
            if (isEvidenceOpen && activeEvidence != null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: MediaQuery.of(context).size.height * 0.7,
                child: EvidenceDrawer(
                  onClose: () => ref.read(isEvidenceDrawerOpenProvider.notifier).state = false,
                ),
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: AppTheme.darkCanvas,
          indicatorColor: AppTheme.primaryNeon.withValues(alpha: 0.25),
          selectedIndex: _getMobileNavIndex(currentPath),
          onDestinationSelected: (idx) {
            switch (idx) {
              case 0:
                context.go('/home');
                break;
              case 1:
                context.go('/search');
                break;
              case 2:
                context.go('/graph');
                break;
              case 3:
                context.go('/path-finder');
                break;
              case 4:
                context.go('/profile/alex_morgan');
                break;
            }
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AppTheme.primaryNeon), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.search), selectedIcon: Icon(Icons.search, color: AppTheme.primaryNeon), label: 'Search'),
            NavigationDestination(icon: Icon(Icons.hub_outlined), selectedIcon: Icon(Icons.hub, color: AppTheme.primaryNeon), label: 'Graph'),
            NavigationDestination(icon: Icon(Icons.alt_route_rounded), selectedIcon: Icon(Icons.alt_route, color: AppTheme.primaryNeon), label: 'Path'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: AppTheme.primaryNeon), label: 'Profile'),
          ],
        ),
      );
    }

    // Desktop Professional Research Layout
    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      body: Row(
        children: [
          // Left Navigation Sidebar
          Container(
            width: 250,
            decoration: const BoxDecoration(
              color: AppTheme.darkCanvas,
              border: Border(right: BorderSide(color: AppTheme.darkCardBorder, width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Brand Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.primaryNeon, AppTheme.secondaryNeon],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.hub_rounded, size: 20, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LINKLENS',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.0,
                                color: AppTheme.textHighEmphasis,
                              ),
                            ),
                            Text(
                              'Public Intelligence',
                              style: TextStyle(fontSize: 10, color: AppTheme.textLowEmphasis),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),

                // Main Nav Items
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    children: [
                      _buildSidebarItem(context, Icons.home_outlined, 'Home', '/home', currentPath),
                      _buildSidebarItem(context, Icons.search, 'Universal Search', '/search', currentPath),
                      _buildSidebarItem(context, Icons.person_outline, 'Person Profile', '/profile/alex_morgan', currentPath),
                      _buildSidebarItem(context, Icons.hub_outlined, 'Connection Graph', '/graph', currentPath),
                      _buildSidebarItem(context, Icons.alt_route_rounded, 'Path Finder', '/path-finder', currentPath),
                      _buildSidebarItem(context, Icons.workspaces_outlined, 'Discovery Clusters', '/clusters', currentPath),
                      _buildSidebarItem(context, Icons.compare_arrows_rounded, 'Compare People', '/compare', currentPath),
                      _buildSidebarItem(context, Icons.travel_explore_rounded, 'Social Analyzer', '/analyzer', currentPath),
                      _buildSidebarItem(context, Icons.dashboard_customize_outlined, 'Research Workspace', '/research', currentPath),

                      _buildSidebarItem(context, Icons.bookmarks_outlined, 'Saved Research', '/saved', currentPath),
                      const SizedBox(height: 14),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: Text(
                          'INTELLIGENCE & TRUST',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textLowEmphasis, letterSpacing: 0.8),
                        ),
                      ),
                      _buildSidebarItem(
                        context,
                        Icons.notifications_outlined,
                        'Notifications',
                        '/notifications',
                        currentPath,
                        badgeCount: 4,
                      ),
                      _buildSidebarItem(context, Icons.shield_outlined, 'Privacy Center', '/privacy', currentPath),
                    ],
                  ),
                ),

                // Ask LINKLENS Button at Bottom of Sidebar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryNeon,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.auto_awesome, size: 16),
                    label: const Text('Ask LINKLENS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    onPressed: () => AskLinkLensModal.show(context),
                  ),
                ),
              ],
            ),
          ),

          // Central Workspace with Top Header
          Expanded(
            child: Column(
              children: [
                // Top Global Bar (Desktop)
                Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: const BoxDecoration(
                    color: AppTheme.darkCanvas,
                    border: Border(bottom: BorderSide(color: AppTheme.darkCardBorder)),
                  ),
                  child: Row(
                    children: [
                      // Quick Search Trigger
                      InkWell(
                        onTap: () => context.go('/search'),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 300,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppTheme.darkCard,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.darkCardBorder),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.search, size: 16, color: AppTheme.textLowEmphasis),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Search a person, company, topic or connection...',
                                  style: TextStyle(fontSize: 12, color: AppTheme.textLowEmphasis),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Top Quick Action Shortcuts
                      IconButton(
                        icon: const Badge(
                          label: Text('4'),
                          backgroundColor: AppTheme.primaryNeon,
                          child: Icon(Icons.notifications_outlined, size: 20),
                        ),
                        tooltip: 'Public Activity Notifications',
                        onPressed: () => context.go('/notifications'),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.shield_outlined, size: 20),
                        tooltip: 'Privacy Center & Transparency',
                        onPressed: () => context.go('/privacy'),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.darkCard,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.primaryNeon),
                        ),
                        child: const Icon(Icons.person, size: 18, color: AppTheme.primaryNeon),
                      ),
                    ],
                  ),
                ),
                // Main View Content
                Expanded(child: child),
              ],
            ),
          ),

          // Right Contextual Evidence Drawer (Collapsible)
          if (isEvidenceOpen || activeEvidence != null)
            EvidenceDrawer(
              onClose: () {
                ref.read(isEvidenceDrawerOpenProvider.notifier).state = false;
                ref.read(activeEvidenceProvider.notifier).state = null;
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
    BuildContext context,
    IconData icon,
    String label,
    String route,
    String currentPath, {
    int? badgeCount,
  }) {
    final isSelected = currentPath.startsWith(route);

    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: isSelected ? AppTheme.primaryNeon.withValues(alpha: 0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => context.go(route),
          borderRadius: BorderRadius.circular(10),
          hoverColor: AppTheme.darkCardHover,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              children: [
                Icon(icon, size: 18, color: isSelected ? AppTheme.primaryNeon : AppTheme.textMediumEmphasis),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? AppTheme.textHighEmphasis : AppTheme.textMediumEmphasis,
                    ),
                  ),
                ),
                if (badgeCount != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryNeon,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badgeCount.toString(),
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _getMobileNavIndex(String path) {
    if (path.contains('/search')) return 1;
    if (path.contains('/graph')) return 2;
    if (path.contains('/path-finder')) return 3;
    if (path.contains('/profile')) return 4;
    return 0;
  }
}
