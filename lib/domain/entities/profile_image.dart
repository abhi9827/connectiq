import 'provider_type.dart';

class ProfileImage {
  final String id;
  final String profileId;
  final ProviderType provider;
  final String imageUrl;
  final String? thumbnailUrl;
  final String? sourceUrl;
  final String visibility;
  final DateTime retrievedAt;
  final bool isPrimary;
  final Map<String, dynamic>? metadata;

  const ProfileImage({
    required this.id,
    required this.profileId,
    required this.provider,
    required this.imageUrl,
    this.thumbnailUrl,
    this.sourceUrl,
    this.visibility = 'public',
    required this.retrievedAt,
    this.isPrimary = false,
    this.metadata,
  });
}
