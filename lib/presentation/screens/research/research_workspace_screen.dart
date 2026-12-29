import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../app/linklens_providers.dart';

class ResearchWorkspaceScreen extends ConsumerStatefulWidget {
  const ResearchWorkspaceScreen({super.key});

  @override
  ConsumerState<ResearchWorkspaceScreen> createState() => _ResearchWorkspaceScreenState();
}

class _ResearchWorkspaceScreenState extends ConsumerState<ResearchWorkspaceScreen> {
  String _activeFilter = 'All';
  String? _selectedNodeId = 'node_1';

  final List<Map<String, dynamic>> _nodes = [
    {
      'id': 'node_1',
      'title': 'Alex Morgan',
      'category': 'Person',
      'subtitle': 'Staff Software Engineer at Nova Labs',
      'tags': ['Flutter', 'OpenFlow', 'Speaker'],
      'note': 'Maintainer of OpenFlow; speaker at Kathmandu Tech Conference 2026.',
      'x': 80.0,
      'y': 60.0,
      'color': AppTheme.primaryNeon,
      'icon': Icons.person,
    },
    {
      'id': 'node_2',
      'title': 'Nova Labs',
      'category': 'Company',
      'subtitle': 'Enterprise Multiplatform & Edge Software',
      'tags': ['Fintech', 'Kathmandu', 'Employer'],
      'note': 'Employs Alex Morgan and Sam Carter; published microservices whitepaper.',
      'x': 380.0,
      'y': 40.0,
      'color': AppTheme.secondaryNeon,
      'icon': Icons.business,
    },
    {
      'id': 'node_3',
      'title': 'Taylor Lee',
      'category': 'Person',
      'subtitle': 'Lead AI Researcher at Vertex Technologies',
      'tags': ['Edge AI', 'Quantization', 'Collaborator'],
      'note': 'Collaborated with Alex on OpenFlow GitHub repo.',
      'x': 100.0,
      'y': 280.0,
      'color': AppTheme.accentViolet,
      'icon': Icons.psychology,
    },
    {
      'id': 'node_4',
      'title': 'OpenFlow Repository',
      'category': 'Project',
      'subtitle': 'vertex-labs/openflow on GitHub',
      'tags': ['Dart', 'WASM', '1.4k Stars'],
      'note': 'Co-developed repository uniting Dart UI with quantized on-device inference.',
      'x': 400.0,
      'y': 250.0,
      'color': AppTheme.accentEmerald,
      'icon': Icons.code,
    },
    {
      'id': 'node_5',
      'title': 'Kathmandu Tech Conf 2026',
      'category': 'Event',
      'subtitle': 'Keynote Stage Session',
      'tags': ['Panel', 'Recorded Session'],
      'note': 'Alex Morgan and Jordan Kim co-presented on UI Systems.',
      'x': 680.0,
      'y': 150.0,
      'color': AppTheme.accentRose,
      'icon': Icons.event,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final workflowState = ref.watch(researchWorkflowProvider);

    final filteredNodes = _nodes.where((n) {
      if (_activeFilter == 'All') return true;
      return (n['category'] as String).toLowerCase() == _activeFilter.toLowerCase();
    }).toList();

    final selectedNode = _nodes.firstWhere(
      (n) => n['id'] == _selectedNodeId,
      orElse: () => _nodes.first,
    );

    return Scaffold(
      backgroundColor: AppTheme.obsidianBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: const BoxDecoration(
                color: AppTheme.darkCanvas,
                border: Border(bottom: BorderSide(color: AppTheme.darkCardBorder)),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          children: [
                            Text(
                              'RESEARCH WORKSPACE',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textHighEmphasis,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.lock_outline, size: 14, color: AppTheme.accentEmerald),
                                SizedBox(width: 4),
                                Text('Private Local Canvas', style: TextStyle(fontSize: 11, color: AppTheme.accentEmerald, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          'Board: Kathmandu Flutter Network • Interactive node canvas & structured intelligence notes',
                          style: TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Action Buttons
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentViolet,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.auto_awesome, size: 16),
                          label: const Text('AI Deep Research'),
                          onPressed: _showStartResearchDialog,
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.secondaryNeon,
                            side: const BorderSide(color: AppTheme.secondaryNeon),
                          ),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add Node / Note'),
                          onPressed: _showAddNodeDialog,
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryNeon,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.file_download_outlined, size: 16),
                          label: const Text('Export Board'),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Research board exported as structured Markdown & GraphML archive.')),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Live Background Research Job Polling Banner (1s timer from FastAPI)
            if (workflowState.isRunning || workflowState.status == ResearchWorkflowStatus.completed)
              _buildLiveResearchBanner(workflowState),

            // Board Metrics Strip (Section 36)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              color: AppTheme.darkCard.withValues(alpha: 0.4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildMetricChip('PEOPLE', '27', Icons.people_outline, AppTheme.primaryNeon),
                    const SizedBox(width: 16),
                    _buildMetricChip('COMPANIES', '8', Icons.business_outlined, AppTheme.secondaryNeon),
                    const SizedBox(width: 16),
                    _buildMetricChip('VIDEOS', '43', Icons.play_circle_outline, AppTheme.accentRose),
                    const SizedBox(width: 16),
                    _buildMetricChip('ARTICLES', '19', Icons.article_outlined, AppTheme.accentEmerald),
                    const SizedBox(width: 16),
                    _buildMetricChip('CONNECTIONS', '76', Icons.hub_outlined, AppTheme.accentViolet),
                    const SizedBox(width: 16),
                    _buildMetricChip('NOTES', '12', Icons.edit_note_outlined, Colors.amber),
                  ],
                ),
              ),
            ),

            // Filters Strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Row(
                children: [
                  const Text('Filter Canvas: ', style: TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Wrap(
                    spacing: 8,
                    children: ['All', 'Person', 'Company', 'Project', 'Event'].map((f) {
                      final isSelected = _activeFilter == f;
                      return FilterChip(
                        label: Text(f),
                        selected: isSelected,
                        onSelected: (val) {
                          setState(() => _activeFilter = f);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // Canvas & Inspector
            Expanded(
              child: Row(
                children: [
                  // Interactive Canvas Area
                  Expanded(
                    flex: 3,
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(24, 0, 12, 24),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCanvas,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.darkCardBorder),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          children: [
                            // Canvas Grid Pattern Background
                            CustomPaint(
                              size: Size.infinite,
                              painter: _GridBackgroundPainter(),
                            ),

                            // Nodes
                            ...filteredNodes.map((node) {
                              final isSelected = node['id'] == _selectedNodeId;
                              final color = node['color'] as Color;

                              return Positioned(
                                left: (node['x'] as double),
                                top: (node['y'] as double),
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() => _selectedNodeId = node['id'] as String);
                                  },
                                  child: Container(
                                    width: 250,
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppTheme.darkCard,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSelected ? color : AppTheme.darkCardBorder,
                                        width: isSelected ? 2.5 : 1.0,
                                      ),
                                      boxShadow: [
                                        if (isSelected)
                                          BoxShadow(
                                            color: color.withValues(alpha: 0.35),
                                            blurRadius: 14,
                                          ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: color.withValues(alpha: 0.2),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Icon(node['icon'] as IconData, size: 16, color: color),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                node['title'] as String,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          node['subtitle'] as String,
                                          style: const TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis),
                                          maxLines: 2,
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 4,
                                          runSpacing: 4,
                                          children: (node['tags'] as List<String>).map((t) {
                                            return Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppTheme.darkCanvas,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                t,
                                                style: const TextStyle(fontSize: 9, color: AppTheme.textLowEmphasis),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Node Inspector & Research Notes
                  Container(
                    width: 340,
                    margin: const EdgeInsets.fromLTRB(0, 0, 24, 24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCanvas,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.darkCardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'NODE INSPECTOR',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryNeon,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (selectedNode['color'] as Color).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                (selectedNode['category'] as String).toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: selectedNode['color'] as Color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          selectedNode['title'] as String,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          selectedNode['subtitle'] as String,
                          style: const TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis),
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 12),
                        const Text(
                          'RESEARCH NOTES & CITATIONS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textLowEmphasis,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.darkCard,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppTheme.darkCardBorder),
                          ),
                          child: Text(
                            selectedNode['note'] as String,
                            style: const TextStyle(fontSize: 13, color: AppTheme.textHighEmphasis, height: 1.45),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'ATTACHED TAGS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textLowEmphasis,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: (selectedNode['tags'] as List<String>).map((tag) {
                            return Chip(
                              label: Text(tag, style: const TextStyle(fontSize: 11)),
                              backgroundColor: AppTheme.darkCard,
                            );
                          }).toList(),
                        ),
                        const Spacer(),
                        if (selectedNode['category'] == 'Person')
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryNeon,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.person, size: 16),
                              label: const Text('Open Full Intelligence Profile'),
                              onPressed: () {
                                context.push('/profile/alex_morgan');
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricChip(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.darkCanvas,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textHighEmphasis)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textLowEmphasis, letterSpacing: 0.5)),
        ],
      ),
    );
  }

  void _showAddNodeDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final titleController = TextEditingController();
        final noteController = TextEditingController();
        String selectedCategory = 'Person';

        return AlertDialog(
          backgroundColor: AppTheme.darkCanvas,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Add Entity or Note to Canvas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Entity Name / Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Research Notes'),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryNeon, foregroundColor: Colors.white),
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  setState(() {
                    _nodes.add({
                      'id': 'node_${DateTime.now().millisecondsSinceEpoch}',
                      'title': titleController.text,
                      'category': selectedCategory,
                      'subtitle': 'User-annotated node',
                      'tags': ['User Note', 'Local'],
                      'note': noteController.text.isNotEmpty ? noteController.text : 'No notes added yet.',
                      'x': 200.0,
                      'y': 150.0,
                      'color': AppTheme.secondaryNeon,
                      'icon': Icons.note_outlined,
                    });
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Add Node'),
            ),
          ],
        );
      },
    );
  }

  void _showStartResearchDialog() {
    final queryController = TextEditingController(text: 'Maya Sharma Kathmandu engineering network');
    String depth = 'standard';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.darkCanvas,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppTheme.darkCardBorder),
          ),
          title: const Row(
            children: [
              Icon(Icons.auto_awesome, color: AppTheme.accentViolet, size: 20),
              SizedBox(width: 8),
              Text('Launch Background Research Job', style: TextStyle(color: AppTheme.textHighEmphasis, fontSize: 16)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Initiates an automated public OSINT synthesis job via FastAPI workers. Polled every second.',
                style: TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: queryController,
                style: const TextStyle(color: AppTheme.textHighEmphasis, fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'Research Target Query',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text('Search Depth: ', style: TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis)),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: depth,
                    dropdownColor: AppTheme.darkCanvas,
                    items: const [
                      DropdownMenuItem(value: 'quick', child: Text('Quick (1-hop)', style: TextStyle(color: Colors.white, fontSize: 12))),
                      DropdownMenuItem(value: 'standard', child: Text('Standard (2-hop)', style: TextStyle(color: Colors.white, fontSize: 12))),
                      DropdownMenuItem(value: 'deep', child: Text('Deep OSINT', style: TextStyle(color: Colors.white, fontSize: 12))),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => depth = val);
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentViolet, foregroundColor: Colors.white),
              onPressed: () {
                final q = queryController.text.trim();
                if (q.isNotEmpty) {
                  ref.read(researchWorkflowProvider.notifier).startResearch(q);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Start Job'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveResearchBanner(ResearchWorkflowState workflowState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1738),
        border: Border(bottom: BorderSide(color: AppTheme.accentViolet.withValues(alpha: 0.5))),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              value: workflowState.isRunning ? null : 1.0,
              color: AppTheme.accentViolet,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          'RESEARCH JOB: ${workflowState.status.name.toUpperCase()}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.accentViolet, letterSpacing: 0.6),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${workflowState.currentStep})',
                          style: const TextStyle(fontSize: 11, color: AppTheme.textMediumEmphasis),
                        ),
                      ],
                    ),
                    Text(
                      '${workflowState.progress}%',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: workflowState.progress / 100.0,
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
                    color: AppTheme.accentViolet,
                    minHeight: 4,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      'Target: "${workflowState.query}"',
                      style: const TextStyle(fontSize: 11, color: AppTheme.textLowEmphasis),
                    ),
                    if (workflowState.isRunning) ...[
                      const SizedBox(width: 8),
                      const Text('• Polling live (1s)', style: TextStyle(fontSize: 10, color: AppTheme.accentEmerald)),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.close, color: AppTheme.textMediumEmphasis, size: 18),
            tooltip: 'Cancel Research Job',
            onPressed: () {
              ref.read(researchWorkflowProvider.notifier).cancelResearch();
            },
          ),
        ],
      ),
    );
  }
}

class _GridBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1.0;

    const spacing = 32.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
