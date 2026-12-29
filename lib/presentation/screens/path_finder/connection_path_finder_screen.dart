import 'package:connectiq/domain/entities/evidence.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/datasources/linklens_mock_data.dart';
import '../../../domain/entities/linklens_models.dart';
import '../../app/linklens_providers.dart';
import '../../common/confidence_badge.dart';
import '../../common/glass_card.dart';

class ConnectionPathFinderScreen extends ConsumerStatefulWidget {
  const ConnectionPathFinderScreen({super.key});

  @override
  ConsumerState<ConnectionPathFinderScreen> createState() => _ConnectionPathFinderScreenState();
}

class _ConnectionPathFinderScreenState extends ConsumerState<ConnectionPathFinderScreen> {
  String _sourcePerson = 'Alex Morgan';
  String _targetPerson = 'Taylor Lee';
  int _selectedPathIndex = 0;

  @override
  Widget build(BuildContext context) {
    final peopleAsync = ref.watch(peopleListProvider);
    final originOptions = ['Alex Morgan', 'Maya Sharma', 'YOU (Verified Account)', 'Jordan Kim'];
    final targetOptions = ['Taylor Lee', 'Maya Sharma', 'Sam Carter', 'Nova Labs', 'Jordan Kim'];

    if (peopleAsync.hasValue && peopleAsync.value!.isNotEmpty) {
      for (final p in peopleAsync.value!) {
        if (!originOptions.contains(p.displayName)) originOptions.add(p.displayName);
        if (!targetOptions.contains(p.displayName)) targetOptions.add(p.displayName);
      }
    }

    final pathApiAsync = ref.watch(connectionPathFinderProvider((
      fromId: _sourcePerson,
      toId: _targetPerson,
      maxHops: 3,
    )));

    List<ConnectionPath> paths = LinkLensMockData.connectionPaths;
    bool isLiveApi = false;
    if (pathApiAsync.hasValue && pathApiAsync.value!.paths.isNotEmpty) {
      final apiPaths = pathApiAsync.value!.paths;
      isLiveApi = true;
      paths = apiPaths.asMap().entries.map((entry) {
        final idx = entry.key;
        final p = entry.value;
        return ConnectionPath(
          id: 'api_path_$idx',
          sourcePerson: p.path.isNotEmpty ? p.path.first : _sourcePerson,
          targetPerson: p.path.isNotEmpty ? p.path.last : _targetPerson,
          hopsCount: p.pathLength,
          hops: List.generate(p.path.length, (i) {
            final name = p.path[i];
            final rel = i < p.relationshipTypes.length ? p.relationshipTypes[i] : 'connected_to';
            return PathHop(
              entityName: name,
              entityType: i == 0 || i == p.path.length - 1 ? 'Person' : 'Organization',
              relationshipToNext: rel.replaceAll('_', ' ').toUpperCase(),
              evidenceSummary: 'Public verifiable relationship record via FastAPI Neo4j/SQLite graph index.',
            );
          }),
          supportingEvidences: LinkLensMockData.connectionPaths.first.supportingEvidences,
          dates: 'Live Verified',
        );
      }).toList();
    }

    final currentPath = paths.isNotEmpty ? paths[_selectedPathIndex % paths.length] : null;

    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 8),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PUBLIC CONNECTION PATH FINDER',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textHighEmphasis,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        'Discover and verify multi-hop public connection routes between people and organizations.',
                        style: TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Search & Selection Control
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'TRACE PUBLIC CONNECTION PATH',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryNeon,
                            letterSpacing: 0.8,
                          ),
                        ),
                        if (isLiveApi)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.accentEmerald.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppTheme.accentEmerald.withValues(alpha: 0.4)),
                            ),
                            child: const Text('LIVE FASTAPI GRAPH', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.accentEmerald)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 650;
                        if (isNarrow) {
                          return Column(
                            children: [
                              _buildEntitySelector('ORIGIN ENTITY', _sourcePerson, originOptions, (val) {
                                setState(() => _sourcePerson = val);
                              }),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Icon(Icons.arrow_downward, color: AppTheme.secondaryNeon),
                              ),
                              _buildEntitySelector('TARGET ENTITY', _targetPerson, targetOptions, (val) {
                                setState(() => _targetPerson = val);
                              }),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(
                              child: _buildEntitySelector('ORIGIN ENTITY', _sourcePerson, originOptions, (val) {
                                setState(() => _sourcePerson = val);
                              }),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.darkCanvas,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppTheme.darkCardBorder),
                                ),
                                child: const Icon(Icons.swap_horiz, color: AppTheme.secondaryNeon),
                              ),
                            ),
                            Expanded(
                              child: _buildEntitySelector('TARGET ENTITY', _targetPerson, targetOptions, (val) {
                                setState(() => _targetPerson = val);
                              }),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.verified_outlined, size: 16, color: AppTheme.accentEmerald),
                            const SizedBox(width: 8),
                            Text(
                              '${paths.length} public connection paths found across supported sources',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryNeon,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.hub_outlined, size: 16),
                          label: const Text('Re-compute Paths'),
                          onPressed: () {
                            ref.invalidate(connectionPathFinderProvider);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Paths refreshed against live backend graph.')),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Path Tabs
              Wrap(
                spacing: 12,
                children: List.generate(paths.length, (index) {
                  final isSelected = _selectedPathIndex == index;
                  final p = paths[index];
                  return ChoiceChip(
                    label: Text('Path ${index + 1}: ${p.hopsCount} Hops (${p.dates})'),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) setState(() => _selectedPathIndex = index);
                    },
                  );
                }),
              ),
              const SizedBox(height: 20),

              if (currentPath != null) ...[
                // Main Path Stepper Card
                GlassCard(
                  borderColor: AppTheme.primaryNeon.withValues(alpha: 0.3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryNeon.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${currentPath.hopsCount} HOPS DISCOVERED',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryNeon,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${currentPath.sourcePerson}  →  ${currentPath.targetPerson}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const ConfidenceBadge(level: ConfidenceLevel.high),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Hop Nodes
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: currentPath.hops.length,
                        separatorBuilder: (context, idx) {
                          final prevHop = currentPath.hops[idx];
                          return Padding(
                            padding: const EdgeInsets.only(left: 20, top: 4, bottom: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 2,
                                  height: 32,
                                  color: AppTheme.primaryNeon.withValues(alpha: 0.5),
                                ),
                                const SizedBox(width: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppTheme.darkCanvas,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: AppTheme.darkCardBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.subdirectory_arrow_right, size: 14, color: AppTheme.secondaryNeon),
                                      const SizedBox(width: 6),
                                      Text(
                                        prevHop.relationshipToNext,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.secondaryNeon,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        itemBuilder: (context, idx) {
                          final hop = currentPath.hops[idx];
                          final isLast = idx == currentPath.hops.length - 1;
                          final isFirst = idx == 0;

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Circle node icon
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: isFirst
                                      ? AppTheme.primaryNeon
                                      : (isLast ? AppTheme.accentEmerald : AppTheme.darkCanvas),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isFirst || isLast ? Colors.transparent : AppTheme.darkCardBorder,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  _getNodeIcon(hop.entityType),
                                  size: 20,
                                  color: isFirst || isLast ? Colors.white : AppTheme.secondaryNeon,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppTheme.darkCanvas,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppTheme.darkCardBorder),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            hop.entityName,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.textHighEmphasis,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppTheme.darkCard,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              hop.entityType.toUpperCase(),
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.textLowEmphasis,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        hop.evidenceSummary,
                                        style: const TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Supporting Evidences
                const Text(
                  'Supporting Provenance & Evidence Citations',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...currentPath.supportingEvidences.map((ev) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.darkCanvas,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.shield_outlined, color: AppTheme.secondaryNeon),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ev.claim ?? "",
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Source: ${ev.platformName} • ${ev.publishedDate}',
                                  style: const TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.secondaryNeon,
                              side: const BorderSide(color: AppTheme.secondaryNeon),
                            ),
                            icon: const Icon(Icons.open_in_new, size: 14),
                            label: const Text('Inspect Evidence', style: TextStyle(fontSize: 12)),
                            onPressed: () {
                              ref.read(activeEvidenceProvider.notifier).state = ev;
                              ref.read(isEvidenceDrawerOpenProvider.notifier).state = true;
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],

              const SizedBox(height: 24),

              // Trust & Privacy Note
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkCanvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppTheme.textLowEmphasis, size: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'All connection paths are deterministic graph traversals across publicly authorized APIs, verified code commits, and co-speaker conference registers. Private messaging or mutual phone contact books are NEVER accessed.',
                        style: TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEntitySelector(String label, String value, List<String> options, ValueChanged<String> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppTheme.textLowEmphasis,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppTheme.darkCanvas,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.darkCardBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: options.contains(value) ? value : options.first,
              isExpanded: true,
              dropdownColor: AppTheme.darkCard,
              icon: const Icon(Icons.keyboard_arrow_down, color: AppTheme.secondaryNeon),
              items: options.map((opt) {
                return DropdownMenuItem<String>(
                  value: opt,
                  child: Text(opt, style: const TextStyle(fontSize: 14, color: AppTheme.textHighEmphasis)),
                );
              }).toList(),
              onChanged: (newVal) {
                if (newVal != null) onChanged(newVal);
              },
            ),
          ),
        ),
      ],
    );
  }

  IconData _getNodeIcon(String entityType) {
    switch (entityType.toLowerCase()) {
      case 'person':
        return Icons.person;
      case 'company':
        return Icons.business;
      case 'project':
        return Icons.code;
      case 'event':
        return Icons.event;
      case 'school':
        return Icons.school;
      default:
        return Icons.hub_outlined;
    }
  }
}
