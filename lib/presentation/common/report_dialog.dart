import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/evidence.dart';
import '../app/linklens_providers.dart';

class ReportCorrectionDialog extends ConsumerStatefulWidget {
  final Evidence? evidence;
  final String? initialSubject;

  const ReportCorrectionDialog({
    super.key,
    this.evidence,
    this.initialSubject,
  });

  static Future<void> show(BuildContext context, {Evidence? evidence, String? initialSubject}) {
    return showDialog(
      context: context,
      builder: (ctx) => ReportCorrectionDialog(evidence: evidence, initialSubject: initialSubject),
    );
  }

  @override
  ConsumerState<ReportCorrectionDialog> createState() => _ReportCorrectionDialogState();
}

class _ReportCorrectionDialogState extends ConsumerState<ReportCorrectionDialog> {
  String _selectedReason = 'Outdated information';
  final TextEditingController _notesController = TextEditingController();
  bool _submitted = false;
  bool _isSubmitting = false;

  final List<String> _reasons = [
    'Incorrect person identity',
    'Outdated information',
    'Wrong public source or link',
    'Incorrect relationship label',
    'Incorrect organization / role',
    'Incorrect photo or media',
    'Other provenance error',
  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) {
      return AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppTheme.darkCardBorder),
        ),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: AppTheme.accentEmerald, size: 28),
            const SizedBox(width: 10),
            const Text('Report Submitted'),
          ],
        ),
        content: const Text(
          'Thank you for contributing to public data accuracy. Our automated audit crawler will re-verify the public source URL and re-index the evidence graph.',
          style: TextStyle(color: AppTheme.textMediumEmphasis, height: 1.5),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryNeon,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      );
    }

    return Dialog(
      backgroundColor: AppTheme.darkCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.darkCardBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.accentRose.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.flag_outlined, color: AppTheme.accentRose, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Report Public Fact Correction',
                        style: TextStyle(
                          color: AppTheme.textHighEmphasis,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppTheme.textMediumEmphasis),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (widget.evidence != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCanvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.darkCardBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.link, size: 16, color: AppTheme.secondaryNeon),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.evidence?.claim ?? widget.evidence?.sourceDescription ?? 'Target Fact',
                          style: const TextStyle(fontSize: 13, color: AppTheme.textHighEmphasis),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              const Text(
                'Reason for Report',
                style: TextStyle(
                  color: AppTheme.textMediumEmphasis,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppTheme.darkCanvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedReason,
                    isExpanded: true,
                    dropdownColor: AppTheme.darkCard,
                    icon: const Icon(Icons.arrow_drop_down, color: AppTheme.textMediumEmphasis),
                    items: _reasons.map((r) {
                      return DropdownMenuItem<String>(
                        value: r,
                        child: Text(r, style: const TextStyle(color: AppTheme.textHighEmphasis, fontSize: 14)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedReason = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Public Reference or Correction Notes',
                style: TextStyle(
                  color: AppTheme.textMediumEmphasis,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                maxLines: 3,
                style: const TextStyle(color: AppTheme.textHighEmphasis, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Provide public URL, updated company role, or context for review...',
                  fillColor: AppTheme.darkCanvas,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.darkCardBorder),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel', style: TextStyle(color: AppTheme.textMediumEmphasis)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryNeon,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send_rounded, size: 16),
                    label: Text(_isSubmitting ? 'Submitting...' : 'Submit Report'),
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            setState(() => _isSubmitting = true);
                            try {
                              await ref.read(linklensRepositoryProvider).submitReport(
                                    targetType: 'person',
                                    targetId: widget.evidence?.id ?? widget.initialSubject ?? 'general_report',
                                    reason: _selectedReason,
                                    description: _notesController.text.trim(),
                                  );
                            } catch (_) {}
                            if (mounted) {
                              setState(() {
                                _isSubmitting = false;
                                _submitted = true;
                              });
                            }
                          },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
