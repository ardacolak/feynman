import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/mind_map_models.dart';

const Color _kConnectorChild = Color(0xFFFFA7B8);
const Color _kConnectorSupport = Color(0xFFB39BFF);
const Color _kConnectorAction = Color(0xFF82D89C);
const Color _kConnectorActive = Color(0xFF9F86FF);

class MindMapConnectorPainter extends CustomPainter {
  const MindMapConnectorPainter({
    required this.nodes,
    required this.edges,
    required this.selectedNodeId,
    required this.draggedNodeId,
  });

  final Map<String, MindMapNodeModel> nodes;
  final List<MindMapEdgeModel> edges;
  final String? selectedNodeId;
  final String? draggedNodeId;

  @override
  void paint(Canvas canvas, Size size) {
    for (final edge in edges) {
      final from = nodes[edge.fromId];
      final to = nodes[edge.toId];
      if (from == null || to == null) continue;

      final start = _anchorPoint(from.rect, to.rect);
      final end = _anchorPoint(to.rect, from.rect);
      final curve = _connectorPath(start, end);
      final isDragged =
          draggedNodeId == edge.fromId || draggedNodeId == edge.toId;
      final isActive = isDragged ||
          selectedNodeId == edge.fromId ||
          selectedNodeId == edge.toId;
      final color = isActive ? _kConnectorActive : _connectorColor(to.kind);

      final glow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isActive ? 7.5 : 5.5
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: isActive ? 0.16 : 0.10);
      canvas.drawPath(curve, glow);

      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isActive ? 2.35 : 1.7
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: isActive ? 0.92 : 0.84);

      if (isDragged) {
        _drawDashedPath(canvas, curve, line);
      } else {
        canvas.drawPath(curve, line);
      }
    }
  }

  Offset _anchorPoint(Rect source, Rect target) {
    final delta = target.center - source.center;
    if (delta.dx.abs() > delta.dy.abs()) {
      return delta.dx >= 0 ? source.centerRight : source.centerLeft;
    }
    return delta.dy >= 0 ? source.bottomCenter : source.topCenter;
  }

  Path _connectorPath(Offset start, Offset end) {
    final delta = end - start;
    final controlDistance = math.max(42.0, delta.distance * 0.32);
    final horizontal = delta.dx.abs() > delta.dy.abs();
    final firstControl = horizontal
        ? Offset(start.dx + (delta.dx.sign * controlDistance), start.dy)
        : Offset(start.dx, start.dy + (delta.dy.sign * controlDistance));
    final secondControl = horizontal
        ? Offset(end.dx - (delta.dx.sign * controlDistance), end.dy)
        : Offset(end.dx, end.dy - (delta.dy.sign * controlDistance));

    return Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        firstControl.dx,
        firstControl.dy,
        secondControl.dx,
        secondControl.dy,
        end.dx,
        end.dy,
      );
  }

  Color _connectorColor(MindMapNodeKind kind) {
    switch (kind) {
      case MindMapNodeKind.central:
        return _kConnectorSupport;
      case MindMapNodeKind.child:
        return _kConnectorChild;
      case MindMapNodeKind.support:
        return _kConnectorSupport;
      case MindMapNodeKind.action:
        return _kConnectorAction;
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + 10, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += 16;
      }
    }
  }

  @override
  bool shouldRepaint(covariant MindMapConnectorPainter oldDelegate) {
    return oldDelegate.nodes != nodes ||
        oldDelegate.edges != edges ||
        oldDelegate.selectedNodeId != selectedNodeId ||
        oldDelegate.draggedNodeId != draggedNodeId;
  }
}
