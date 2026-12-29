import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:connectiq/data/mock/mock_engine.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = MockEngine.search(_query);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search person, company, username...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) => setState(() => _query = val),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (context, index) {
                final p = results[index];
                return ListTile(
                  title: Text(p.name),
                  subtitle: Text('\${p.company} • \${p.university}'),
                  onTap: () => context.push('/profile/\${p.id}'),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
