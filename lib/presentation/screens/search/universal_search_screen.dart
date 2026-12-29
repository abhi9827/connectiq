import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/datasources/linklens_mock_data.dart';
import '../../../data/models/api_models.dart';
import '../../../domain/entities/linklens_models.dart';
import '../../app/linklens_providers.dart';
import '../../common/confidence_badge.dart';
import '../../common/glass_card.dart';

class UniversalSearchScreen extends ConsumerStatefulWidget {
  const UniversalSearchScreen({super.key});

  @override
  ConsumerState<UniversalSearchScreen> createState() => _UniversalSearchScreenState();
}

class _UniversalSearchScreenState extends ConsumerState<UniversalSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = [
    'All',
    'People',
    'Companies',
    'Schools',
    'YouTube',
    'Websites',
    'Blogs',
    'Reddit',
    'X',
    'GitHub',
    'Topics',
    'Places',
    'Events',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(searchQueryProvider);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final selectedCategory = ref.watch(searchCategoryProvider);

    final apiSearchResultsAsync = query.trim().isNotEmpty
        ? ref.watch(universalSearchProvider((query: query.trim(), limit: 30)))
        : null;

    final filteredProfiles = LinkLensMockData.allProfiles.where((p) {
      if (query.isEmpty) return true;
      final q = query.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.handle.toLowerCase().contains(q) ||
          p.company.toLowerCase().contains(q) ||
          p.profession.toLowerCase().contains(q) ||
          p.skills.any((s) => s.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Search Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: AppTheme.darkCanvas,
                border: Border(bottom: BorderSide(color: AppTheme.darkCardBorder)),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppTheme.textHighEmphasis),
                    onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      style: const TextStyle(color: AppTheme.textHighEmphasis, fontSize: 16),
                      decoration: InputDecoration(
                        hintText: 'Search a person, company, username, website or topic...',
                        prefixIcon: const Icon(Icons.search, color: AppTheme.primaryNeon),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: AppTheme.textMediumEmphasis),
                                onPressed: () {
                                  _searchController.clear();
                                  ref.read(searchQueryProvider.notifier).state = '';
                                },
                              )
                            : null,
                      ),
                      onChanged: (val) {
                        ref.read(searchQueryProvider.notifier).state = val;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryNeon,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.filter_list, size: 18),
                    label: const Text('Filter'),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // Horizontal Categories Bar
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: const BoxDecoration(
                color: AppTheme.darkCanvas,
                border: Border(bottom: BorderSide(color: AppTheme.darkCardBorder)),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat == selectedCategory;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) ref.read(searchCategoryProvider.notifier).state = cat;
                    },
                  );
                },
              ),
            ),

            // Search Results Count Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        apiSearchResultsAsync != null
                            ? apiSearchResultsAsync.maybeWhen(
                                data: (res) => '${res.totalResults} LIVE API RESULTS',
                                orElse: () => 'SEARCHING PUBLIC INDEX...',
                              )
                            : '${filteredProfiles.length} PUBLIC ENTITIES FOUND',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textLowEmphasis,
                          letterSpacing: 1.0,
                        ),
                      ),
                      if (apiSearchResultsAsync != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryNeon.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('LIVE API', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryNeon)),
                        ),
                      ],
                    ],
                  ),
                  const Row(
                    children: [
                      Icon(Icons.shield_outlined, size: 14, color: AppTheme.accentEmerald),
                      SizedBox(width: 6),
                      Text(
                        '100% Authorized Public Sources',
                        style: TextStyle(fontSize: 11, color: AppTheme.accentEmerald, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Results List
            Expanded(
              child: apiSearchResultsAsync != null
                  ? apiSearchResultsAsync.when(
                      data: (searchResp) {
                        if (searchResp.results.isEmpty) {
                          // Fallback to filtered local profiles if any
                          if (filteredProfiles.isNotEmpty) {
                            return ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              itemCount: filteredProfiles.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 14),
                              itemBuilder: (context, index) => _buildSearchResultCard(context, ref, filteredProfiles[index]),
                            );
                          }
                          return _buildEmptyState();
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          itemCount: searchResp.results.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final item = searchResp.results[index];
                            return _buildApiSearchResultCard(context, ref, item);
                          },
                        );
                      },
                      loading: () => const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: AppTheme.primaryNeon),
                            SizedBox(height: 16),
                            Text('Querying LinkLens public intelligence index...', style: TextStyle(color: AppTheme.textMediumEmphasis)),
                          ],
                        ),
                      ),
                      error: (err, _) => filteredProfiles.isNotEmpty
                          ? ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              itemCount: filteredProfiles.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 14),
                              itemBuilder: (context, index) => _buildSearchResultCard(context, ref, filteredProfiles[index]),
                            )
                          : _buildEmptyState(),
                    )
                  : (filteredProfiles.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          itemCount: filteredProfiles.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final person = filteredProfiles[index];
                            return _buildSearchResultCard(context, ref, person);
                          },
                        )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, size: 48, color: AppTheme.textLowEmphasis),
          const SizedBox(height: 16),
          const Text(
            'No public profile found matching query.',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textHighEmphasis),
          ),
          const SizedBox(height: 8),
          const Text(
            'This information may exist on private networks, but LINKLENS strictly adheres\nto public open-web accessibility policies.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis),
          ),
        ],
      ),
    );
  }

  Widget _buildApiSearchResultCard(BuildContext context, WidgetRef ref, SearchResultItemApiModel item) {
    IconData icon;
    Color iconColor;
    switch (item.type.toLowerCase()) {
      case 'person':
        icon = Icons.person_rounded;
        iconColor = AppTheme.primaryNeon;
        break;
      case 'organization':
      case 'company':
        icon = Icons.business_rounded;
        iconColor = AppTheme.secondaryNeon;
        break;
      case 'topic':
        icon = Icons.tag_rounded;
        iconColor = AppTheme.accentEmerald;
        break;
      case 'content':
      default:
        icon = Icons.article_rounded;
        iconColor = AppTheme.accentAmber;
        break;
    }

    final avatar = item.avatarUrl ?? item.metadata?['avatar_url'] as String?;
    final desc = item.metadata?['description'] as String? ?? item.subtitle;

    return GlassCard(
      padding: const EdgeInsets.all(18),
      onTap: () {
        if (item.type.toLowerCase() == 'person') {
          ref.read(activePersonIdProvider.notifier).state = item.id;
          context.push('/profile/${item.id}');
        }
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (avatar != null && avatar.isNotEmpty)
            CircleAvatar(
              radius: 28,
              backgroundImage: NetworkImage(avatar),
              backgroundColor: AppTheme.darkCanvas,
            )
          else
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: iconColor.withValues(alpha: 0.3)),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textHighEmphasis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: iconColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: iconColor.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              item.type.toUpperCase(),
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: iconColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCanvas,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.darkCardBorder),
                      ),
                      child: Text(
                        '${(item.relevanceScore * 100).toInt()}% Match',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.accentEmerald),
                      ),
                    ),
                  ],
                ),
                if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textMediumEmphasis,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (desc != null && desc.isNotEmpty && desc != item.subtitle) ...[
                  const SizedBox(height: 6),
                  Text(
                    desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textLowEmphasis,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.verified_outlined, size: 14, color: AppTheme.accentEmerald),
                        SizedBox(width: 4),
                        Text('Live Index Match', style: TextStyle(fontSize: 11, color: AppTheme.accentEmerald)),
                      ],
                    ),
                    if (item.type.toLowerCase() == 'person')
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryNeon,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.visibility_outlined, size: 14),
                        label: const Text('View Profile', style: TextStyle(fontSize: 12)),
                        onPressed: () {
                          ref.read(activePersonIdProvider.notifier).state = item.id;
                          context.push('/profile/${item.id}');
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResultCard(BuildContext context, WidgetRef ref, PersonProfile person) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      onTap: () {
        ref.read(activePersonIdProvider.notifier).state = person.id;
        context.push('/profile/${person.id}');
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Avatar
          CircleAvatar(
            radius: 32,
            backgroundImage: NetworkImage(person.profileImages.first),
            backgroundColor: AppTheme.darkCanvas,
          ),
          const SizedBox(width: 18),

          // Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          person.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textHighEmphasis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          person.handle,
                          style: const TextStyle(fontSize: 13, color: AppTheme.secondaryNeon),
                        ),
                      ],
                    ),
                    ConfidenceBadge(level: person.identityConfidence),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${person.profession} • ${person.company}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textHighEmphasis,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textMediumEmphasis),
                    const SizedBox(width: 4),
                    Text(
                      person.locationMentioned,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Platform Pills
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: person.platformBadges.map((badge) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCanvas,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.darkCardBorder),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),

                // Footprint & Action
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.hub_outlined, size: 14, color: AppTheme.secondaryNeon),
                        const SizedBox(width: 4),
                        Text(
                          '${person.connections.length} Public Connections',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis),
                        ),
                        const SizedBox(width: 14),
                        const Icon(Icons.description_outlined, size: 14, color: AppTheme.accentEmerald),
                        const SizedBox(width: 4),
                        Text(
                          '${person.timeline.length + person.activities.length} Public Sources',
                          style: const TextStyle(fontSize: 12, color: AppTheme.accentEmerald),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryNeon,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.visibility_outlined, size: 14),
                      label: const Text('View Profile', style: TextStyle(fontSize: 12)),
                      onPressed: () {
                        ref.read(activePersonIdProvider.notifier).state = person.id;
                        context.push('/profile/${person.id}');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
