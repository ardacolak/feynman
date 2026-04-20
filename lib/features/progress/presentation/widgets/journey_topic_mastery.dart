import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';

class JourneyTopicMastery extends StatelessWidget {
  final List<TopicStat> topics;

  const JourneyTopicMastery({super.key, required this.topics});

  @override
  Widget build(BuildContext context) {
    if (topics.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: const Text(
          'Henüz konu verisi yok. Not oluşturarak başla!',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF8C8C8C),
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        itemCount: topics.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) => _TopicCard(topic: topics[i]),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final TopicStat topic;

  const _TopicCard({required this.topic});

  Color get _accentColor {
    if (topic.progressPercent >= 80) return const Color(0xFF33A271);
    if (topic.progressPercent >= 50) return const Color(0xFFFF9F0A);
    return const Color(0xFFE6464D);
  }

  String get _statusLabel {
    if (topic.progressPercent >= 80) return 'Güçlü';
    if (topic.progressPercent >= 50) return 'Gelişiyor';
    return 'Zayıf';
  }

  @override
  Widget build(BuildContext context) {
    final color = _accentColor;
    final progress = (topic.progressPercent / 100.0).clamp(0.0, 1.0);

    return Container(
      width: 122,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x13000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: SizedBox(
              width: 52,
              height: 52,
              child: CustomPaint(
                painter: _RingPainter(progress: progress, color: color),
                child: Center(
                  child: Text(
                    '${topic.progressPercent}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              topic.topic,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _statusLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFF3EFE7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0,
    );

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}
