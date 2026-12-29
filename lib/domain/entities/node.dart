import 'evidence.dart';
import 'profile_image.dart';

enum NodeType {
  person,
  company,
  university,
  event,
  interest,
  content,
}

class Node {
  final String id;
  final NodeType type;
  final String label;
  final List<Evidence> evidences;
  final ProfileImage? image;
  final Map<String, dynamic>? metadata;

  const Node({
    required this.id,
    required this.type,
    required this.label,
    required this.evidences,
    this.image,
    this.metadata,
  });
}
