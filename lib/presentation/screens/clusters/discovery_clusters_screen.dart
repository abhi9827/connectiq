import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/datasources/linklens_mock_data.dart';
import '../../app/linklens_providers.dart';
import '../../common/glass_card.dart';

class DiscoveryClustersScreen extends ConsumerWidget {
  const DiscoveryClustersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discoveriesAsync = ref.watch(discoveriesProvider);

    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      appBar: AppBar(
        title: const Text('Public Discovery Clusters', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text(
                'DISCOVERY CLUSTERS & COMMUNITIES',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textLowEmphasis, letterSpacing: 1.0),
              ),
              const SizedBox(height: 6),
              const Text(
                'Explore Verified Public Ecosystems',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.textHighEmphasis),
              ),
              const SizedBox(height: 8),
              const Text(
                'Clusters are formed purely from public organizational rosters, conference attendee lists, and open-source contributions.',
                style: TextStyle(fontSize: 14, color: AppTheme.textMediumEmphasis),
              ),
              const SizedBox(height: 24),

              // Recommended Profiles from Live Discovery API
              discoveriesAsync.when(
                data: (items) {
                  if (items.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'LIVE PUBLIC DISCOVERIES',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accentEmerald,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.accentEmerald.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('FASTAPI AI CLUSTERING', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.accentEmerald)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 170,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: items.length,
                          separatorBuilder: (context, index) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return Container(
                              width: 260,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.darkCanvas,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppTheme.darkCardBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 18,
                                        backgroundImage: item.avatarUrl != null ? NetworkImage(item.avatarUrl!) : null,
                                        backgroundColor: AppTheme.darkCard,
                                        child: item.avatarUrl == null ? const Icon(Icons.person, size: 18) : null,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.displayName,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textHighEmphasis),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              item.occupation ?? 'Ecosystem Contributor',
                                              style: const TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    item.sharedReason ?? 'Shared public ecosystem connection',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11.5, color: AppTheme.secondaryNeon),
                                  ),
                                  const Spacer(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${(item.score * 100).toInt()}% Match',
                                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppTheme.accentEmerald),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          ref.read(activePersonIdProvider.notifier).state = item.id;
                                          context.push('/profile/${item.id}');
                                        },
                                        child: const Row(
                                          children: [
                                            Text('Inspect', style: TextStyle(fontSize: 11, color: AppTheme.primaryNeon, fontWeight: FontWeight.bold)),
                                            SizedBox(width: 2),
                                            Icon(Icons.arrow_forward, size: 12, color: AppTheme.primaryNeon),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],
                  );
                },
                loading: () => const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 20), child: CircularProgressIndicator(color: AppTheme.accentEmerald))),
                error: (_, _) => const SizedBox.shrink(),

              ),

              // Clusters List
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: LinkLensMockData.discoveryClusters.length,
                separatorBuilder: (context, index) => const SizedBox(height: 18),
                itemBuilder: (context, index) {
                  final cluster = LinkLensMockData.discoveryClusters[index];
                  final people = cluster['people'] as List<String>;
                  final companies = cluster['companies'] as List<String>;
                  final topics = cluster['topics'] as List<String>;

                  return GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryNeon.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.hub_outlined, color: AppTheme.primaryNeon, size: 22),
                                ),
                                const SizedBox(width: 14),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(cluster['title'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    Text(cluster['count'] as String, style: const TextStyle(fontSize: 12, color: AppTheme.secondaryNeon)),
                                  ],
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
                              icon: const Icon(Icons.explore_outlined, size: 14),
                              label: const Text('Explore Cluster', style: TextStyle(fontSize: 12)),
                              onPressed: () {
                                ref.read(searchQueryProvider.notifier).state = cluster['title'] as String;
                                context.push('/search');
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(cluster['description'] as String, style: const TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis, height: 1.4)),
                        const SizedBox(height: 16),

                        // People in cluster
                        const Text('KEY PUBLIC PROFILES:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textLowEmphasis, letterSpacing: 0.8)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: people.map((p) {
                            return ActionChip(
                              avatar: const Icon(Icons.person_outline, size: 14, color: AppTheme.secondaryNeon),
                              label: Text(p),
                              backgroundColor: AppTheme.darkCanvas,
                              onPressed: () {
                                ref.read(activePersonIdProvider.notifier).state = 'alex_morgan';
                                context.push('/profile/alex_morgan');
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),

                        // Companies & Topics
                        Row(
                          children: [
                            const Text('ORGANIZATIONS: ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textLowEmphasis)),
                            Expanded(
                              child: Text(companies.join(' • '), style: const TextStyle(fontSize: 12, color: AppTheme.textHighEmphasis), overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Text('TOPICS: ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textLowEmphasis)),
                            Expanded(
                              child: Text(topics.join(' • '), style: const TextStyle(fontSize: 12, color: AppTheme.accentEmerald), overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
