import 'package:connectiq/data/datasources/mock_provider.dart';
import 'package:connectiq/domain/entities/node.dart';
import 'package:connectiq/domain/entities/provider_type.dart';
import 'package:connectiq/presentation/common/profile_card.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final String id;
  const ProfileScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Mock fetch based on ID
    final Node person = id == 'n_person_a' ? MockProvider.personA : MockProvider.personB;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Unified Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileCard(
              person: person,
              subtitle: '@${person.label.toLowerCase()} • 📍 Location Unknown',
            ),
            const SizedBox(height: 24),
            Text('Cross-Platform Map', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildCrossPlatformMap(context, person),
            const SizedBox(height: 24),
            Text('Why did this person appear?', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildEvidenceList(context, person),
          ],
        ),
      ),
    );
  }

  Widget _buildCrossPlatformMap(BuildContext context, Node person) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _platformBadge(context, ProviderType.linkedin, 'Profile Linked'),
            if (person.id == 'n_person_a')
              _platformBadge(context, ProviderType.youtube, 'Channel'),
            if (person.id == 'n_person_b')
              _platformBadge(context, ProviderType.reddit, 'Active Posts'),
          ],
        ),
      ),
    );
  }

  Widget _platformBadge(BuildContext context, ProviderType type, String detail) {
    return Chip(
      avatar: const Icon(Icons.link, size: 16),
      label: Text('${type.displayName} • $detail'),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
  }

  Widget _buildEvidenceList(BuildContext context, Node person) {
    return Column(
      children: person.evidences.map((evidence) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Icon(
              evidence.quality.name == 'direct' ? Icons.check_circle : Icons.info,
              color: evidence.quality.name == 'direct' ? Colors.green : Colors.blue,
            ),
            title: Text(evidence.sourceDescription),
            subtitle: Text('Source: ${evidence.provider.displayName} • Quality: ${evidence.quality.name.toUpperCase()}'),
            isThreeLine: true,
          ),
        );
      }).toList(),
    );
  }
}
