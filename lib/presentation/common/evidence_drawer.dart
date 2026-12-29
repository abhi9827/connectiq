import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/evidence.dart';
import '../../domain/entities/provider_type.dart';
import '../app/linklens_providers.dart';
import 'confidence_badge.dart';
import 'report_dialog.dart';

class EvidenceDrawer extends ConsumerWidget {
  final Evidence? evidence;
  final VoidCallback? onClose;

  const EvidenceDrawer({
    super.key,
    this.evidence,
    this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeEv = evidence ?? ref.watch(activeEvidenceProvider);

    if (activeEv == null) {
      return Container(
        width: 380,
        color: AppTheme.darkCanvas,
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: const Icon(Icons.shield_outlined, size: 40, color: AppTheme.textLowEmphasis),
              ),
              const SizedBox(height: 16),
              const Text(
                'Source & Evidence Explorer',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textHighEmphasis),
              ),
              const SizedBox(height: 8),
              const Text(
                'Click any fact, connection chip, or platform badge to inspect its provenance, source URL, and verification confidence.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis, height: 1.5),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: 380,
      decoration: const BoxDecoration(
        color: AppTheme.darkCanvas,
        border: Border(left: BorderSide(color: AppTheme.darkCardBorder, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.darkCardBorder)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryNeon.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.fingerprint_rounded, size: 18, color: AppTheme.primaryNeon),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'PROVENANCE RECORD',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: AppTheme.primaryNeon,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20, color: AppTheme.textMediumEmphasis),
                  onPressed: () {
                    ref.read(activeEvidenceProvider.notifier).state = null;
                    ref.read(isEvidenceDrawerOpenProvider.notifier).state = false;
                    onClose?.call();
                  },
                ),
              ],
            ),
          ),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Confidence Pill
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ConfidenceBadge(level: activeEv.confidenceLevel),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.secondaryNeon.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.secondaryNeon.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          activeEv.visibility.toUpperCase(),
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.secondaryNeon),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Claim Section
                  _buildSectionHeader('CLAIM'),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.darkCardBorder),
                    ),
                    child: Text(
                      activeEv.claim ?? activeEv.sourceDescription,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textHighEmphasis,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Source Section
                  _buildSectionHeader('SOURCE & PLATFORM'),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.darkCardBorder),
                        ),
                        child: const Icon(Icons.public, size: 16, color: AppTheme.secondaryNeon),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeEv.platformName ?? activeEv.provider.displayName,
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textHighEmphasis, fontSize: 13),
                          ),
                          Text(
                            activeEv.evidenceType ?? 'Public Web Record',
                            style: const TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Detailed Evidence Description
                  _buildSectionHeader('EVIDENCE SUMMARY'),
                  const SizedBox(height: 6),
                  Text(
                    activeEv.sourceDescription,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textMediumEmphasis, height: 1.5),
                  ),
                  if (activeEv.confidenceReason != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentEmerald.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.accentEmerald.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 16, color: AppTheme.accentEmerald),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              activeEv.confidenceReason!,
                              style: const TextStyle(fontSize: 12, color: AppTheme.textHighEmphasis, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),

                  // Dates
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionHeader('PUBLISHED'),
                            const SizedBox(height: 4),
                            Text(
                              activeEv.publishedDate ?? 'Verified 2026',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textHighEmphasis, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionHeader('LAST VERIFIED'),
                            const SizedBox(height: 4),
                            Text(
                              '${activeEv.retrievedAt.month}/${activeEv.retrievedAt.year}',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textHighEmphasis, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // URL
                  if (activeEv.sourceUrl != null) ...[
                    _buildSectionHeader('ORIGINAL PUBLIC URL'),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.darkCardBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.link, size: 16, color: AppTheme.secondaryNeon),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              activeEv.sourceUrl!,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.secondaryNeon,
                                decoration: TextDecoration.underline,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Action Buttons
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryNeon,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Open Public Source URL'),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Navigating to public URL: ${activeEv.sourceUrl ?? "Direct source"}')),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accentRose,
                      side: const BorderSide(color: AppTheme.darkCardBorder),
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.flag_outlined, size: 16),
                    label: const Text('Report Incorrect Information'),
                    onPressed: () {
                      ReportCorrectionDialog.show(context, evidence: activeEv);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Strict Privacy Guarantee
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.darkCardBorder),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lock_outline, size: 16, color: AppTheme.accentAmber),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'LINKLENS only indexes publicly disclosed data. Inferred relationships and private communications are strictly excluded.',
                            style: TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppTheme.textLowEmphasis,
        letterSpacing: 0.8,
      ),
    );
  }
}
