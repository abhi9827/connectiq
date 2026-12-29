import 'provider_type.dart';

enum EvidenceQuality {
  direct,
  strong,
  moderate,
  weak,
}

enum ConfidenceLevel {
  high,
  medium,
  low,
  unknown,
}

class Evidence {
  final String id;
  final String sourceDescription;
  final String? sourceUrl;
  final ProviderType provider;
  final DateTime retrievedAt;
  final double confidence;
  final EvidenceQuality quality;
  final String visibility;
  final String? claim;
  final String? platformName;
  final String? publishedDate;
  final String? evidenceType;
  final ConfidenceLevel confidenceLevel;
  final String? confidenceReason;

  const Evidence({
    required this.id,
    required this.sourceDescription,
    this.sourceUrl,
    required this.provider,
    required this.retrievedAt,
    required this.confidence,
    required this.quality,
    this.visibility = 'public',
    this.claim,
    this.platformName,
    this.publishedDate,
    this.evidenceType,
    this.confidenceLevel = ConfidenceLevel.high,
    this.confidenceReason,
  });

  String get displayConfidence {
    switch (confidenceLevel) {
      case ConfidenceLevel.high:
        return 'HIGH';
      case ConfidenceLevel.medium:
        return 'MEDIUM';
      case ConfidenceLevel.low:
        return 'LOW';
      case ConfidenceLevel.unknown:
        return 'UNKNOWN';
    }
  }
}
