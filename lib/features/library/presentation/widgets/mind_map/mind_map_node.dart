import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/mind_map_models.dart';

const Color _kCentralNodeColor = Color(0xFFBB9CFF);
const Color _kChildNodeColor = Color(0xFFFFB4C1);
const Color _kSupportNodeColor = Color(0xFFE1D6FF);
const Color _kActionNodeColor = Color(0xFFA7E8B3);
const Color _kNodeTextColor = Color(0xFF1F2937);
const Color _kNodeBorderColor = Color(0xFFE6E7F2);
const Color _kSelectedOutlineColor = Color(0xFF7C63FF);
const Color _kDraggedOutlineColor = Color(0xFF6FD08C);

class MindMapNode extends StatelessWidget {
  const MindMapNode({
    super.key,
    required this.node,
    required this.selected,
    required this.dragging,
    required this.onTap,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

  final MindMapNodeModel node;
  final bool selected;
  final bool dragging;
  final VoidCallback onTap;
  final VoidCallback onPanStart;
  final ValueChanged<DragUpdateDetails> onPanUpdate;
  final VoidCallback onPanEnd;

  @override
  Widget build(BuildContext context) {
    final fillColor = _fillColor(node.kind, selected: selected);
    final textStyle = TextStyle(
      fontSize: node.kind == MindMapNodeKind.central ? 17 : 13,
      height: 1.15,
      fontWeight: node.kind == MindMapNodeKind.central
          ? FontWeight.w800
          : FontWeight.w700,
      color: _kNodeTextColor,
      letterSpacing: -0.18,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onPanStart: (_) => onPanStart(),
      onPanUpdate: onPanUpdate,
      onPanEnd: (_) => onPanEnd(),
      onPanCancel: onPanEnd,
      child: SizedBox(
        key: Key(
            node.id == 'root' ? 'mindMapRootNode' : 'mindMapNode_${node.id}'),
        width: node.size.width,
        height: node.size.height + 14,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: 14,
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color:
                        selected ? _kSelectedOutlineColor : _kNodeBorderColor,
                    width: selected ? 1.8 : 1.1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _shadowColor(fillColor),
                      blurRadius: dragging ? 20 : 18,
                      offset: const Offset(0, 10),
                      spreadRadius: -12,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    if (selected)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            key: Key('mindMapSelectedNode_${node.id}'),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: _kSelectedOutlineColor,
                                width: 1.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (dragging)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            key: Key('mindMapDraggingNode_${node.id}'),
                            painter: _DashedRoundedRectPainter(
                              color: _kDraggedOutlineColor,
                              radius: 18,
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        node.kind == MindMapNodeKind.central ? 18 : 15,
                        16,
                        14,
                      ),
                      child: Center(
                        child: Text(
                          node.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFF0F1F7)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x18000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                    spreadRadius: -6,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(
                node.badgeIcon,
                size: 13,
                color: _badgeIconColor(node.kind),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _fillColor(MindMapNodeKind kind, {required bool selected}) {
    if (selected) return Colors.white;
    switch (kind) {
      case MindMapNodeKind.central:
        return _kCentralNodeColor;
      case MindMapNodeKind.child:
        return _kChildNodeColor;
      case MindMapNodeKind.support:
        return _kSupportNodeColor;
      case MindMapNodeKind.action:
        return _kActionNodeColor;
    }
  }

  Color _badgeIconColor(MindMapNodeKind kind) {
    switch (kind) {
      case MindMapNodeKind.central:
        return const Color(0xFF8E6CFA);
      case MindMapNodeKind.child:
        return const Color(0xFFF56C8F);
      case MindMapNodeKind.support:
        return const Color(0xFF9174F8);
      case MindMapNodeKind.action:
        return const Color(0xFF47B86A);
    }
  }

  Color _shadowColor(Color fillColor) {
    return fillColor.withValues(alpha: dragging ? 0.24 : 0.18);
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect.deflate(1.2), Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + 8, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += 13;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
