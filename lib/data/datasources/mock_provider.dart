import '../../domain/entities/edge.dart';
import '../../domain/entities/evidence.dart';
import '../../domain/entities/node.dart';
import '../../domain/entities/provider_type.dart';
import '../../domain/entities/profile_image.dart';

class MockProvider {
  static final Evidence evidenceTechCorp = Evidence(
    id: 'e1',
    sourceDescription: 'Public LinkedIn Profile indicates employment at TechCorp.',
    provider: ProviderType.linkedin,
    retrievedAt: DateTime.now(),
    confidence: 0.95,
    quality: EvidenceQuality.direct,
  );

  static final Evidence evidenceStateUni = Evidence(
    id: 'e2',
    sourceDescription: 'Facebook Public Info lists education at State Uni.',
    provider: ProviderType.facebook,
    retrievedAt: DateTime.now(),
    confidence: 0.85,
    quality: EvidenceQuality.strong,
  );

  static final Node techCorp = Node(
    id: 'n_techcorp',
    type: NodeType.company,
    label: 'TechCorp',
    evidences: [],
  );

  static final Node stateUni = Node(
    id: 'n_stateuni',
    type: NodeType.university,
    label: 'State Uni',
    evidences: [],
  );

  static final ProfileImage aliceImage = ProfileImage(
    id: 'pi1',
    profileId: 'n_person_a',
    provider: ProviderType.linkedin,
    imageUrl: 'https://i.pravatar.cc/300?img=1',
    retrievedAt: DateTime.now(),
    isPrimary: true,
  );

  static final ProfileImage bobImage = ProfileImage(
    id: 'pi2',
    profileId: 'n_person_b',
    provider: ProviderType.reddit,
    imageUrl: 'https://i.pravatar.cc/300?img=11',
    retrievedAt: DateTime.now(),
    isPrimary: true,
  );

  static final Node personA = Node(
    id: 'n_person_a',
    type: NodeType.person,
    label: 'Alice',
    evidences: [evidenceTechCorp, evidenceStateUni],
    image: aliceImage,
  );

  static final Node personB = Node(
    id: 'n_person_b',
    type: NodeType.person,
    label: 'Bob',
    evidences: [evidenceTechCorp],
    image: bobImage,
  );

  static final List<Edge> connections = [
    Edge(
      id: 'edge1',
      source: personA,
      target: techCorp,
      type: ConnectionType.worksAt,
      evidences: [evidenceTechCorp],
    ),
    Edge(
      id: 'edge2',
      source: personB,
      target: techCorp,
      type: ConnectionType.worksAt,
      evidences: [evidenceTechCorp],
    ),
    Edge(
      id: 'edge3',
      source: personA,
      target: stateUni,
      type: ConnectionType.studiedAt,
      evidences: [evidenceStateUni],
    ),
  ];
}
