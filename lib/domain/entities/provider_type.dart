enum ProviderType {
  instagram,
  facebook,
  linkedin,
  youtube,
  reddit,
  x,
  github,
  web,
  manual,
}

extension ProviderTypeX on ProviderType {
  String get displayName {
    switch (this) {
      case ProviderType.instagram:
        return 'Instagram';
      case ProviderType.facebook:
        return 'Facebook';
      case ProviderType.linkedin:
        return 'LinkedIn';
      case ProviderType.youtube:
        return 'YouTube';
      case ProviderType.reddit:
        return 'Reddit';
      case ProviderType.x:
        return 'X';
      case ProviderType.github:
        return 'GitHub';
      case ProviderType.web:
        return 'Web';
      case ProviderType.manual:
        return 'User Provided';
    }
  }
}
