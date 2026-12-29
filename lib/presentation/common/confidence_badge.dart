import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/evidence.dart';

class ConfidenceBadge extends StatelessWidget {
  final ConfidenceLevel level;
  final bool showLabel;
  final double size;

  const ConfidenceBadge({
    super.key,
    required this.level,
    this.showLabel = true,
    this.size = 12,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    IconData icon;

    switch (level) {
      case ConfidenceLevel.high:
        color = AppTheme.accentEmerald;
        label = 'HIGH CONFIDENCE';
        icon = Icons.verified_user;
        break;
      case ConfidenceLevel.medium:
        color = AppTheme.accentAmber;
        label = 'MEDIUM CONFIDENCE';
        icon = Icons.shield_outlined;
        break;
      case ConfidenceLevel.low:
        color = AppTheme.accentRose;
        label = 'LOW CONFIDENCE';
        icon = Icons.warning_amber_rounded;
        break;
      case ConfidenceLevel.unknown:
        color = AppTheme.textLowEmphasis;
        label = 'UNKNOWN';
        icon = Icons.help_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: size, color: color),
          if (showLabel) ...[
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),

    );
  }
}
