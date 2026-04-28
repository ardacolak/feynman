import 'package:flutter/material.dart';

enum MindMapNodeKind {
  central,
  child,
  support,
  action,
}

class MindMapNodeModel {
  const MindMapNodeModel({
    required this.id,
    required this.label,
    required this.kind,
    required this.position,
    required this.size,
    required this.badgeIcon,
  });

  final String id;
  final String label;
  final MindMapNodeKind kind;
  final Offset position;
  final Size size;
  final IconData badgeIcon;

  Rect get rect => position & size;

  MindMapNodeModel copyWith({
    String? id,
    String? label,
    MindMapNodeKind? kind,
    Offset? position,
    Size? size,
    IconData? badgeIcon,
  }) {
    return MindMapNodeModel(
      id: id ?? this.id,
      label: label ?? this.label,
      kind: kind ?? this.kind,
      position: position ?? this.position,
      size: size ?? this.size,
      badgeIcon: badgeIcon ?? this.badgeIcon,
    );
  }
}

class MindMapEdgeModel {
  const MindMapEdgeModel({
    required this.fromId,
    required this.toId,
  });

  final String fromId;
  final String toId;
}

class MindMapGraphData {
  const MindMapGraphData({
    required this.sceneSize,
    required this.nodes,
    required this.edges,
    required this.initialSelectedNodeId,
  });

  final Size sceneSize;
  final List<MindMapNodeModel> nodes;
  final List<MindMapEdgeModel> edges;
  final String initialSelectedNodeId;
}
