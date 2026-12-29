import 'package:connectiq/domain/models/profile_data.dart';

class MockEngine {
  static final List<ProfileData> _profiles = [
    ProfileData(
      id: '1',
      name: 'Person A',
      username: 'person_a',
      company: 'eSewa',
      university: 'University X',
      interests: ['Photography', 'Technology'],
    ),
    ProfileData(
      id: '2',
      name: 'Person B',
      username: 'person_b',
      company: 'eSewa',
      university: 'University Y',
      interests: ['Coffee', 'Travel'],
    ),
  ];

  static List<ProfileData> search(String query) {
    if (query.isEmpty) return _profiles;
    return _profiles.where((p) => 
      p.name.toLowerCase().contains(query.toLowerCase()) || 
      p.company.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }
}
