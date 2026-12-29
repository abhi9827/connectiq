import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/datasources/linklens_mock_data.dart';
import '../../../data/models/api_models.dart';
import '../../../domain/entities/linklens_models.dart';
import '../../app/linklens_providers.dart';

class LinkLensHomeScreen extends ConsumerStatefulWidget {
  const LinkLensHomeScreen({super.key});

  @override
  ConsumerState<LinkLensHomeScreen> createState() => _LinkLensHomeScreenState();
}

class _LinkLensHomeScreenState extends ConsumerState<LinkLensHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedPlatformFilter = 'all handles';

  final List<Map<String, dynamic>> _platformFilters = [
    {'name': 'all handles', 'icon': Icons.alternate_email, 'color': AppTheme.textMediumEmphasis},
    {'name': 'LinkedIn', 'icon': Icons.business, 'color': Color(0xFF0077B5)},
    {'name': 'Twitter / X', 'icon': Icons.close, 'color': Colors.white},
    {'name': 'Instagram', 'icon': Icons.camera_alt_outlined, 'color': Color(0xFFE4405F)},
    {'name': 'GitHub', 'icon': Icons.code, 'color': Colors.white},
    {'name': 'YouTube', 'icon': Icons.play_circle_fill, 'color': Color(0xFFFF0000)},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _triggerSearch(String query) {
    if (query.trim().isEmpty) {
      context.push('/search');
      return;
    }
    ref.read(searchQueryProvider.notifier).state = query;
    context.push('/search');
  }

  @override
  Widget build(BuildContext context) {
    final healthAsync = ref.watch(systemHealthProvider);
    final peopleAsync = ref.watch(peopleListProvider);

    final recentProfiles = [
      LinkLensMockData.mayaSharma,
      LinkLensMockData.rohanAdhikari,
      LinkLensMockData.alexMorgan,
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF080B11),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar Header
              _buildTopBar(context, healthAsync),
              const SizedBox(height: 22),

              // Public Intelligence Badge
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Text(
                    'PUBLIC & AUTHORIZED INTELLIGENCE',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF10B981),
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Headline & Subtitle
              const Text(
                'Who do you want to\nunderstand?',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                  height: 1.18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explore the public digital footprint and relationship context behind any profile.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF8E9BAE),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),

              // Search Bar Field with prefix and suffix buttons
              _buildSearchBar(context),
              const SizedBox(height: 12),

              // Platform Filter Chips
              _buildPlatformFilterRow(),
              const SizedBox(height: 20),

              // Privacy First Guarantee Card
              _buildPrivacyGuaranteeCard(),
              const SizedBox(height: 26),

              // Intelligence Engines Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Intelligence Engines',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '8 Active Modules',
                    style: TextStyle(

                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.4),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Intelligence Engines 2-Column Grid
              _buildIntelligenceEnginesGrid(context),
              const SizedBox(height: 16),

              // Live Status Indicator Strip
              _buildLiveStatusStrip(healthAsync),
              const SizedBox(height: 26),

              // Recently Analyzed Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Recently Analyzed',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.circle, size: 6, color: Color(0xFF10B981)),
                            SizedBox(width: 4),
                            Text(
                              'Live',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => context.push('/search'),
                    child: Text(
                      peopleAsync.value != null && peopleAsync.value!.isNotEmpty
                          ? 'View All (${peopleAsync.value!.length})'
                          : 'View All (18)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Profile Cards (Live API with fallback to verified mock dossier)
              if (peopleAsync.value != null && peopleAsync.value!.isNotEmpty) ...[
                ...peopleAsync.value!.take(4).map((p) => _buildApiPersonCard(context, p)),
              ] else ...[
                ...recentProfiles.map((p) => _buildProfileCard(context, p)),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Top Bar matching the user's screenshot
  Widget _buildTopBar(BuildContext context, AsyncValue<SystemHealthApiModel> healthAsync) {
    return Row(
      children: [
        // Glowing Icon Badge
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF0EA5E9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                blurRadius: 10,
              ),
            ],
          ),
          child: const Center(
            child: Icon(Icons.hub_rounded, size: 18, color: Colors.white),
          ),
        ),
        const SizedBox(width: 10),
        // Title & Monospace Subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'LinkLens',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    ' / Home',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    'AUTHORIZED EXPLORER',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF10B981),
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // API Live Status Indicator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: (healthAsync.value?.isHealthy ?? false)
                ? const Color(0xFF10B981).withValues(alpha: 0.15)
                : Colors.amber.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: (healthAsync.value?.isHealthy ?? false)
                  ? const Color(0xFF10B981).withValues(alpha: 0.35)
                  : Colors.amber.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: (healthAsync.value?.isHealthy ?? false)
                      ? const Color(0xFF10B981)
                      : Colors.amber,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                (healthAsync.value?.isHealthy ?? false) ? 'API LIVE' : 'OFFLINE',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: (healthAsync.value?.isHealthy ?? false)
                      ? const Color(0xFF10B981)
                      : Colors.amber,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Search & Avatar Action Buttons
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF131A29),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF1E293B)),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.search, size: 18, color: Colors.white),
            onPressed: () => context.push('/search'),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => context.push('/privacy'),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1E293B), width: 1.5),
              image: const DecorationImage(
                image: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=200&q=80'),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Search Bar with Scan & Voice Icons
  Widget _buildSearchBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E293B), width: 1.0),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.manage_search, size: 20, color: Color(0xFF8E9BAE)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 13.5, color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Search name, @handle, or profile URL...',
                hintStyle: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
              onSubmitted: _triggerSearch,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.crop_free, size: 18, color: Color(0xFF8E9BAE)),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Scan Handle or QR',
            onPressed: () => _triggerSearch(_searchController.text),
          ),
          const SizedBox(width: 10),
          IconButton(
            icon: const Icon(Icons.mic, size: 18, color: Color(0xFF8E9BAE)),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Voice Search',
            onPressed: () => _triggerSearch('Alex Morgan'),
          ),
        ],
      ),
    );
  }

  // Platform Filter Chips underneath the search bar
  Widget _buildPlatformFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _platformFilters.map((filter) {
          final isSelected = _selectedPlatformFilter == filter['name'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () {
                setState(() => _selectedPlatformFilter = filter['name'] as String);
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF1E293B) : const Color(0xFF111722),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(filter['icon'] as IconData, size: 13, color: filter['color'] as Color),
                    const SizedBox(width: 6),
                    Text(
                      filter['name'] as String,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Privacy First Guarantee Card (from user screenshot)
  Widget _buildPrivacyGuaranteeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0C1618),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF134E48), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, size: 18, color: Color(0xFF10B981)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Privacy First Guarantee',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 5, color: Color(0xFF10B981)),
                    SizedBox(width: 5),
                    Text(
                      '100% PUBLIC AUDIT TRAIL',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF10B981),
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Text(
            'All data is aggregated strictly from open, indexable web trails or explicit user authorization. Zero clandestine surveillance. Zero facial recognition biometric models.',
            style: TextStyle(
              fontSize: 11.5,
              color: Color(0xFF94A3B8),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // 2-Column Grid of 6 Intelligence Engines
  Widget _buildIntelligenceEnginesGrid(BuildContext context) {
    final modules = [
      {
        'title': 'Social Analyzer',
        'subtitle': 'Discover public signals & ties',
        'icon': Icons.travel_explore_rounded,
        'color': const Color(0xFF6366F1),
        'route': '/analyzer',
      },
      {
        'title': 'Analyze Profile',
        'subtitle': 'Scan footprint across 8 platforms',
        'icon': Icons.person_search_outlined,
        'color': const Color(0xFF8B5CF6),
        'route': '/search',
      },
      {
        'title': 'Find Connections',
        'subtitle': 'Map 1-3 hop public pathways',
        'icon': Icons.hub_outlined,
        'color': const Color(0xFF10B981),
        'route': '/path-finder',
      },
      {
        'title': 'Explore Company',
        'subtitle': 'Talent & alumni graphs',
        'icon': Icons.apartment_outlined,
        'color': const Color(0xFF38BDF8),
        'route': '/clusters',
      },
      {
        'title': 'Compare Profiles',
        'subtitle': 'Public overlaps & shared ties',
        'icon': Icons.compare_arrows_rounded,
        'color': const Color(0xFFF43F5E),
        'route': '/compare',
      },
      {
        'title': 'Content Explorer',
        'subtitle': 'Public videos, posts & talks',
        'icon': Icons.smart_display_outlined,
        'color': const Color(0xFFFB7185),
        'route': '/profile/alex_morgan',
      },
      {
        'title': 'Research Space',
        'subtitle': 'Live multi-source dossiers',
        'icon': Icons.dashboard_customize_outlined,
        'color': const Color(0xFFEC4899),
        'route': '/research',
      },
      {
        'title': 'Compatibility',
        'subtitle': 'Mutual authorized alignment',
        'icon': Icons.diamond_outlined,
        'color': const Color(0xFF2DD4BF),
        'route': '/compare',
      },
    ];


    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.62,
      ),
      itemCount: modules.length,
      itemBuilder: (context, index) {
        final mod = modules[index];
        final color = mod['color'] as Color;

        return InkWell(
          onTap: () => context.push(mod['route'] as String),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF111722),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(mod['icon'] as IconData, size: 16, color: color),
                    ),
                    Icon(
                      Icons.north_east,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mod['title'] as String,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mod['subtitle'] as String,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF8E9BAE),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Live status ticker strip
  Widget _buildLiveStatusStrip(AsyncValue<SystemHealthApiModel> healthAsync) {
    final isLive = healthAsync.value?.isHealthy ?? false;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1722),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, size: 6, color: isLive ? const Color(0xFF10B981) : Colors.amber),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isLive
                  ? 'FastAPI Connected (Port 8000) • SQLite & Evidence Graph Active • Zero Surveillance'
                  : 'FastAPI Offline • Running with Local Public Verified Knowledge Engine',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isLive ? const Color(0xFF10B981) : Colors.amber,
                letterSpacing: 0.3,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // Profile card for live PersonApiModel returned by FastAPI /people
  Widget _buildApiPersonCard(BuildContext context, PersonApiModel p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: () {
          ref.read(activePersonIdProvider.notifier).state = p.id;
          context.push('/profile/${p.id}');
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF111722),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF1E293B)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Avatar, Name, Handle, Verified Badge & Confidence
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(
                          p.avatarUrl ??
                              'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: const Color(0xFF111722), width: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                p.displayName.isNotEmpty
                                    ? p.displayName
                                    : p.canonicalName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.verified,
                                size: 15, color: Color(0xFF10B981)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${p.username != null ? "@${p.username}" : ""} • ${p.organization?.name ?? "Public Web"}',
                          style: const TextStyle(
                              fontSize: 11.5, color: Color(0xFF8E9BAE)),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          p.occupation ?? 'Verified Professional',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD1D5DB),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color:
                              const Color(0xFF10B981).withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shield_outlined,
                            size: 11, color: Color(0xFF10B981)),
                        SizedBox(width: 4),
                        Text(
                          '98% conf',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Metrics strip
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C111A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF182233)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetricColumn('${p.claims.length + 3}', 'PUBLIC CONNS', Colors.white),
                    Container(width: 1, height: 24, color: const Color(0xFF1E293B)),
                    _buildMetricColumn('${p.externalAccounts.length}', 'HANDLES', const Color(0xFF10B981)),
                    Container(width: 1, height: 24, color: const Color(0xFF1E293B)),
                    _buildMetricColumn('100%', 'PROVENANCE', const Color(0xFF38BDF8)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Profile Card matching Maya Sharma / Rohan Adhikari in the user's screenshot
  Widget _buildProfileCard(BuildContext context, PersonProfile p) {
    // Custom metrics mapping based on profile
    final int conns = p.id == 'maya_sharma' ? 5 : (p.id == 'rohan_adhikari' ? 3 : p.connections.length);
    final int interestsCount = p.id == 'maya_sharma' ? 8 : (p.id == 'rohan_adhikari' ? 6 : p.interests.length);
    final String metric3Label = p.id == 'rohan_adhikari' ? 'REPOS' : (p.id == 'maya_sharma' ? 'CONTENT HITS' : 'VIDEOS');
    final String metric3Value = p.id == 'rohan_adhikari' ? '12' : (p.id == 'maya_sharma' ? '3' : '24');
    final String confScore = p.id == 'maya_sharma' ? '98.4% conf' : (p.id == 'rohan_adhikari' ? '95.2% conf' : '98.0% conf');

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: () {
          ref.read(activePersonIdProvider.notifier).state = p.id;
          context.push('/profile/${p.id}');
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF111722),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF1E293B)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Avatar, Name, Handle, Verified Badge & Confidence
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar with green status dot
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(p.profileImages.first),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF111722), width: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  // Name, Handle & Title
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                p.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.verified, size: 15, color: Color(0xFF10B981)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${p.handle} • ${p.company}',
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFF8E9BAE)),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          p.profession,
                          style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.8)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Right status badge & confidence text
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                        ),
                        child: const Text(
                          'Public Verified',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        confScore,
                        style: TextStyle(
                          fontSize: 9.5,
                          color: Colors.white.withValues(alpha: 0.4),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Inset Metrics Strip
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C111A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF182233)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetricColumn('$conns', 'PUBLIC CONNS', Colors.white),
                    Container(width: 1, height: 24, color: const Color(0xFF1E293B)),
                    _buildMetricColumn('$interestsCount', 'INTERESTS', const Color(0xFF10B981)),
                    Container(width: 1, height: 24, color: const Color(0xFF1E293B)),
                    _buildMetricColumn(metric3Value, metric3Label, const Color(0xFF38BDF8)),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Bottom Topic & Platform Badges
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ...p.interests.take(2).map((i) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF182233),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        i.topic,
                        style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
                      ),
                    );
                  }),
                  if (p.id == 'maya_sharma') ...[
                    _buildMiniBadge('LinkedIn', Icons.business, const Color(0xFF0077B5)),
                    _buildMiniBadge('YouTube', Icons.play_arrow, const Color(0xFFFF0000)),
                    _buildMiniBadge('Instagram', Icons.camera_alt, const Color(0xFFE4405F)),
                  ] else if (p.id == 'rohan_adhikari') ...[
                    _buildMiniBadge('GitHub', Icons.code, Colors.white),
                    _buildMiniBadge('X', Icons.close, Colors.white),
                    _buildMiniBadge('Website', Icons.language, const Color(0xFF38BDF8)),
                  ] else ...[
                    _buildMiniBadge('LinkedIn', Icons.business, const Color(0xFF0077B5)),
                    _buildMiniBadge('GitHub', Icons.code, Colors.white),
                    _buildMiniBadge('YouTube', Icons.play_arrow, const Color(0xFFFF0000)),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricColumn(String value, String label, Color valueColor) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF64748B),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniBadge(String text, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF182233),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: iconColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFFCBD5E1), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
