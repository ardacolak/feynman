import 'dart:math' as math;

import 'package:flutter/material.dart';

class MiniLineChart extends StatelessWidget {
  final List<double> values;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;

  const MiniLineChart({
    super.key,
    required this.values,
    required this.lineColor,
    required this.fillColor,
    this.gridColor = const Color(0xFFE8EBF3),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MiniLineChartPainter(
        values: values,
        lineColor: lineColor,
        fillColor: fillColor,
        gridColor: gridColor,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _MiniLineChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;

  _MiniLineChartPainter({
    required this.values,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final paintGrid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final y = 18 + ((size.height - 74) * (i / 3));
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintGrid);
    }

    final maxValue = values.reduce(math.max);
    final baselineMax = maxValue <= 0 ? 1.0 : maxValue;

    const left = 26.0;
    final right = size.width - 26;
    const top = 18.0;
    final bottom = size.height - 26;

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? (left + right) / 2
          : left + (right - left) * (i / (values.length - 1));
      final normalized = (values[i] / baselineMax).clamp(0.0, 1.0);
      final y = bottom - (bottom - top) * normalized;
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final mid = Offset(
          (previous.dx + current.dx) / 2, (previous.dy + current.dy) / 2);
      linePath.quadraticBezierTo(previous.dx, previous.dy, mid.dx, mid.dy);
    }
    linePath.lineTo(points.last.dx, points.last.dy);

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, bottom)
      ..lineTo(points.first.dx, bottom)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [fillColor.withOpacity(0.12), fillColor.withOpacity(0.015)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final glowPaint = Paint()
      ..color = lineColor.withOpacity(0.14)
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(linePath, glowPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, linePaint);

    final dotPaint = Paint()..color = lineColor;
    final ringPaint = Paint()..color = Colors.white;
    for (final point in points) {
      canvas.drawCircle(
        point.translate(0, 1.5),
        9,
        Paint()..color = lineColor.withOpacity(0.14),
      );
      canvas.drawCircle(point, 7.6, ringPaint);
      canvas.drawCircle(point, 5.6, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniLineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.gridColor != gridColor;
  }
}
