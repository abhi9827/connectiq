import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../app/linklens_providers.dart';
import '../../common/glass_card.dart';

class PrivacyCenterScreen extends ConsumerStatefulWidget {
  const PrivacyCenterScreen({super.key});

  @override
  ConsumerState<PrivacyCenterScreen> createState() => _PrivacyCenterScreenState();
}

class _PrivacyCenterScreenState extends ConsumerState<PrivacyCenterScreen> {
  final TextEditingController _removalUrlController = TextEditingController();
  bool _removalSubmitted = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _removalUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleDelistRequest() async {
    final target = _removalUrlController.text.trim();
    if (target.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await ref.read(linklensRepositoryProvider).submitPrivacyRequest(
            requestType: 'delist',
            targetType: 'person',
            targetId: target,
            description: 'User requested delisting via Privacy Center',
          );
      if (mounted) {
        setState(() {
          _removalSubmitted = true;
          _isSubmitting = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit request: $e'),
            backgroundColor: AppTheme.accentRose,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final policyAsync = ref.watch(privacyPolicyProvider);

    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      appBar: AppBar(
        title: const Text('Privacy Center & Transparency', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            tooltip: 'Reload Privacy Policy',
            onPressed: () => ref.refresh(privacyPolicyProvider),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Prominent Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accentEmerald.withValues(alpha: 0.15),
                      AppTheme.secondaryNeon.withValues(alpha: 0.15),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.accentEmerald.withValues(alpha: 0.4), width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.accentEmerald.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.verified_user, color: AppTheme.accentEmerald, size: 28),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text(
                            'LINKLENS NEVER REVEALS PRIVATE INFORMATION.',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                              color: AppTheme.textHighEmphasis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'LINKLENS operates exclusively on publicly accessible web pages, official developer APIs, and user-submitted data. We enforce zero surveillance, zero private message extraction, zero live location tracking, and zero facial recognition.',
                      style: TextStyle(fontSize: 14, color: AppTheme.textMediumEmphasis, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Side-by-side What We Collect vs What We NEVER Collect
              policyAsync.when(
                data: (policy) {
                  final allowedItems = policy.allowedData.isNotEmpty
                      ? policy.allowedData
                      : [
                          'Public developer portfolios & blogs',
                          'Authorized public API responses',
                          'Public conference & speaker schedules',
                          'Publicly listed open-source repositories',
                          'Public YouTube video metadata & talk summaries',
                          'User-provided context and verification links',
                        ];

                  final prohibitedItems = policy.prohibitedActions.isNotEmpty
                      ? policy.prohibitedActions
                      : [
                          'No private messages or chat logs',
                          'No password-protected or restricted content',
                          'No hidden followers or private friends lists',
                          'No real-time GPS or precise live location',
                          'No facial recognition or biometric scanning',
                          'No deleted or retracted social media posts',
                        ];

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // What we collect
                      Expanded(
                        child: GlassCard(
                          borderColor: AppTheme.accentEmerald.withValues(alpha: 0.3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentEmerald.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.check_circle_outline, color: AppTheme.accentEmerald, size: 20),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text('WHAT WE COLLECT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.accentEmerald)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              ...allowedItems.map((item) => _buildCollectionItem(item)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // What we NEVER collect
                      Expanded(
                        child: GlassCard(
                          borderColor: AppTheme.accentRose.withValues(alpha: 0.3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentRose.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.block, color: AppTheme.accentRose, size: 20),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text('WHAT WE NEVER COLLECT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.accentRose)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              ...prohibitedItems.map((item) => _buildCollectionItem(item, isProhibited: true)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, stack) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GlassCard(
                        borderColor: AppTheme.accentEmerald.withValues(alpha: 0.3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentEmerald.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.check_circle_outline, color: AppTheme.accentEmerald, size: 20),
                                ),
                                const SizedBox(width: 10),
                                const Text('WHAT WE COLLECT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.accentEmerald)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildCollectionItem('Public developer portfolios & blogs'),
                            _buildCollectionItem('Authorized public API responses'),
                            _buildCollectionItem('Public conference & speaker schedules'),
                            _buildCollectionItem('Publicly listed open-source repositories'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GlassCard(
                        borderColor: AppTheme.accentRose.withValues(alpha: 0.3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentRose.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.block, color: AppTheme.accentRose, size: 20),
                                ),
                                const SizedBox(width: 10),
                                const Text('WHAT WE NEVER COLLECT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.accentRose)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildCollectionItem('No private messages or chat logs', isProhibited: true),
                            _buildCollectionItem('No password-protected or restricted content', isProhibited: true),
                            _buildCollectionItem('No hidden followers or private friends lists', isProhibited: true),
                            _buildCollectionItem('No facial recognition or biometric scanning', isProhibited: true),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Public vs Private Principles & Terminology
              const Text('Cautious Attribution & Terminology Policy', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'To prevent misleading or invasive deductions, LINKLENS adheres to strict cautious terminology:',
                      style: TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis),
                    ),
                    const SizedBox(height: 14),
                    _buildTerminologyComparison('Inferred relationship (e.g. "They are dating")', '"Publicly stated relationship" / "Public association"'),
                    _buildTerminologyComparison('Live location (e.g. "Currently in Kathmandu")', '"Publicly mentioned location (June 2026 conference talk)"'),
                    _buildTerminologyComparison('Inferred viewing habit (e.g. "Currently watching Interstellar")', '"Publicly mentioned film in YouTube devlog"'),
                    _buildTerminologyComparison('Facial comparison score', 'Strictly prohibited; only verified usernames & backlinks evaluated'),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Opt-Out & Profile Removal Request
              const Text('Public Profile Removal / Opt-Out Request', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Anyone with a publicly indexed profile can request immediate delisting from LINKLENS search indices. Verification requests are processed within 24 hours.',
                      style: TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    if (_removalSubmitted) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.accentEmerald.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.accentEmerald.withValues(alpha: 0.3)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle, color: AppTheme.accentEmerald),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Opt-out request submitted successfully to server. Delisting queue initiated.',
                                style: TextStyle(color: AppTheme.accentEmerald, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _removalUrlController,
                              style: const TextStyle(color: AppTheme.textHighEmphasis, fontSize: 13),
                              decoration: const InputDecoration(
                                hintText: 'Enter your profile URL or handle (e.g. https://alexmorgan.dev)...',
                                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentRose,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: _isSubmitting ? null : _handleDelistRequest,
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Text('Request Delisting'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCollectionItem(String text, {bool isProhibited = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isProhibited ? Icons.close : Icons.check,
            size: 16,
            color: isProhibited ? AppTheme.accentRose : AppTheme.accentEmerald,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: isProhibited ? AppTheme.textHighEmphasis : AppTheme.textMediumEmphasis,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminologyComparison(String deprecated, String permitted) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.accentRose.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'NEVER USE: $deprecated',
                style: const TextStyle(fontSize: 12, color: AppTheme.accentRose, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Icon(Icons.arrow_forward, size: 16, color: AppTheme.textMediumEmphasis),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.accentEmerald.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'LINKLENS USES: $permitted',
                style: const TextStyle(fontSize: 12, color: AppTheme.accentEmerald, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
