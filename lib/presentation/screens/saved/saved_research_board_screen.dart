import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../app/linklens_providers.dart';
import '../../common/glass_card.dart';

class SavedResearchBoardScreen extends ConsumerWidget {
  const SavedResearchBoardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boards = ref.watch(savedBoardsProvider);

    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      appBar: AppBar(
        title: const Text('Saved Research Boards', style: TextStyle(fontWeight: FontWeight.bold)),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PERSONAL KNOWLEDGE & RESEARCH WORKSPACE',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textLowEmphasis, letterSpacing: 1.0),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Public Intelligence Boards',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textHighEmphasis),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryNeon,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('New Board'),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Create new custom research board modal')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Live Saved Profiles Section (FastAPI)
              ref.watch(savedPeopleProvider).when(
                data: (savedPeople) {
                  if (savedPeople.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'LIVE SAVED PROFILES (FASTAPI)',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryNeon, letterSpacing: 0.8),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.accentEmerald.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('${savedPeople.length} SAVED IN CLOUD', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.accentEmerald)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: savedPeople.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final item = savedPeople[idx];
                          final p = item.person;
                          return GlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundImage: p?.avatarUrl != null ? NetworkImage(p!.avatarUrl!) : null,
                                  child: p?.avatarUrl == null ? const Icon(Icons.person) : null,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p?.displayName ?? item.personId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textHighEmphasis)),
                                      Text(p?.occupation ?? 'Public Profile', style: const TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.arrow_forward, size: 18, color: AppTheme.primaryNeon),
                                  onPressed: () {
                                    ref.read(activePersonIdProvider.notifier).state = item.personId;
                                    context.push('/profile/${item.personId}');
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.accentRose),
                                  onPressed: () async {
                                    await ref.read(linklensRepositoryProvider).removeSavedPerson(item.personId);
                                    ref.invalidate(savedPeopleProvider);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),

              ),

              // Boards List
              ...boards.map((board) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(board.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textHighEmphasis)),
                            IconButton(
                              icon: const Icon(Icons.file_download_outlined, color: AppTheme.secondaryNeon),
                              tooltip: 'Export Research Package (JSON / PDF)',
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Exporting "${board.title}" verified evidence archive...')),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(board.description, style: const TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis, height: 1.4)),
                        const SizedBox(height: 18),

                        // Stats Row
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppTheme.darkCanvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.darkCardBorder),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildBoardStat('PEOPLE', board.savedPeopleCount.toString()),
                              _buildBoardStat('COMPANIES', board.savedCompaniesCount.toString()),
                              _buildBoardStat('VIDEOS', board.savedVideosCount.toString()),
                              _buildBoardStat('ARTICLES', board.savedArticlesCount.toString()),
                              _buildBoardStat('CONNECTIONS', board.savedConnectionsCount.toString()),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Tags
                        Wrap(
                          spacing: 8,
                          children: board.tags.map((tag) {
                            return Chip(
                              label: Text('#$tag'),
                              backgroundColor: AppTheme.darkCanvas,
                              side: const BorderSide(color: AppTheme.darkCardBorder),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBoardStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textHighEmphasis)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textLowEmphasis, letterSpacing: 0.6)),
      ],
    );
  }
}
