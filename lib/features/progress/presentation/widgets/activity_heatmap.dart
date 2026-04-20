import 'package:flutter/material.dart';

class ActivityHeatmap extends StatelessWidget {
  final List<double> intensities;

  const ActivityHeatmap({
    super.key,
    required this.intensities,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const rows = 7;
        final columns = (intensities.length / rows).ceil().clamp(1, 32);
        const gap = 4.0;
        final width = constraints.maxWidth;
        final cell = (width - (columns - 1) * gap) / columns;
        final height = (cell * rows) + ((rows - 1) * gap);

        return SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: _ActivityHeatmapPainter(
              intensities: intensities,
              cellSize: cell,
              gap: gap,
              columns: columns,
              rows: rows,
            ),
          ),
        );
      },
    );
  }
}

class _ActivityHeatmapPainter extends CustomPainter {
  final List<double> intensities;
  final double cellSize;
  final double gap;
  final int columns;
  final int rows;

  _ActivityHeatmapPainter({
    required this.intensities,
    required this.cellSize,
    required this.gap,
    required this.columns,
    required this.rows,
  });

  static const List<Color> _palette = [
    Color(0xFFF1F3F7),
    Color(0xFFDFF2E7),
    Color(0xFFC5E9D5),
    Color(0xFF95D8B6),
    Color(0xFF63C292),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (int i = 0; i < columns * rows; i++) {
      final col = i ~/ rows;
      final row = i % rows;
      final x = col * (cellSize + gap);
      final y = row * (cellSize + gap);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, cellSize, cellSize),
        const Radius.circular(4),
      );

      final intensity =
          i < intensities.length ? intensities[i].clamp(0, 1) : 0.0;
      final bucket = (intensity * (_palette.length - 1)).round();
      paint.color = _palette[bucket];
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ActivityHeatmapPainter oldDelegate) {
    return oldDelegate.intensities != intensities ||
        oldDelegate.cellSize != cellSize ||
        oldDelegate.gap != gap ||
        oldDelegate.columns != columns ||
        oldDelegate.rows != rows;
  }
}
