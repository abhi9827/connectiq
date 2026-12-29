import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/datasources/linklens_mock_data.dart';
import '../../../domain/entities/linklens_models.dart';
import '../../app/linklens_providers.dart';
import '../../common/confidence_badge.dart';
import '../../common/glass_card.dart';

class ComparePeopleScreen extends ConsumerStatefulWidget {
  const ComparePeopleScreen({super.key});

  @override
  ConsumerState<ComparePeopleScreen> createState() => _ComparePeopleScreenState();
}

class _ComparePeopleScreenState extends ConsumerState<ComparePeopleScreen> {
  final PersonProfile _personA = LinkLensMockData.alexMorgan;
  final PersonProfile _personB = LinkLensMockData.taylorLee;

  @override
  Widget build(BuildContext context) {
    final compAsync = ref.watch(comparisonProvider((
      personA: _personA.id,
      personB: _personB.id,
    )));

    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      appBar: AppBar(
        title: const Text('Compare Public Profiles', style: TextStyle(fontWeight: FontWeight.bold)),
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
              // Objective Non-Ranking Guarantee Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkCanvas,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.balance_outlined, color: AppTheme.secondaryNeon, size: 24),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'LINKLENS provides side-by-side public context without ranking, scoring, or producing "better person" evaluations. All data reflects verified public sources.',
                        style: TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis, height: 1.4),
                      ),
                    ),
                    if (compAsync.hasValue) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.accentEmerald.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppTheme.accentEmerald.withValues(alpha: 0.4)),
                        ),
                        child: const Text('LIVE API', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.accentEmerald)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Side-by-Side Profiles Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildProfileCard(_personA, isLeft: true)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildProfileCard(_personB, isLeft: false)),
                ],
              ),
              const SizedBox(height: 32),

              // Public Overlap Matrix
              const Text('Public Overlap Verification Matrix', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: compAsync.maybeWhen(
                    data: (comp) {
                      if (comp.commonGround.sharedItems.isNotEmpty) {
                        return [
                          ...comp.commonGround.sharedItems.map((item) =>
                            _buildMatrixRow(item.title, true, item.description)
                          ),
                          ...comp.differences.map((diff) =>
                            _buildMatrixRow(diff.category, false, '${diff.personAValue ?? "N/A"} vs ${diff.personBValue ?? "N/A"}')
                          ),
                        ];
                      }
                      return _defaultMatrixRows();
                    },
                    orElse: () => _defaultMatrixRows(),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Career & Organization Comparison
              const Text('Career & Public Experience', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_personA.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryNeon)),
                          const SizedBox(height: 8),
                          _buildCareerItem('Staff Software Engineer', 'Nova Labs (2025–Present)'),
                          _buildCareerItem('Senior Mobile Engineer', 'F1Soft (2022–2024)'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_personB.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.secondaryNeon)),
                          const SizedBox(height: 8),
                          _buildCareerItem('Lead AI Researcher', 'Vertex Technologies (2024–Present)'),
                          _buildCareerItem('Postdoctoral Fellow', 'Stanford AI Lab (2022–2024)'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Public Interests Comparison
              const Text('Verified Public Topics of Focus', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_personA.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryNeon)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _personA.skills.map((s) => Chip(label: Text(s), backgroundColor: AppTheme.darkCanvas)).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_personB.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.secondaryNeon)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _personB.skills.map((s) => Chip(label: Text(s), backgroundColor: AppTheme.darkCanvas)).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(PersonProfile person, {required bool isLeft}) {
    return GlassCard(
      borderColor: (isLeft ? AppTheme.primaryNeon : AppTheme.secondaryNeon).withValues(alpha: 0.4),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundImage: NetworkImage(person.profileImages.first),
          ),
          const SizedBox(height: 12),
          Text(person.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(person.handle, style: TextStyle(fontSize: 12, color: isLeft ? AppTheme.primaryNeon : AppTheme.secondaryNeon)),
          const SizedBox(height: 6),
          Text('${person.profession} • ${person.company}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis)),
          const SizedBox(height: 8),
          ConfidenceBadge(level: person.identityConfidence),
        ],
      ),
    );
  }

  Widget _buildMatrixRow(String criterion, bool hasOverlap, String detail) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            hasOverlap ? Icons.check_circle : Icons.remove_circle_outline,
            color: hasOverlap ? AppTheme.accentEmerald : AppTheme.textLowEmphasis,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(criterion, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(detail, style: const TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCareerItem(String role, String duration) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(role, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textHighEmphasis)),
          Text(duration, style: const TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis)),
        ],
      ),
    );
  }

  List<Widget> _defaultMatrixRows() {
    return [
      _buildMatrixRow('Public Repository Collaboration', true, 'Co-authors of NeuralFlutter repo on GitHub'),
      _buildMatrixRow('Co-Appeared in Public Content', true, 'Shared panel in YouTube Tech Roundtable 2026'),
      _buildMatrixRow('Same Current Employer', false, 'Nova Labs vs Vertex Technologies'),
      _buildMatrixRow('Same University Alumni', false, 'Lincoln University College vs Stanford University'),
      _buildMatrixRow('Mutual Focus on Multiplatform / AI', true, 'Both author articles on Flutter & on-device inference'),
      _buildMatrixRow('Shared Conference Attendance', true, 'Both registered at FlutterCon 2025'),
    ];
  }
}
