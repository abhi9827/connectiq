import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/datasources/linklens_mock_data.dart';
import '../../../domain/entities/evidence.dart';
import '../../../domain/entities/linklens_models.dart';
import '../../app/linklens_providers.dart';
import '../../common/report_dialog.dart';

class PersonProfileScreen extends ConsumerStatefulWidget {
  final String id;

  const PersonProfileScreen({super.key, required this.id});

  @override
  ConsumerState<PersonProfileScreen> createState() => _PersonProfileScreenState();
}

class _PersonProfileScreenState extends ConsumerState<PersonProfileScreen> {
  int _selectedTabIndex = 0;
  String _timelineFilter = 'All';
  bool _isSaved = false;

  static const List<String> _tabs = [
    'Overview',
    'Interests',
    'Timeline',
    'Sources',
  ];

  void _openEvidence(Evidence evidence) {
    ref.read(activeEvidenceProvider.notifier).state = evidence;
    ref.read(isEvidenceDrawerOpenProvider.notifier).state = true;
  }

  Future<void> _toggleSave(PersonProfile person) async {
    setState(() => _isSaved = !_isSaved);
    ref.read(savedBoardsProvider.notifier).incrementItem('sb_1', 'person');
    try {
      if (_isSaved) {
        await ref.read(linklensRepositoryProvider).savePerson(person.id);
      } else {
        await ref.read(linklensRepositoryProvider).removeSavedPerson(person.id);
      }
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${person.name} ${_isSaved ? "saved to" : "removed from"} "Research Workspace"',
          ),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final liveProfileAsync = ref.watch(liveProfileProvider(widget.id));
    final person = liveProfileAsync.value ?? LinkLensMockData.getProfileById(widget.id);

    return Scaffold(
      backgroundColor: const Color(0xFF080B11),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TopBar(onBack: () => context.canPop() ? context.pop() : context.go('/home')),
              _ProfileHeader(
                person: person,
                isSaved: _isSaved,
                onToggleSave: () => _toggleSave(person),
                onShare: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile link copied to clipboard')),
                  );
                },
                onReport: () {
                  ReportCorrectionDialog.show(
                    context,
                    initialSubject: 'Person Record: ${person.name} (${person.id})',
                  );
                },
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TabStrip(
                      tabs: _tabs,
                      selectedIndex: _selectedTabIndex,
                      onSelect: (idx) => setState(() => _selectedTabIndex = idx),
                    ),
                    const SizedBox(height: 16),
                    _buildTabBody(person),
                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBody(PersonProfile person) {
    switch (_selectedTabIndex) {
      case 0:
        return _OverviewTab(person: person);
      case 1:
        return _InterestsTab(person: person, onOpenEvidence: _openEvidence);
      case 2:
        return _TimelineTab(
          person: person,
          selectedFilter: _timelineFilter,
          onFilterChanged: (val) => setState(() => _timelineFilter = val),
          onOpenEvidence: _openEvidence,
        );
      case 3:
        return _SourcesTab(
          person: person,
          onOpenEvidence: _openEvidence,
          onOpenPerson: (id) => context.push('/profile/$id'),
        );
      default:
        return _OverviewTab(person: person);
    }
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F19),
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Colors.white),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Back',
            onPressed: onBack,
          ),
          const SizedBox(width: 12),
          const Text(
            'LinkLens',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          Text(
            ' / Profile',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final PersonProfile person;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onShare;
  final VoidCallback onReport;

  const _ProfileHeader({
    required this.person,
    required this.isSaved,
    required this.onToggleSave,
    required this.onShare,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final avatarUrl = person.profileImages.isNotEmpty
        ? person.profileImages.first
        : 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 130,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF312E81), Color(0xFF0F172A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.public, size: 12, color: Color(0xFF10B981)),
                        SizedBox(width: 5),
                        Text(
                          'Public Profile',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -48,
              left: 16,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF080B11), width: 4),
                  color: const Color(0xFF131A29),
                  image: DecorationImage(
                    image: NetworkImage(avatarUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 56),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      person.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.verified, color: Color(0xFF38BDF8), size: 18),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '@${person.handle.replaceAll('@', '')} • ${person.profession}',
                style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              ),
              if (person.publicBio.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  person.publicBio,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.45,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSaved ? const Color(0xFF10B981) : const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_add_outlined, size: 18),
                      label: Text(
                        isSaved ? 'Saved' : 'Save Profile',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      onPressed: onToggleSave,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF334155)),
                        backgroundColor: const Color(0xFF131A29),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: const Text('Share', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      onPressed: onShare,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF131A29),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.flag_outlined, size: 18, color: Colors.white70),
                      tooltip: 'Report Inaccuracy',
                      onPressed: onReport,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TabStrip extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _TabStrip({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(tabs.length, (idx) {
          final isSelected = selectedIndex == idx;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => onSelect(idx),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF6366F1) : const Color(0xFF131A29),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF818CF8) : const Color(0xFF212E48),
                  ),
                ),
                child: Text(
                  tabs[idx],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final PersonProfile person;

  const _OverviewTab({required this.person});

  @override
  Widget build(BuildContext context) {
    final interestLabels = person.interests.isNotEmpty
        ? person.interests.map((e) => e.topic).toList()
        : person.skills.take(4).toList();

    final hobbyLabels = person.hobbies.isNotEmpty
        ? person.hobbies
        : person.interests
            .where((e) => e.category.toLowerCase().contains('hobby'))
            .map((e) => e.topic)
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _IntroCard(person: person),
        const SizedBox(height: 14),
        _TagSectionCard(
          title: 'Interests',
          icon: Icons.auto_awesome,
          accentColor: const Color(0xFF38BDF8),
          items: interestLabels,
          emptyText: 'No interests listed yet.',
        ),
        const SizedBox(height: 14),
        _TagSectionCard(
          title: 'Hobbies',
          icon: Icons.palette_outlined,
          accentColor: const Color(0xFFF59E0B),
          items: hobbyLabels,
          emptyText: 'No hobbies listed yet.',
        ),
        const SizedBox(height: 14),
        _TagSectionCard(
          title: 'Likes',
          icon: Icons.thumb_up_alt_outlined,
          accentColor: const Color(0xFF10B981),
          items: person.likes,
          emptyText: 'No likes listed yet.',
        ),
        const SizedBox(height: 14),
        _TagSectionCard(
          title: 'Dislikes',
          icon: Icons.thumb_down_alt_outlined,
          accentColor: const Color(0xFFF43F5E),
          items: person.dislikes,
          emptyText: 'No dislikes listed yet.',
        ),
        if (person.skills.isNotEmpty) ...[
          const SizedBox(height: 14),
          _TagSectionCard(
            title: 'Skills',
            icon: Icons.bolt_outlined,
            accentColor: const Color(0xFF818CF8),
            items: person.skills,
            emptyText: '',
          ),
        ],
      ],
    );
  }
}

class _IntroCard extends StatelessWidget {
  final PersonProfile person;

  const _IntroCard({required this.person});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131A29),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF212E48)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Intro',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          _IntroRow(icon: Icons.work_outline, text: '${person.profession} at ${person.company}'),
          const SizedBox(height: 10),
          _IntroRow(icon: Icons.school_outlined, text: person.education),
          const SizedBox(height: 10),
          _IntroRow(icon: Icons.location_on_outlined, text: 'Lives in ${person.locationMentioned}'),
          if (person.languages.isNotEmpty) ...[
            const SizedBox(height: 10),
            _IntroRow(icon: Icons.language_outlined, text: 'Speaks ${person.languages.join(', ')}'),
          ],
          if (person.relationshipStatusContext.isNotEmpty) ...[
            const SizedBox(height: 10),
            _IntroRow(icon: Icons.people_outline, text: person.relationshipStatusContext),
          ],
          if (person.platformBadges.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: person.platformBadges.map((platform) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D121D),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF212E48)),
                  ),
                  child: Text(
                    platform,
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _IntroRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _IntroRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFFE2E8F0), height: 1.35),
          ),
        ),
      ],
    );
  }
}

class _TagSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accentColor;
  final List<String> items;
  final String emptyText;

  const _TagSectionCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.items,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131A29),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF212E48)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accentColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const Spacer(),
              if (items.isNotEmpty)
                Text(
                  '${items.length}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: accentColor),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text(
              emptyText,
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items.map((item) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: accentColor.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFF8FAFC),
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _InterestsTab extends StatelessWidget {
  final PersonProfile person;
  final ValueChanged<Evidence> onOpenEvidence;

  const _InterestsTab({
    required this.person,
    required this.onOpenEvidence,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TagSectionCard(
          title: 'Hobbies',
          icon: Icons.palette_outlined,
          accentColor: const Color(0xFFF59E0B),
          items: person.hobbies,
          emptyText: 'No hobbies listed yet.',
        ),
        const SizedBox(height: 14),
        _TagSectionCard(
          title: 'Likes',
          icon: Icons.thumb_up_alt_outlined,
          accentColor: const Color(0xFF10B981),
          items: person.likes,
          emptyText: 'No likes listed yet.',
        ),
        const SizedBox(height: 14),
        _TagSectionCard(
          title: 'Dislikes',
          icon: Icons.thumb_down_alt_outlined,
          accentColor: const Color(0xFFF43F5E),
          items: person.dislikes,
          emptyText: 'No dislikes listed yet.',
        ),
        const SizedBox(height: 18),
        const Text(
          'Interests Breakdown',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        if (person.interests.isEmpty)
          const Text(
            'No detailed interest metrics available.',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          )
        else
          ...person.interests.map((interest) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF131A29),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF212E48)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          interest.topic,
                          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          interest.category,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF818CF8)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: interest.scoreRatio,
                      minHeight: 8,
                      backgroundColor: const Color(0xFF0D121D),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${interest.evidenceCount} public references',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                      ),
                      if (interest.evidences.isNotEmpty)
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => onOpenEvidence(interest.evidences.first),
                          child: const Text('View Source', style: TextStyle(fontSize: 12, color: Color(0xFF38BDF8))),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _TimelineTab extends StatelessWidget {
  final PersonProfile person;
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<Evidence> onOpenEvidence;

  const _TimelineTab({
    required this.person,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.onOpenEvidence,
  });

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Work', 'Education', 'Videos', 'Projects'];
    final events = selectedFilter == 'All'
        ? person.timeline
        : person.timeline.where((e) => e.category == selectedFilter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Timeline',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters.map((filter) {
              final selected = selectedFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  onSelected: (_) => onFilterChanged(filter),
                  selectedColor: const Color(0xFF6366F1),
                  backgroundColor: const Color(0xFF131A29),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: selected ? Colors.white : const Color(0xFF94A3B8),
                  ),
                  side: BorderSide(color: selected ? const Color(0xFF818CF8) : const Color(0xFF212E48)),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        if (events.isEmpty)
          const Text(
            'No timeline posts for this filter.',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          )
        else
          ...events.map((event) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF131A29),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF212E48)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${event.platform} • ${event.category}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF38BDF8)),
                      ),
                      Text(
                        event.date,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.title,
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        event.source,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => onOpenEvidence(event.evidence),
                        child: const Text('View Source', style: TextStyle(fontSize: 12, color: Color(0xFF38BDF8))),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _SourcesTab extends StatelessWidget {
  final PersonProfile person;
  final ValueChanged<Evidence> onOpenEvidence;
  final ValueChanged<String> onOpenPerson;

  const _SourcesTab({
    required this.person,
    required this.onOpenEvidence,
    required this.onOpenPerson,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Connected Sources',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 10),
        if (person.identityMatrix.isEmpty)
          const Text(
            'No verified platform records listed.',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          )
        else
          ...person.identityMatrix.map((row) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF131A29),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF212E48)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        row.platform,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        row.username,
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFF38BDF8)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    row.verificationNotes,
                    style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            );
          }),
        if (person.connections.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text(
            'Connections',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 10),
          ...person.connections.map((conn) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF131A29),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF212E48)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF1E293B),
                    child: Text(
                      conn.targetName.isNotEmpty ? conn.targetName[0] : '?',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          conn.targetName,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          conn.sharedContext,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                  if (conn.evidences.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.open_in_new, size: 18, color: Color(0xFF38BDF8)),
                      onPressed: () => onOpenEvidence(conn.evidences.first),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
                      onPressed: () => onOpenPerson(conn.targetPersonId),
                    ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}
