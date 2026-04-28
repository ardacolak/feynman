import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/mind_map_connector_painter.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/mind_map_models.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/mind_map_node.dart';

class MindMapCanvas extends StatelessWidget {
  const MindMapCanvas({
    super.key,
    required this.viewportSize,
    required this.sceneSize,
    required this.transformationController,
    required this.nodes,
    required this.edges,
    required this.selectedNodeId,
    required this.draggedNodeId,
    required this.onNodeTap,
    required this.onNodeDragStart,
    required this.onNodeDragUpdate,
    required this.onNodeDragEnd,
  });

  final Size viewportSize;
  final Size sceneSize;
  final TransformationController transformationController;
  final Map<String, MindMapNodeModel> nodes;
  final List<MindMapEdgeModel> edges;
  final String? selectedNodeId;
  final String? draggedNodeId;
  final ValueChanged<String> onNodeTap;
  final ValueChanged<String> onNodeDragStart;
  final void Function(String nodeId, DragUpdateDetails details)
      onNodeDragUpdate;
  final ValueChanged<String> onNodeDragEnd;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const Key('mindMapScreen'),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF5F6FA),
            Color(0xFFF8F8FC),
          ],
        ),
      ),
      child: ClipRect(
        child: Stack(
          children: [
            const Positioned.fill(
                child: CustomPaint(painter: _CanvasBackdropPainter())),
            Positioned.fill(
              child: InteractiveViewer(
                key: const Key('mindMapViewport'),
                transformationController: transformationController,
                panEnabled: true,
                scaleEnabled: true,
                constrained: false,
                boundaryMargin: const EdgeInsets.all(520),
                minScale: 0.42,
                maxScale: 2.45,
                child: SizedBox(
                  key: const Key('mindMapCanvas'),
                  width: sceneSize.width,
                  height: sceneSize.height,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: MindMapConnectorPainter(
                              nodes: nodes,
                              edges: edges,
                              selectedNodeId: selectedNodeId,
                              draggedNodeId: draggedNodeId,
                            ),
                          ),
                        ),
                      ),
                      ...nodes.values.map((node) {
                        final visibleNode = node;
                        return Positioned(
                          left: visibleNode.position.dx,
                          top: visibleNode.position.dy,
                          child: MindMapNode(
                            node: visibleNode,
                            selected: selectedNodeId == visibleNode.id,
                            dragging: draggedNodeId == visibleNode.id,
                            onTap: () => onNodeTap(visibleNode.id),
                            onPanStart: () => onNodeDragStart(visibleNode.id),
                            onPanUpdate: (details) =>
                                onNodeDragUpdate(visibleNode.id, details),
                            onPanEnd: () => onNodeDragEnd(visibleNode.id),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CanvasBackdropPainter extends CustomPainter {
  const _CanvasBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = const Color(0xFFE7EAF3);
    const spacing = 26.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.1, dotPaint);
      }
    }

    final glowPaint = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0x22A58BFF),
          Color(0x00A58BFF),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.54, size.height * 0.44),
          radius: 230,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.54, size.height * 0.44),
      230,
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
