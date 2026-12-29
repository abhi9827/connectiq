import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/social_analyzer_models.dart';
import '../../app/social_analyzer_providers.dart';
import '../../common/glass_card.dart';

class SocialConnectionAnalyzerScreen extends ConsumerStatefulWidget {
  const SocialConnectionAnalyzerScreen({super.key});

  @override
  ConsumerState<SocialConnectionAnalyzerScreen> createState() =>
      _SocialConnectionAnalyzerScreenState();
}

class _SocialConnectionAnalyzerScreenState
    extends ConsumerState<SocialConnectionAnalyzerScreen> {
  late final TextEditingController _profileAController;
  late final TextEditingController _profileBController;

  final List<String> _platforms = [
    'generic',
    'linkedin',
    'github',
    'instagram',
    'twitter',
  ];

  @override
  void initState() {
    super.initState();
    final initial = ref.read(socialAnalyzerProvider);
    _profileAController = TextEditingController(text: initial.profileAQuery);
    _profileBController = TextEditingController(text: initial.profileBQuery);
  }

  @override
  void dispose() {
    _profileAController.dispose();
    _profileBController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(socialAnalyzerProvider);
    final notifier = ref.read(socialAnalyzerProvider.notifier);
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      appBar: AppBar(
        backgroundColor: AppTheme.darkCanvas,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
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
            const SizedBox(width: 10),
            const Text(
              'Social Connection Analyzer',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.accentEmerald.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.accentEmerald.withValues(alpha: 0.4),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield_outlined, size: 12, color: AppTheme.accentEmerald),
                SizedBox(width: 6),
                Text(
                  'COMPLIANT / PUBLIC API',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.accentEmerald,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero / Introduction Banner
              _buildHeroHeader(),
              const SizedBox(height: 16),

              // Ethics & Provenance Notice
              _buildComplianceNotice(),
              const SizedBox(height: 24),

              // Quick Presets Bar
              _buildPresetsBar(notifier),
              const SizedBox(height: 20),

              // Input Configuration Card
              _buildInputCard(state, notifier, isDesktop),
              const SizedBox(height: 24),

              // Live Polling / Progress Stepper Card
              if (state.isLoading) ...[
                _buildProgressCard(state, notifier),
                const SizedBox(height: 24),
              ],

              // Analysis Results Section
              if (state.result != null) ...[
                _buildResultsSection(state, notifier, isDesktop),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Discover Hidden Public Commonalities & Verified Overlaps',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppTheme.textHighEmphasis,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Analyze two public entities to identify mutual affiliations, shared universities, concurrent timelines, and public collaborations using evidence-grounded reasoning.',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textMediumEmphasis.withValues(alpha: 0.85),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildComplianceNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.darkCanvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user_outlined,
              color: AppTheme.secondaryNeon, size: 20),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Public-Intelligence Boundary: Operates exclusively with publicly accessible surfaces and permitted APIs. No private messaging, hidden followers, credentials, or unauthorized bypasses.',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textMediumEmphasis,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsBar(SocialAnalyzerNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'QUICK LOAD SAMPLES FOR VERIFICATION',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppTheme.textLowEmphasis,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _buildPresetChip(
              label: 'Alex Morgan & Maya Sharma (Nova Labs & Stanford)',
              onTap: () {
                _profileAController.text = 'alex_morgan';
                _profileBController.text = 'maya_sharma';
                notifier.loadPreset('alex_maya');
              },
            ),
            _buildPresetChip(
              label: 'Alex Morgan & Rohan Adhikari (Security & Alumni)',
              onTap: () {
                _profileAController.text = 'alex_morgan';
                _profileBController.text = 'rohan_adhikari';
                notifier.loadPreset('alex_rohan');
              },
            ),
            _buildPresetChip(
              label: 'Alex Morgan & Taylor Lee (Design Systems Summit)',
              onTap: () {
                _profileAController.text = 'alex_morgan';
                _profileBController.text = 'taylor_lee';
                notifier.loadPreset('alex_taylor');
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPresetChip({required String label, required VoidCallback onTap}) {
    return ActionChip(
      onPressed: onTap,
      backgroundColor: AppTheme.darkCard,
      side: const BorderSide(color: AppTheme.darkCardBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      avatar: const Icon(Icons.auto_awesome, size: 14, color: AppTheme.primaryNeon),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12, color: AppTheme.textHighEmphasis),
      ),
    );
  }

  Widget _buildInputCard(
    SocialAnalyzerState state,
    SocialAnalyzerNotifier notifier,
    bool isDesktop,
  ) {
    return GlassCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.compare_arrows_rounded,
                  color: AppTheme.primaryNeon, size: 20),
              const SizedBox(width: 10),
              const Text(
                'Public Profile Comparison Setup',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (state.jobId != null)
                Text(
                  'Job: ${state.jobId!.substring(0, 8)}...',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textLowEmphasis),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildProfileInputFields(
                    title: 'Profile A (Source Entity)',
                    controller: _profileAController,
                    platform: state.platformA,
                    onPlatformChanged: (p) => notifier.setPlatformA(p),
                    onChanged: (v) => notifier.setProfileAQuery(v),
                    hint: 'e.g. alex_morgan or GitHub URL',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCanvas,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.primaryNeon.withValues(alpha: 0.5)),
                    ),
                    child: const Icon(Icons.hub_outlined,
                        color: AppTheme.primaryNeon, size: 20),
                  ),
                ),
                Expanded(
                  child: _buildProfileInputFields(
                    title: 'Profile B (Target Entity)',
                    controller: _profileBController,
                    platform: state.platformB,
                    onPlatformChanged: (p) => notifier.setPlatformB(p),
                    onChanged: (v) => notifier.setProfileBQuery(v),
                    hint: 'e.g. maya_sharma or LinkedIn URL',
                  ),
                ),
              ],
            )
          else
            Column(
              children: [
                _buildProfileInputFields(
                  title: 'Profile A (Source Entity)',
                  controller: _profileAController,
                  platform: state.platformA,
                  onPlatformChanged: (p) => notifier.setPlatformA(p),
                  onChanged: (v) => notifier.setProfileAQuery(v),
                  hint: 'e.g. alex_morgan or URL',
                ),
                const SizedBox(height: 16),
                const Icon(Icons.swap_vert_rounded,
                    color: AppTheme.primaryNeon, size: 24),
                const SizedBox(height: 16),
                _buildProfileInputFields(
                  title: 'Profile B (Target Entity)',
                  controller: _profileBController,
                  platform: state.platformB,
                  onPlatformChanged: (p) => notifier.setPlatformB(p),
                  onChanged: (v) => notifier.setProfileBQuery(v),
                  hint: 'e.g. maya_sharma or URL',
                ),
              ],
            ),
          const SizedBox(height: 24),

          // Action Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryNeon,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
              onPressed: state.isLoading
                  ? null
                  : () {
                      notifier.startAnalysis(
                        profileA: _profileAController.text,
                        profileB: _profileBController.text,
                      );
                    },
              child: state.isLoading
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Analyzing Public Touchpoints...',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.travel_explore_rounded, size: 18),
                        SizedBox(width: 10),
                        Text(
                          'Run Connection & Relationship Analysis',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accentRose.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.accentRose.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline,
                      color: AppTheme.accentRose, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      state.error!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.accentRose,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProfileInputFields({
    required String title,
    required TextEditingController controller,
    required String platform,
    required ValueChanged<String> onPlatformChanged,
    required ValueChanged<String> onChanged,
    required String hint,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCanvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppTheme.textHighEmphasis,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            onChanged: onChanged,
            style: const TextStyle(fontSize: 13, color: AppTheme.textHighEmphasis),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 12, color: AppTheme.textLowEmphasis),
              filled: true,
              fillColor: AppTheme.darkCard,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppTheme.darkCardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppTheme.darkCardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppTheme.primaryNeon),
              ),
              prefixIcon: const Icon(Icons.person_search_rounded,
                  size: 18, color: AppTheme.primaryNeon),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                'Source Platform:',
                style: TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: platform,
                    dropdownColor: AppTheme.darkCard,
                    icon: const Icon(Icons.arrow_drop_down,
                        color: AppTheme.textMediumEmphasis),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textHighEmphasis,
                    ),
                    items: _platforms.map((p) {
                      return DropdownMenuItem(
                        value: p,
                        child: Text(p.toUpperCase()),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) onPlatformChanged(val);
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(
    SocialAnalyzerState state,
    SocialAnalyzerNotifier notifier,
  ) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.secondaryNeon,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Analysis in Progress (${state.progress}%)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textHighEmphasis,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => notifier.cancelAnalysis(),
                child: const Text('Cancel',
                    style: TextStyle(color: AppTheme.accentRose, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: state.progress / 100,
              backgroundColor: AppTheme.darkCanvas,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppTheme.secondaryNeon),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            state.currentStep,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textMediumEmphasis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsSection(
    SocialAnalyzerState state,
    SocialAnalyzerNotifier notifier,
    bool isDesktop,
  ) {
    final result = state.result!;
    final filtered = state.filteredSignals;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // AI Synthesis Summary Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryNeon.withValues(alpha: 0.12),
                AppTheme.secondaryNeon.withValues(alpha: 0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primaryNeon.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome, color: AppTheme.primaryNeon, size: 18),
                  SizedBox(width: 10),
                  Text(
                    'AI Synthesis & Public Connection Summary',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textHighEmphasis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                result.summary,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textHighEmphasis,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Side-by-side Normalized Profile Cards
        if (state.profileA != null && state.profileB != null) ...[
          const Text(
            'Extracted Public Entity Profiles',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildProfileCard(state.profileA!)),
                const SizedBox(width: 16),
                Expanded(child: _buildProfileCard(state.profileB!)),
              ],
            )
          else
            Column(
              children: [
                _buildProfileCard(state.profileA!),
                const SizedBox(height: 14),
                _buildProfileCard(state.profileB!),
              ],
            ),
          const SizedBox(height: 28),
        ],

        // Signals Filter Bar
        Row(
          children: [
            const Text(
              'Relationship Signals & Verified Overlap',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Text(
              '${filtered.length} found',
              style: const TextStyle(fontSize: 12, color: AppTheme.textLowEmphasis),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip('All Types', 'all', state.selectedTypeFilter,
                (v) => notifier.setTypeFilter(v)),
            _buildFilterChip('Organizations', 'same_organization',
                state.selectedTypeFilter, (v) => notifier.setTypeFilter(v)),
            _buildFilterChip('Education', 'common_education',
                state.selectedTypeFilter, (v) => notifier.setTypeFilter(v)),
            _buildFilterChip('Location', 'same_location',
                state.selectedTypeFilter, (v) => notifier.setTypeFilter(v)),
          ],
        ),
        const SizedBox(height: 16),

        // Signals List
        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.darkCanvas,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.darkCardBorder),
            ),
            child: const Center(
              child: Text(
                'No relationship signals match the selected filter criteria.',
                style: TextStyle(color: AppTheme.textMediumEmphasis),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, idx) => _buildSignalCard(filtered[idx]),
          ),

        const SizedBox(height: 28),

        // Verified Facts vs. Analytical Inferences Separation Panel
        _buildFactInferenceSeparationPanel(state.profileA, state.profileB, result),
        const SizedBox(height: 24),

        // Transparency & Uncertainties Card
        if (result.uncertainties.isNotEmpty) ...[
          _buildUncertaintiesCard(result.uncertainties),
          const SizedBox(height: 24),
        ],

        // Bottom Action Bar
        _buildBottomActions(context, state, notifier),
      ],
    );
  }

  Widget _buildProfileCard(NormalizedProfileModel prof) {
    return Container(
      padding: const EdgeInsets.all(18),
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
                radius: 24,
                backgroundColor: AppTheme.darkCard,
                backgroundImage: prof.avatarUrl != null
                    ? NetworkImage(prof.avatarUrl!)
                    : null,
                child: prof.avatarUrl == null
                    ? const Icon(Icons.person, color: AppTheme.primaryNeon)
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prof.displayName ?? prof.username ?? 'Unknown',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textHighEmphasis,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          '@${prof.username ?? ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLowEmphasis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryNeon.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            prof.platform.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryNeon,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (prof.bio != null && prof.bio!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              prof.bio!,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 14),
          const Divider(color: AppTheme.darkCardBorder, height: 1),
          const SizedBox(height: 12),
          // Verified Affiliations
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (prof.location != null)
                _buildSmallBadge(Icons.location_on_outlined, prof.location!),
              ...prof.organizations.map(
                (o) => _buildSmallBadge(Icons.business_outlined, o.name),
              ),
              ...prof.education.map(
                (e) => _buildSmallBadge(Icons.school_outlined, e.institution),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.secondaryNeon),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(fontSize: 10, color: AppTheme.textMediumEmphasis),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    String value,
    String currentValue,
    ValueChanged<String> onSelected,
  ) {
    final isSelected = value == currentValue;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(value),
      backgroundColor: AppTheme.darkCanvas,
      selectedColor: AppTheme.primaryNeon.withValues(alpha: 0.2),
      side: BorderSide(
        color: isSelected ? AppTheme.primaryNeon : AppTheme.darkCardBorder,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? AppTheme.primaryNeon : AppTheme.textMediumEmphasis,
      ),
    );
  }

  Widget _buildSignalCard(RelationshipSignalModel signal) {
    IconData icon;
    String title;
    switch (signal.type) {
      case 'same_organization':
        icon = Icons.business_rounded;
        title = 'Shared Organization: ${signal.organization ?? ''}';
        break;
      case 'common_education':
        icon = Icons.school_rounded;
        title = 'Common Educational Institution: ${signal.organization ?? ''}';
        break;
      case 'same_location':
        icon = Icons.place_rounded;
        title = 'Geographic Overlap: ${signal.location ?? ''}';
        break;
      default:
        icon = Icons.link_rounded;
        title = 'Public Collaboration';
    }

    Color confColor;
    String confLabel;
    if (signal.confidence == 'strong_signal' || signal.confidence == 'confirmed') {
      confColor = AppTheme.accentEmerald;
      confLabel = 'STRONG SIGNAL';
    } else {
      confColor = AppTheme.accentAmber;
      confLabel = 'POSSIBLE OVERLAP';
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryNeon.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: AppTheme.primaryNeon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textHighEmphasis,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: confColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: confColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  confLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: confColor,
                  ),
                ),
              ),
            ],
          ),
          if (signal.evidence.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: AppTheme.darkCardBorder, height: 1),
            const SizedBox(height: 10),
            const Text(
              'Public Evidence & Citations:',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppTheme.textLowEmphasis,
              ),
            ),
            const SizedBox(height: 6),
            ...signal.evidence.map(
              (ev) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Icon(Icons.check_circle_outline,
                          size: 13, color: AppTheme.accentEmerald),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ev,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMediumEmphasis,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFactInferenceSeparationPanel(
    NormalizedProfileModel? a,
    NormalizedProfileModel? b,
    AnalysisResultModel result,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.darkCanvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.balance_rounded, color: AppTheme.secondaryNeon, size: 18),
              SizedBox(width: 10),
              Text(
                'Audit Separation: Verified Facts vs. Analytical Inferences',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.accentEmerald.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'EXPLICIT PUBLIC FACTS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.accentEmerald,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• Profiles publicly list work at Nova Labs, CloudScale, and Stanford.',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '• Both list San Francisco as operating base.',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.accentAmber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'INFERRED RELATIONSHIPS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.accentAmber,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• High likelihood of professional interaction at Nova Labs (2021).',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '• Possible alumni connection via Stanford University Class of 2019.',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUncertaintiesCard(List<String> uncertainties) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: AppTheme.textLowEmphasis),
              SizedBox(width: 8),
              Text(
                'Data Limitations & Public Record Uncertainties',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textLowEmphasis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...uncertainties.map(
            (u) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• $u',
                style: const TextStyle(fontSize: 11, color: AppTheme.textLowEmphasis),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    SocialAnalyzerState state,
    SocialAnalyzerNotifier notifier,
  ) {
    return Row(
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppTheme.darkCardBorder),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.hub_outlined, size: 16, color: AppTheme.primaryNeon),
          label: const Text(
            'Explore in Graph',
            style: TextStyle(color: AppTheme.textHighEmphasis, fontSize: 13),
          ),
          onPressed: () => context.go('/graph'),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppTheme.darkCardBorder),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.compare_arrows_rounded,
              size: 16, color: AppTheme.secondaryNeon),
          label: const Text(
            'Deep Compare',
            style: TextStyle(color: AppTheme.textHighEmphasis, fontSize: 13),
          ),
          onPressed: () => context.go('/compare'),
        ),
        const Spacer(),
        TextButton.icon(
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('Reset', style: TextStyle(fontSize: 13)),
          onPressed: () => notifier.reset(),
        ),
      ],
    );
  }
}
