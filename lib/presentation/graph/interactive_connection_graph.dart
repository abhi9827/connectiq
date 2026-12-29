import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/linklens_mock_data.dart';
import '../../domain/entities/evidence.dart';
import '../app/linklens_providers.dart';

enum GraphNodeType {
  centerPerson,
  person,
  company,
  university,
  event,
  project,
  media,
}

class GraphVisualNode {
  final String id;
  final String label;
  final String subtitle;
  final GraphNodeType type;
  final int degree; // 1, 2, 3
  final double angle; // in radians
  final double distance;
  final Evidence? evidence;
  final String evidenceStrength;

  const GraphVisualNode({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.type,
    required this.degree,
    required this.angle,
    required this.distance,
    this.evidence,
    this.evidenceStrength = 'HIGH',
  });
}

class InteractiveConnectionGraph extends ConsumerStatefulWidget {
  final double height;
  final bool isInteractive;

  const InteractiveConnectionGraph({
    super.key,
    this.height = 540,
    this.isInteractive = true,
  });

  @override
  ConsumerState<InteractiveConnectionGraph> createState() => _InteractiveConnectionGraphState();
}

class _InteractiveConnectionGraphState extends ConsumerState<InteractiveConnectionGraph> {
  int _selectedDegreeFilter = 0; // 0 = All, 1 = 1st, 2 = 2nd, 3 = 3rd
  final String _selectedTypeFilter = 'All';
  GraphVisualNode? _selectedNode;
  double _zoomLevel = 1.0;
  Offset _panOffset = Offset.zero;

  late final List<GraphVisualNode> _nodes;

  @override
  void initState() {
    super.initState();
    _initGraphNodes();
  }

  void _initGraphNodes() {
    _nodes = [
      // Center
      const GraphVisualNode(
        id: 'alex_morgan',
        label: 'Alex Morgan',
        subtitle: 'Staff Software Engineer • Nova Labs',
        type: GraphNodeType.centerPerson,
        degree: 0,
        angle: 0,
        distance: 0,
        evidenceStrength: 'PRIMARY',
      ),
      // 1st Degree Nodes
      GraphVisualNode(
        id: 'nova_labs',
        label: 'Nova Labs',
        subtitle: 'Current Employer (2025–Present)',
        type: GraphNodeType.company,
        degree: 1,
        angle: 0.2 * math.pi,
        distance: 120,
        evidence: LinkLensMockData.evNovaLabs,
      ),
      GraphVisualNode(
        id: 'taylor_lee',
        label: 'Taylor Lee',
        subtitle: 'Research Collaborator • Vertex Tech',
        type: GraphNodeType.person,
        degree: 1,
        angle: 0.65 * math.pi,
        distance: 135,
        evidence: LinkLensMockData.evTaylorCollab,
      ),
      GraphVisualNode(
        id: 'f1soft',
        label: 'F1Soft',
        subtitle: 'Past Employer (2022–2024)',
        type: GraphNodeType.company,
        degree: 1,
        angle: 1.1 * math.pi,
        distance: 125,
        evidence: LinkLensMockData.evF1Soft,
      ),
      GraphVisualNode(
        id: 'lincoln_uni',
        label: 'Lincoln University College',
        subtitle: 'Alma Mater (B.S. CS 2021)',
        type: GraphNodeType.university,
        degree: 1,
        angle: 1.55 * math.pi,
        distance: 130,
        evidence: LinkLensMockData.evLincolnUni,
      ),
      GraphVisualNode(
        id: 'jordan_kim',
        label: 'Jordan Kim',
        subtitle: 'Speaker Co-Presenter • Orbit Systems',
        type: GraphNodeType.person,
        degree: 1,
        angle: 1.95 * math.pi,
        distance: 125,
        evidence: LinkLensMockData.evKathmanduConf,
      ),

      // 2nd Degree Nodes
      GraphVisualNode(
        id: 'neural_flutter',
        label: 'NeuralFlutter (GitHub)',
        subtitle: 'Joint OSS Repo • 1.4k Stars',
        type: GraphNodeType.project,
        degree: 2,
        angle: 0.55 * math.pi,
        distance: 210,
        evidence: LinkLensMockData.evTaylorCollab,
      ),
      GraphVisualNode(
        id: 'vertex_tech',
        label: 'Vertex Technologies',
        subtitle: 'Employer of Taylor Lee',
        type: GraphNodeType.company,
        degree: 2,
        angle: 0.8 * math.pi,
        distance: 220,
      ),
      GraphVisualNode(
        id: 'sam_carter',
        label: 'Sam Carter',
        subtitle: 'Cloud Architect • Nova Labs Colleague',
        type: GraphNodeType.person,
        degree: 2,
        angle: 0.3 * math.pi,
        distance: 215,
        evidence: LinkLensMockData.evNovaLabs,
      ),
      GraphVisualNode(
        id: 'kathmandu_tech_conf',
        label: 'Kathmandu Tech Conf 2026',
        subtitle: 'Keynote Panel with Jordan Kim',
        type: GraphNodeType.event,
        degree: 2,
        angle: 1.85 * math.pi,
        distance: 215,
        evidence: LinkLensMockData.evKathmanduConf,
      ),
      GraphVisualNode(
        id: 'orbit_systems',
        label: 'Orbit Systems',
        subtitle: 'Employer of Jordan Kim',
        type: GraphNodeType.company,
        degree: 2,
        angle: 1.7 * math.pi,
        distance: 220,
      ),
      GraphVisualNode(
        id: 'yt_alex_channel',
        label: 'Alex Morgan Tech (YouTube)',
        subtitle: '24 Architecture Videos • 70K Views',
        type: GraphNodeType.media,
        degree: 2,
        angle: 1.3 * math.pi,
        distance: 205,
        evidence: LinkLensMockData.evYouTubeFlutter,
      ),

      // 3rd Degree Nodes
      const GraphVisualNode(
        id: 'stanford_uni',
        label: 'Stanford University',
        subtitle: 'Ph.D. Institution of Taylor Lee',
        type: GraphNodeType.university,
        degree: 3,
        angle: 0.72 * math.pi,
        distance: 290,
      ),
      const GraphVisualNode(
        id: 'fluttercon_berlin',
        label: 'FlutterCon Berlin 2025',
        subtitle: 'International Conference Delegate',
        type: GraphNodeType.event,
        degree: 3,
        angle: 1.25 * math.pi,
        distance: 285,
      ),
      const GraphVisualNode(
        id: 'fintech_nepal_network',
        label: 'Fintech South Asia Network',
        subtitle: 'Alumni Network of F1Soft',
        type: GraphNodeType.project,
        degree: 3,
        angle: 1.05 * math.pi,
        distance: 290,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final activePersonId = ref.watch(activePersonIdProvider);
    final graphAsync = ref.watch(connectionGraphProvider((
      id: activePersonId,
      hops: _selectedDegreeFilter == 0 ? 2 : _selectedDegreeFilter,
    )));

    List<GraphVisualNode> currentNodes = _nodes;
    bool isLive = false;
    if (graphAsync.hasValue && graphAsync.value!.nodes.length > 1) {
      isLive = true;
      final apiNodes = graphAsync.value!.nodes;
      final dynamicNodes = <GraphVisualNode>[];
      final total = apiNodes.length - 1;

      for (int i = 0; i < apiNodes.length; i++) {
        final node = apiNodes[i];
        if (node.hop == 0 || i == 0) {
          dynamicNodes.add(GraphVisualNode(
            id: node.id,
            label: node.label.isNotEmpty ? node.label : node.canonicalName,
            subtitle: node.occupation ?? 'Central Profile Entity',
            type: GraphNodeType.centerPerson,
            degree: 0,
            angle: 0,
            distance: 0,
            evidenceStrength: 'PRIMARY',
          ));
        } else {
          final angle = (i * 2 * math.pi) / math.max(total, 1);
          final deg = node.hop > 0 ? node.hop : 1;
          final dist = deg == 1 ? 130.0 : (deg == 2 ? 210.0 : 285.0);
          dynamicNodes.add(GraphVisualNode(
            id: node.id,
            label: node.label.isNotEmpty ? node.label : node.canonicalName,
            subtitle: node.occupation ?? 'Live Graph Hop',
            type: GraphNodeType.person,
            degree: deg,
            angle: angle,
            distance: dist,
            evidenceStrength: 'HIGH',
          ));
        }
      }
      currentNodes = dynamicNodes;
    }

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: AppTheme.darkCanvas,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background Canvas Grid
            Positioned.fill(
              child: GestureDetector(
                onPanUpdate: widget.isInteractive
                    ? (details) => setState(() => _panOffset += details.delta)
                    : null,
                child: CustomPaint(
                  painter: GraphCanvasPainter(
                    nodes: currentNodes,
                    degreeFilter: _selectedDegreeFilter,
                    typeFilter: _selectedTypeFilter,
                    selectedNodeId: _selectedNode?.id,
                    zoomLevel: _zoomLevel,
                    panOffset: _panOffset,
                  ),
                ),
              ),
            ),

            // Top Header & Controls Overlay
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  // Title & Degree Chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.darkCardBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.hub_outlined, size: 16, color: AppTheme.primaryNeon),
                            const SizedBox(width: 6),
                            const Text('CONNECTION GRAPH', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                            if (isLive) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentEmerald.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text('LIVE API', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.accentEmerald)),
                              ),
                            ],
                          ],
                        ),
                      ),
                      _buildDegreePill(0, 'All Degrees'),
                      _buildDegreePill(1, '1st Degree (Direct)'),
                      _buildDegreePill(2, '2nd Degree (Mutual)'),
                      _buildDegreePill(3, '3rd Degree (Network)'),
                    ],
                  ),

                  // Zoom Controls
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.darkCardBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.zoom_out, size: 18),
                          onPressed: () => setState(() => _zoomLevel = math.max(0.6, _zoomLevel - 0.15)),
                          tooltip: 'Zoom Out',
                        ),
                        Text('${(_zoomLevel * 100).toInt()}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.zoom_in, size: 18),
                          onPressed: () => setState(() => _zoomLevel = math.min(1.8, _zoomLevel + 0.15)),
                          tooltip: 'Zoom In',
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh, size: 18),
                          onPressed: () => setState(() {
                            _zoomLevel = 1.0;
                            _panOffset = Offset.zero;
                            _selectedNode = null;
                          }),
                          tooltip: 'Reset View',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Interactive Node Selector Chips at Bottom
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _nodes.map((node) {
                    final isSelected = _selectedNode?.id == node.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: Icon(
                          _getNodeIcon(node.type),
                          size: 14,
                          color: _getNodeColor(node.type),
                        ),
                        label: Text(node.label),
                        backgroundColor: isSelected
                            ? _getNodeColor(node.type).withValues(alpha: 0.25)
                            : AppTheme.darkCard,
                        side: BorderSide(
                          color: isSelected ? _getNodeColor(node.type) : AppTheme.darkCardBorder,
                          width: isSelected ? 1.5 : 1,
                        ),
                        onPressed: () {
                          setState(() => _selectedNode = node);
                          if (node.evidence != null) {
                            ref.read(activeEvidenceProvider.notifier).state = node.evidence;
                            ref.read(isEvidenceDrawerOpenProvider.notifier).state = true;
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Contextual Node Popup Card if selected
            if (_selectedNode != null)
              Positioned(
                top: 70,
                right: 20,
                child: Container(
                  width: 280,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _getNodeColor(_selectedNode!.type), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.6),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _getNodeColor(_selectedNode!.type).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _selectedNode!.type.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: _getNodeColor(_selectedNode!.type),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 16, color: AppTheme.textMediumEmphasis),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => setState(() => _selectedNode = null),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedNode!.label,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textHighEmphasis),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _selectedNode!.subtitle,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMediumEmphasis),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.hub, size: 14, color: AppTheme.secondaryNeon),
                          const SizedBox(width: 6),
                          Text(
                            _selectedNode!.degree == 0 ? 'Anchor Profile' : 'Degree ${_selectedNode!.degree} Public Link',
                            style: const TextStyle(fontSize: 11, color: AppTheme.secondaryNeon),
                          ),
                        ],
                      ),
                      if (_selectedNode!.evidence != null) ...[
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryNeon,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 36),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const Icon(Icons.shield_outlined, size: 14),
                          label: const Text('View Public Evidence', style: TextStyle(fontSize: 12)),
                          onPressed: () {
                            ref.read(activeEvidenceProvider.notifier).state = _selectedNode!.evidence;
                            ref.read(isEvidenceDrawerOpenProvider.notifier).state = true;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDegreePill(int degree, String label) {
    final isSelected = _selectedDegreeFilter == degree;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _selectedDegreeFilter = degree);
      },
    );
  }

  static Color _getNodeColor(GraphNodeType type) {
    switch (type) {
      case GraphNodeType.centerPerson:
        return AppTheme.primaryNeon;
      case GraphNodeType.person:
        return AppTheme.secondaryNeon;
      case GraphNodeType.company:
        return AppTheme.accentViolet;
      case GraphNodeType.university:
        return AppTheme.accentEmerald;
      case GraphNodeType.event:
        return AppTheme.accentAmber;
      case GraphNodeType.project:
        return const Color(0xFF14B8A6);
      case GraphNodeType.media:
        return AppTheme.accentRose;
    }
  }

  static IconData _getNodeIcon(GraphNodeType type) {
    switch (type) {
      case GraphNodeType.centerPerson:
      case GraphNodeType.person:
        return Icons.person;
      case GraphNodeType.company:
        return Icons.business;
      case GraphNodeType.university:
        return Icons.school;
      case GraphNodeType.event:
        return Icons.event;
      case GraphNodeType.project:
        return Icons.code;
      case GraphNodeType.media:
        return Icons.play_circle_outline;
    }
  }
}

class GraphCanvasPainter extends CustomPainter {
  final List<GraphVisualNode> nodes;
  final int degreeFilter;
  final String typeFilter;
  final String? selectedNodeId;
  final double zoomLevel;
  final Offset panOffset;

  GraphCanvasPainter({
    required this.nodes,
    required this.degreeFilter,
    required this.typeFilter,
    required this.selectedNodeId,
    required this.zoomLevel,
    required this.panOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2) + panOffset;

    // Background Orbit Rings for Degrees
    final ringPaint = Paint()
      ..color = AppTheme.darkCardBorder.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final ringRaii = [125.0 * zoomLevel, 215.0 * zoomLevel, 290.0 * zoomLevel];
    for (int i = 0; i < ringRaii.length; i++) {
      canvas.drawCircle(center, ringRaii[i], ringPaint);
    }

    // Draw Connective Edges from Center or parent
    final edgePaint = Paint()
      ..color = AppTheme.primaryNeon.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final node in nodes) {
      if (node.degree == 0) continue;
      if (degreeFilter > 0 && node.degree != degreeFilter) continue;

      final nodePos = _getNodeOffset(center, node);
      final isHighlighted = selectedNodeId == node.id;

      if (isHighlighted) {
        final highlightEdge = Paint()
          ..color = AppTheme.secondaryNeon
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0;
        canvas.drawLine(center, nodePos, highlightEdge);
      } else {
        canvas.drawLine(center, nodePos, edgePaint);
      }
    }

    // Draw Nodes
    for (final node in nodes) {
      if (node.degree > 0 && degreeFilter > 0 && node.degree != degreeFilter) continue;

      final nodePos = _getNodeOffset(center, node);
      final isCenter = node.degree == 0;
      final isSelected = selectedNodeId == node.id;
      final radius = isCenter ? 26.0 * zoomLevel : 16.0 * zoomLevel;

      // Glow effect for selected or center
      if (isCenter || isSelected) {
        final glowPaint = Paint()
          ..color = (isCenter ? AppTheme.primaryNeon : AppTheme.secondaryNeon).withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
        canvas.drawCircle(nodePos, radius + 6, glowPaint);
      }

      // Outer Circle
      final nodeFill = Paint()
        ..color = AppTheme.darkCard
        ..style = PaintingStyle.fill;
      canvas.drawCircle(nodePos, radius, nodeFill);

      final nodeBorder = Paint()
        ..color = isSelected ? Colors.white : _InteractiveConnectionGraphState._getNodeColor(node.type)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 2.5 : 1.8;
      canvas.drawCircle(nodePos, radius, nodeBorder);

      // Node Label Text
      final textSpan = TextSpan(
        text: node.label,
        style: TextStyle(
          color: isSelected ? Colors.white : AppTheme.textHighEmphasis,
          fontSize: isCenter ? 12 : 10,
          fontWeight: isCenter ? FontWeight.w800 : FontWeight.w600,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(nodePos.dx - (textPainter.width / 2), nodePos.dy + radius + 4),
      );
    }
  }

  Offset _getNodeOffset(Offset center, GraphVisualNode node) {
    if (node.degree == 0) return center;
    final r = node.distance * zoomLevel;
    final x = center.dx + r * math.cos(node.angle);
    final y = center.dy + r * math.sin(node.angle);
    return Offset(x, y);
  }

  @override
  bool shouldRepaint(covariant GraphCanvasPainter oldDelegate) {
    return oldDelegate.degreeFilter != degreeFilter ||
        oldDelegate.selectedNodeId != selectedNodeId ||
        oldDelegate.zoomLevel != zoomLevel ||
        oldDelegate.panOffset != panOffset;
  }
}
