import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/mind_map_models.dart';

class MindMapGraphBuilder {
  MindMapGraphBuilder._();

  static MindMapGraphData fromNote(LibraryWork note) {
    final fallbackTopics = <String>[
      'Data Measurement',
      'Summary Notes',
      'Documentation',
      'Note Processing',
      'Types of Notes',
      'Communication Style',
      'Easy Takeaways',
      'Organization of Ideas',
      'Timeline of Events',
      'Target Audience',
      'Key Concepts',
    ];

    final uniqueTopics = <String>[
      ..._extractKeyPointTopics(note),
      ..._extractCitationTopics(note.citations),
      ..._extractSummaryTopics(note.summary),
      ..._extractTranscriptTopics(note.transcript),
      ..._extractSourceTopics(note),
      ...fallbackTopics,
    ];

    final topics = _dedupeAndNormalize(uniqueTopics);
    while (topics.length < 11) {
      topics.add('Concept ${topics.length + 1}');
    }

    const sceneSize = Size(1760, 1440);
    const rootPosition = Offset(760, 560);

    final nodes = <MindMapNodeModel>[
      _node(
        id: 'root',
        label: _bestLabel(note.title, fallback: 'Processing Techniques'),
        kind: MindMapNodeKind.central,
        position: rootPosition,
        badgeIcon: Icons.hub_rounded,
      ),
      _node(
        id: 'primary_0',
        label: topics[0],
        kind: MindMapNodeKind.child,
        position: const Offset(710, 330),
        badgeIcon: Icons.insights_rounded,
      ),
      _node(
        id: 'primary_1',
        label: topics[1],
        kind: MindMapNodeKind.child,
        position: const Offset(975, 322),
        badgeIcon: Icons.description_rounded,
      ),
      _node(
        id: 'documentation',
        label: _documentationLabel(note, topics[2]),
        kind: MindMapNodeKind.support,
        position: const Offset(1010, 565),
        badgeIcon: Icons.folder_copy_rounded,
      ),
      _node(
        id: 'support_0',
        label: _bestLabel(
          note.summary,
          fallback: topics[3],
          maxWords: 3,
          maxLength: 26,
        ),
        kind: MindMapNodeKind.support,
        position: const Offset(795, 740),
        badgeIcon: Icons.auto_awesome_rounded,
      ),
      _node(
        id: 'support_1',
        label: topics[4],
        kind: MindMapNodeKind.support,
        position: const Offset(565, 885),
        badgeIcon: Icons.category_rounded,
      ),
      _node(
        id: 'support_2',
        label: topics[5],
        kind: MindMapNodeKind.support,
        position: const Offset(965, 885),
        badgeIcon: Icons.forum_rounded,
      ),
      _node(
        id: 'secondary_0',
        label: topics[6],
        kind: MindMapNodeKind.child,
        position: const Offset(1240, 585),
        badgeIcon: Icons.rocket_launch_rounded,
      ),
      _node(
        id: 'action_0',
        label: topics[7],
        kind: MindMapNodeKind.action,
        position: const Offset(1450, 470),
        badgeIcon: Icons.folder_open_rounded,
      ),
      _node(
        id: 'action_1',
        label: topics[8],
        kind: MindMapNodeKind.action,
        position: const Offset(1415, 965),
        badgeIcon: Icons.event_note_rounded,
      ),
      _node(
        id: 'action_2',
        label: topics[9],
        kind: MindMapNodeKind.action,
        position: const Offset(1085, 1120),
        badgeIcon: Icons.groups_rounded,
      ),
      _node(
        id: 'secondary_1',
        label: topics[10],
        kind: MindMapNodeKind.child,
        position: const Offset(320, 980),
        badgeIcon: Icons.bookmarks_rounded,
      ),
    ];

    const edges = <MindMapEdgeModel>[
      MindMapEdgeModel(fromId: 'root', toId: 'primary_0'),
      MindMapEdgeModel(fromId: 'root', toId: 'primary_1'),
      MindMapEdgeModel(fromId: 'root', toId: 'documentation'),
      MindMapEdgeModel(fromId: 'root', toId: 'support_0'),
      MindMapEdgeModel(fromId: 'root', toId: 'support_1'),
      MindMapEdgeModel(fromId: 'root', toId: 'support_2'),
      MindMapEdgeModel(fromId: 'documentation', toId: 'secondary_0'),
      MindMapEdgeModel(fromId: 'support_2', toId: 'action_0'),
      MindMapEdgeModel(fromId: 'support_2', toId: 'action_1'),
      MindMapEdgeModel(fromId: 'support_2', toId: 'action_2'),
      MindMapEdgeModel(fromId: 'support_1', toId: 'secondary_1'),
    ];

    return MindMapGraphData(
      sceneSize: sceneSize,
      nodes: nodes,
      edges: edges,
      initialSelectedNodeId: 'documentation',
    );
  }

  static MindMapNodeModel _node({
    required String id,
    required String label,
    required MindMapNodeKind kind,
    required Offset position,
    required IconData badgeIcon,
  }) {
    final size = _estimateSize(label, kind);
    return MindMapNodeModel(
      id: id,
      label: label,
      kind: kind,
      position: position,
      size: size,
      badgeIcon: badgeIcon,
    );
  }

  static Size _estimateSize(String label, MindMapNodeKind kind) {
    final textStyle = TextStyle(
      fontSize: kind == MindMapNodeKind.central ? 17 : 13,
      fontWeight:
          kind == MindMapNodeKind.central ? FontWeight.w800 : FontWeight.w700,
      height: 1.15,
      letterSpacing: -0.2,
    );
    const horizontalPadding = 18.0;
    const verticalPadding = 14.0;
    final minWidth = switch (kind) {
      MindMapNodeKind.central => 142.0,
      MindMapNodeKind.action => 126.0,
      MindMapNodeKind.child => 122.0,
      MindMapNodeKind.support => 126.0,
    };
    final maxWidth = switch (kind) {
      MindMapNodeKind.central => 170.0,
      MindMapNodeKind.action => 152.0,
      MindMapNodeKind.child => 146.0,
      MindMapNodeKind.support => 154.0,
    };

    final painter = TextPainter(
      text: TextSpan(text: label, style: textStyle),
      maxLines: 2,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth - (horizontalPadding * 2));

    final width = math.max(
      minWidth,
      math.min(maxWidth, painter.width + (horizontalPadding * 2)),
    );
    final height = math.max(
      kind == MindMapNodeKind.central ? 68.0 : 56.0,
      painter.height + (verticalPadding * 2),
    );
    return Size(width, height);
  }

  static List<String> _extractKeyPointTopics(LibraryWork note) {
    return note.keyPoints
        .map((point) => _bestLabel(point, fallback: ''))
        .where((label) => label.isNotEmpty)
        .toList(growable: false);
  }

  static List<String> _extractCitationTopics(List<SourceCitation> citations) {
    return citations
        .expand((citation) => <String>[
              _bestLabel(citation.label, fallback: ''),
              _bestLabel(citation.snippet, fallback: ''),
            ])
        .where((label) => label.isNotEmpty)
        .toList(growable: false);
  }

  static List<String> _extractSummaryTopics(String summary) {
    if (summary.trim().isEmpty) return const <String>[];
    return summary
        .split(RegExp(r'[.!?]'))
        .map((part) => _bestLabel(part, fallback: ''))
        .where((label) => label.isNotEmpty)
        .toList(growable: false);
  }

  static List<String> _extractTranscriptTopics(String transcript) {
    if (transcript.trim().isEmpty) return const <String>[];
    return transcript
        .split(RegExp(r'[.!?]'))
        .map((part) => _bestLabel(part, fallback: ''))
        .where((label) => label.isNotEmpty)
        .take(4)
        .toList(growable: false);
  }

  static List<String> _extractSourceTopics(LibraryWork note) {
    final topics = <String>[
      _bestLabel(note.source, fallback: ''),
      _bestLabel(note.editableBody, fallback: ''),
    ];
    return topics.where((label) => label.isNotEmpty).toList(growable: false);
  }

  static List<String> _dedupeAndNormalize(List<String> labels) {
    final seen = <String>{};
    final result = <String>[];
    for (final raw in labels) {
      final value = raw.trim();
      if (value.isEmpty) continue;
      final fingerprint = value.toLowerCase();
      if (seen.add(fingerprint)) {
        result.add(value);
      }
    }
    return result;
  }

  static String _documentationLabel(LibraryWork note, String fallback) {
    if (note.citations.isNotEmpty) {
      return _bestLabel(note.citations.first.label, fallback: fallback);
    }
    if (note.source.trim().isNotEmpty) {
      return _bestLabel(note.source, fallback: fallback);
    }
    return _bestLabel('Documentation', fallback: fallback);
  }

  static String _bestLabel(
    String raw, {
    required String fallback,
    int maxWords = 3,
    int maxLength = 24,
  }) {
    final normalized = raw
        .replaceAll(RegExp(r'[_\-\n]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (normalized.isEmpty) return fallback;

    final stripped = normalized
        .replaceAll(RegExp(r'^[\-\*\d\.\)\(]+\s*'), '')
        .replaceAll(RegExp(r'[:;,.]+$'), '')
        .trim();
    if (stripped.isEmpty) return fallback;

    final words = stripped.split(' ');
    final shortWords = words.take(maxWords).toList();
    var compact = shortWords.join(' ');
    if (compact.length > maxLength) {
      compact = compact.substring(0, maxLength - 1).trimRight();
    }
    if (compact.isEmpty) return fallback;
    return compact;
  }
}
