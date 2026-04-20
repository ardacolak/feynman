import 'dart:math' as math;
import 'package:flutter/material.dart';

enum DayNodeType {
  start,
  milestone,
  active,
  today,
  inactive,
  future,
  futureMilestone,
}

class DayPathNode {
  final DateTime date;
  final int dayIndex;
  final DayNodeType type;
  final int studyMinutes;
  final bool hasNotes;
  final bool hasFlashcards;
  final bool hasQuiz;

  const DayPathNode({
    required this.date,
    required this.dayIndex,
    required this.type,
    required this.studyMinutes,
    required this.hasNotes,
    required this.hasFlashcards,
    required this.hasQuiz,
  });

  bool get isMilestone =>
      type == DayNodeType.milestone ||
      type == DayNodeType.futureMilestone ||
      type == DayNodeType.start;

  bool get isCompleted =>
      type == DayNodeType.active ||
      type == DayNodeType.today ||
      type == DayNodeType.milestone ||
      type == DayNodeType.start;

  bool get isToday => type == DayNodeType.today;
  bool get isFuture =>
      type == DayNodeType.future || type == DayNodeType.futureMilestone;
}

class JourneyPath extends StatefulWidget {
  final List<DayPathNode> nodes;

  const JourneyPath({super.key, required this.nodes});

  @override
  State<JourneyPath> createState() => _JourneyPathState();
}

class _JourneyPathState extends State<JourneyPath>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  static const double _itemHeight = 92.0;
  static const double _leftFrac = 0.25;
  static const double _rightFrac = 0.75;
  static const double _centerFrac = 0.5;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  double _xFracFor(int index, DayPathNode node) {
    if (node.isMilestone || node.isToday) return _centerFrac;
    return index.isEven ? _leftFrac : _rightFrac;
  }

  @override
  Widget build(BuildContext context) {
    final nodes = widget.nodes;
    if (nodes.isEmpty) {
      return _EmptyPathState();
    }

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;

      final centers = <Offset>[];
      for (int i = 0; i < nodes.length; i++) {
        final xFrac = _xFracFor(i, nodes[i]);
        centers.add(Offset(
          width * xFrac,
          i * _itemHeight + _itemHeight / 2,
        ));
      }

      final totalHeight = nodes.length * _itemHeight;

      return SizedBox(
        height: totalHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Static path lines — repaints only when nodes list changes
            RepaintBoundary(
              child: CustomPaint(
                size: Size(width, totalHeight),
                painter: _PathLinePainter(centers: centers, nodes: nodes),
              ),
            ),
            // Animated nodes
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (context, _) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: nodes.asMap().entries.map((entry) {
                    final i = entry.key;
                    final node = entry.value;
                    final center = centers[i];
                    return _NodeItem(
                      key: ValueKey('node_$i'),
                      node: node,
                      centerX: center.dx,
                      centerY: center.dy,
                      pulseT: _pulseCtrl.value,
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      );
    });
  }
}

// ─── Positioned node item ──────────────────────────────────────────────────

class _NodeItem extends StatelessWidget {
  final DayPathNode node;
  final double centerX;
  final double centerY;
  final double pulseT;

  const _NodeItem({
    super.key,
    required this.node,
    required this.centerX,
    required this.centerY,
    required this.pulseT,
  });

  double get _nodeSize {
    switch (node.type) {
      case DayNodeType.today:
      case DayNodeType.futureMilestone:
        return 64.0;
      case DayNodeType.milestone:
      case DayNodeType.start:
        return 60.0;
      case DayNodeType.active:
        return 52.0;
      case DayNodeType.inactive:
      case DayNodeType.future:
        return 44.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = _nodeSize;
    return Positioned(
      left: (centerX - size / 2).clamp(0.0, double.infinity),
      top: centerY - size / 2,
      width: size,
      height: size,
      child: _buildNodeWidget(),
    );
  }

  Widget _buildNodeWidget() {
    switch (node.type) {
      case DayNodeType.today:
        return _TodayNode(pulseT: pulseT, dayIndex: node.dayIndex);
      case DayNodeType.active:
        return _ActiveNode(node: node);
      case DayNodeType.milestone:
        return _MilestoneNode(dayIndex: node.dayIndex);
      case DayNodeType.start:
        return const _StartNode();
      case DayNodeType.futureMilestone:
        return _FutureMilestoneNode(dayIndex: node.dayIndex);
      case DayNodeType.future:
        return const _FutureNode();
      case DayNodeType.inactive:
        return _InactiveNode(dayIndex: node.dayIndex);
    }
  }
}

// ─── Node variants ─────────────────────────────────────────────────────────

class _TodayNode extends StatelessWidget {
  final double pulseT;
  final int dayIndex;

  const _TodayNode({required this.pulseT, required this.dayIndex});

  @override
  Widget build(BuildContext context) {
    final scale = 1.0 + math.sin(pulseT * math.pi) * 0.08;
    final glowAlpha = 0.28 + math.sin(pulseT * math.pi) * 0.18;
    return Transform.scale(
      scale: scale,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            colors: [Color(0xFFFFD84D), Color(0xFFFF9F0A)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF9F0A).withValues(alpha: glowAlpha),
              blurRadius: 22,
              spreadRadius: 4,
            ),
          ],
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('⭐', style: TextStyle(fontSize: 22)),
            Text(
              'Bugün',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveNode extends StatelessWidget {
  final DayPathNode node;

  const _ActiveNode({required this.node});

  String get _icon {
    if (node.hasNotes) return '📝';
    if (node.hasFlashcards) return '🃏';
    if (node.hasQuiz) return '📊';
    return '✓';
  }

  @override
  Widget build(BuildContext context) {
    final useIcon = node.hasNotes || node.hasFlashcards || node.hasQuiz;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFF9F0A),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF9F0A).withValues(alpha: 0.3),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: useIcon
            ? Text(_icon, style: const TextStyle(fontSize: 18))
            : const Icon(Icons.check_rounded, color: Colors.white, size: 22),
      ),
    );
  }
}

class _MilestoneNode extends StatelessWidget {
  final int dayIndex;

  const _MilestoneNode({required this.dayIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFFFE566), Color(0xFFFFCD1F)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFCD1F).withValues(alpha: 0.4),
            blurRadius: 12,
            spreadRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🏆', style: TextStyle(fontSize: 20)),
          Text(
            '$dayIndex. Gün',
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _StartNode extends StatelessWidget {
  const _StartNode();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF79C4FF), Color(0xFF46BAFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF46BAFF).withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🚀', style: TextStyle(fontSize: 20)),
          Text(
            'Başlangıç',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _FutureMilestoneNode extends StatelessWidget {
  final int dayIndex;

  const _FutureMilestoneNode({required this.dayIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFF3EFE7),
        border: Border.all(
          color: const Color(0xFFFFCD1F).withValues(alpha: 0.55),
          width: 2.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔒', style: TextStyle(fontSize: 20)),
          Text(
            '$dayIndex. Gün',
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: Color(0xFF8C8C8C),
            ),
          ),
        ],
      ),
    );
  }
}

class _FutureNode extends StatelessWidget {
  const _FutureNode();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFF3EFE7),
        border: Border.all(color: const Color(0xFFE0D8C8), width: 1.5),
      ),
    );
  }
}

class _InactiveNode extends StatelessWidget {
  final int dayIndex;

  const _InactiveNode({required this.dayIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFF3EFE7),
        border: Border.all(color: const Color(0xFFE0D8C8), width: 1.5),
      ),
      child: Center(
        child: Text(
          '$dayIndex',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFFB0A898),
          ),
        ),
      ),
    );
  }
}

// ─── Empty state ────────────────────────────────────────────────────────────

class _EmptyPathState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          Text('🚀', style: TextStyle(fontSize: 40)),
          SizedBox(height: 12),
          Text(
            'Yolculuğun başlamayı bekliyor',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF333333),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'İlk notunu oluştur ve öğrenme yoluna çık!',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF8C8C8C),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Path line painter ──────────────────────────────────────────────────────

class _PathLinePainter extends CustomPainter {
  final List<Offset> centers;
  final List<DayPathNode> nodes;

  const _PathLinePainter({required this.centers, required this.nodes});

  @override
  void paint(Canvas canvas, Size size) {
    if (centers.length < 2) return;

    for (int i = 0; i < centers.length - 1; i++) {
      final from = centers[i];
      final to = centers[i + 1];

      final isLit = nodes[i].isCompleted && nodes[i + 1].isCompleted;

      final paint = Paint()
        ..color = isLit
            ? const Color(0xFFFF9F0A).withValues(alpha: 0.45)
            : const Color(0xFFE0D8C8)
        ..strokeWidth = 3.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final midY = (from.dy + to.dy) / 2;
      final path = Path()
        ..moveTo(from.dx, from.dy)
        ..cubicTo(from.dx, midY, to.dx, midY, to.dx, to.dy);

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_PathLinePainter old) =>
      old.centers.length != centers.length || old.nodes.length != nodes.length;
}
