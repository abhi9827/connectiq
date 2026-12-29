import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../graph/interactive_connection_graph.dart';

class FullGraphScreen extends StatelessWidget {
  const FullGraphScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      appBar: AppBar(
        title: const Text('Public Relationship & Context Graph', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
      ),
      body: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MULTI-DEGREE PUBLIC CONNECTION TOPOLOGY',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textLowEmphasis, letterSpacing: 1.0),
              ),
              SizedBox(height: 4),
              Text(
                '1st, 2nd & 3rd Degree Public Graph Exploration',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textHighEmphasis),
              ),
              SizedBox(height: 14),
              Expanded(
                child: InteractiveConnectionGraph(
                  height: double.infinity,
                  isInteractive: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
