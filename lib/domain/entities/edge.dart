import 'node.dart';
import 'evidence.dart';

enum ConnectionType {
  worksAt,
  studiedAt,
  commonConnection,
  commonEvent,
  commonInterest,
  publicInteraction,
  mentionedIn,
  linkedTo,
  commentsOn,
  collaboratedWith,
  memberOf,
}

extension ConnectionTypeX on ConnectionType {
  String get label {
    switch (this) {
      case ConnectionType.worksAt: return 'Works at';
      case ConnectionType.studiedAt: return 'Studied at';
      case ConnectionType.commonConnection: return 'Common Connection';
      case ConnectionType.commonEvent: return 'Common Event';
      case ConnectionType.commonInterest: return 'Common Interest';
      case ConnectionType.publicInteraction: return 'Public Interaction';
      case ConnectionType.mentionedIn: return 'Mentioned in';
      case ConnectionType.linkedTo: return 'Linked to';
      case ConnectionType.commentsOn: return 'Comments on';
      case ConnectionType.collaboratedWith: return 'Collaborated with';
      case ConnectionType.memberOf: return 'Member of';
    }
  }
}

class Edge {
  final String id;
  final Node source;
  final Node target;
  final ConnectionType type;
  final List<Evidence> evidences;

  const Edge({
    required this.id,
    required this.source,
    required this.target,
    required this.type,
    required this.evidences,
  });
}
