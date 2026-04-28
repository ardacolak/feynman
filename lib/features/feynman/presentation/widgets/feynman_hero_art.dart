import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_illustrations.dart';

class FeynmanPromptHeroBadge extends StatefulWidget {
  const FeynmanPromptHeroBadge({
    super.key,
    this.width = 244,
  });

  final double width;

  @override
  State<FeynmanPromptHeroBadge> createState() => _FeynmanPromptHeroBadgeState();
}

class _FeynmanPromptHeroBadgeState extends State<FeynmanPromptHeroBadge>
    with SingleTickerProviderStateMixin {
  static const bool _disableLoopingAnimations =
      bool.fromEnvironment('FLUTTER_TEST');

  late final AnimationController _orbitController;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
      value: 0.14,
    );
    if (!_disableLoopingAnimations) {
      _orbitController.repeat();
    }
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  Widget _buildBadge(double progress) {
    final image = Image.asset(
      FeynmanIllustrations.hero,
      width: widget.width,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );

    return SizedBox(
      width: widget.width,
      height: widget.width,
      child: Stack(
        alignment: Alignment.center,
        children: [
          image,
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _PromptIntegratedPainter(progress: progress),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_disableLoopingAnimations) {
      return _buildBadge(_orbitController.value);
    }

    return AnimatedBuilder(
      animation: _orbitController,
      builder: (context, _) => _buildBadge(_orbitController.value),
    );
  }
}

Path _promptBackdropPath(Size size) {
  final rect = Rect.fromLTWH(
    size.width * 0.115,
    size.height * 0.12,
    size.width * 0.77,
    size.height * 0.77,
  );

  return Path()
    ..addRRect(
      RRect.fromRectAndCorners(
        rect,
        topLeft: Radius.circular(size.width * 0.26),
        topRight: Radius.circular(size.width * 0.26),
        bottomLeft: Radius.circular(size.width * 0.11),
        bottomRight: Radius.circular(size.width * 0.11),
      ),
    );
}

Path _promptBackdropRingPath(Size size) {
  final backdrop = _promptBackdropPath(size);
  final faceCutout = Path()
    ..addOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.51, size.height * 0.60),
        width: size.width * 0.57,
        height: size.height * 0.48,
      ),
    );
  final bookCutout = Path()
    ..addOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.50, size.height * 0.83),
        width: size.width * 0.42,
        height: size.height * 0.20,
      ),
    );
  final cutout = Path.combine(
    PathOperation.union,
    faceCutout,
    bookCutout,
  );

  return Path.combine(PathOperation.difference, backdrop, cutout);
}

class _PromptIntegratedPainter extends CustomPainter {
  const _PromptIntegratedPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final backdropPath = _promptBackdropPath(size);
    final ringPath = _promptBackdropRingPath(size);
    final bounds = backdropPath.getBounds();
    final spin = progress * math.pi * 2;
    final center = Offset(size.width * 0.5, size.height * 0.49);
    final outerRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.76,
      height: size.height * 0.76,
    );
    final midRect = Rect.fromCenter(
      center: center.translate(0, size.height * 0.01),
      width: size.width * 0.67,
      height: size.height * 0.66,
    );
    final innerRect = Rect.fromCenter(
      center: center.translate(0, size.height * 0.012),
      width: size.width * 0.59,
      height: size.height * 0.58,
    );

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.clipPath(backdropPath);

    final sweepPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(-1 + math.sin(spin * 0.34) * 0.18, -0.95),
        end: const Alignment(1, 0.9),
        colors: [
          Colors.transparent,
          Colors.white.withOpacity(0.10),
          const Color(0xFFE4D1FF).withOpacity(0.05),
          Colors.transparent,
        ],
        stops: const [0.14, 0.42, 0.64, 0.88],
      ).createShader(bounds)
      ..blendMode = BlendMode.softLight;
    canvas.drawRect(bounds.inflate(size.width * 0.04), sweepPaint);

    _drawBlob(
      canvas,
      center: Offset(
        size.width * (0.32 + math.sin(spin * 0.45) * 0.025),
        size.height * (0.28 + math.cos(spin * 0.42) * 0.02),
      ),
      radius: size.width * 0.24,
      colors: [
        Colors.white.withOpacity(0.13),
        const Color(0xFFE7D7FF).withOpacity(0.06),
        Colors.transparent,
      ],
      blendMode: BlendMode.screen,
    );
    _drawBlob(
      canvas,
      center: Offset(
        size.width * (0.72 + math.cos(spin * 0.38) * 0.02),
        size.height * (0.55 + math.sin(spin * 0.44) * 0.025),
      ),
      radius: size.width * 0.26,
      colors: [
        const Color(0xFF7A52E4).withOpacity(0.12),
        Colors.transparent,
      ],
      blendMode: BlendMode.multiply,
    );
    _drawArc(
      canvas,
      rect: Rect.fromCenter(
        center: Offset(size.width * 0.49, size.height * 0.49),
        width: size.width * 0.67,
        height: size.height * 0.61,
      ),
      startTurn: 0.60 + progress * 0.02,
      sweepTurn: 0.54,
      strokeWidth: size.width * 0.028,
      color: Colors.white.withOpacity(0.08),
      blendMode: BlendMode.softLight,
    );
    canvas.restore();

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.clipPath(ringPath);

    _drawBlob(
      canvas,
      center: Offset(
        size.width * (0.26 + math.sin(progress * math.pi * 2 * 0.7) * 0.04),
        size.height * (0.37 + math.cos(progress * math.pi * 2 * 0.55) * 0.03),
      ),
      radius: size.width * 0.18,
      colors: [
        Colors.white.withOpacity(0.22),
        const Color(0xFFE1D0FF).withOpacity(0.10),
        Colors.transparent,
      ],
      blendMode: BlendMode.screen,
    );
    _drawBlob(
      canvas,
      center: Offset(
        size.width * (0.77 + math.cos(progress * math.pi * 2 * 0.62) * 0.03),
        size.height * (0.62 + math.sin(progress * math.pi * 2 * 0.58) * 0.04),
      ),
      radius: size.width * 0.16,
      colors: [
        const Color(0xFF9F7BFF).withOpacity(0.22),
        Colors.transparent,
      ],
      blendMode: BlendMode.overlay,
    );

    _drawArc(
      canvas,
      rect: outerRect,
      startTurn: 0.05 + progress * 0.12,
      sweepTurn: 0.34,
      strokeWidth: size.width * 0.028,
      color: Colors.white.withOpacity(0.14),
      blendMode: BlendMode.screen,
    );
    _drawArc(
      canvas,
      rect: midRect,
      startTurn: 0.39 - progress * 0.10,
      sweepTurn: 0.27,
      strokeWidth: size.width * 0.02,
      color: const Color(0xFFB186FF).withOpacity(0.24),
      blendMode: BlendMode.overlay,
    );
    _drawArc(
      canvas,
      rect: innerRect,
      startTurn: 0.71 + progress * 0.15,
      sweepTurn: 0.18,
      strokeWidth: size.width * 0.012,
      color: Colors.white.withOpacity(0.14),
      blendMode: BlendMode.screen,
    );
    _drawArc(
      canvas,
      rect: midRect.inflate(size.width * 0.02),
      startTurn: 0.82 - progress * 0.14,
      sweepTurn: 0.14,
      strokeWidth: size.width * 0.014,
      color: const Color(0xFFD7BEFF).withOpacity(0.18),
      blendMode: BlendMode.softLight,
    );

    _drawOrbitDot(
      canvas,
      center: center,
      radiusX: size.width * 0.37,
      radiusY: size.height * 0.33,
      turn: 0.14 + progress * 0.12,
      radius: size.width * 0.009,
      color: Colors.white.withOpacity(0.92),
      blendMode: BlendMode.screen,
    );
    _drawOrbitDot(
      canvas,
      center: center,
      radiusX: size.width * 0.29,
      radiusY: size.height * 0.28,
      turn: 0.54 - progress * 0.16,
      radius: size.width * 0.012,
      color: const Color(0xFFF3EAFF).withOpacity(0.86),
      blendMode: BlendMode.screen,
    );
    _drawOrbitDot(
      canvas,
      center: center,
      radiusX: size.width * 0.33,
      radiusY: size.height * 0.3,
      turn: 0.79 + progress * 0.11,
      radius: size.width * 0.007,
      color: Colors.white.withOpacity(0.88),
      blendMode: BlendMode.screen,
    );

    _drawSparkle(
      canvas,
      _ellipsePoint(
        center,
        size.width * 0.31,
        size.height * 0.29,
        0.32 + progress * 0.08,
      ),
      size.width * 0.018,
      progress * math.pi * 2,
      Colors.white.withOpacity(0.62),
      BlendMode.screen,
    );
    _drawSparkle(
      canvas,
      _ellipsePoint(
        center,
        size.width * 0.35,
        size.height * 0.35,
        0.92 - progress * 0.06,
      ),
      size.width * 0.014,
      -progress * math.pi * 2 * 0.8,
      const Color(0xFFEFE1FF).withOpacity(0.54),
      BlendMode.screen,
    );

    canvas.restore();
  }

  void _drawArc(
    Canvas canvas, {
    required Rect rect,
    required double startTurn,
    required double sweepTurn,
    required double strokeWidth,
    required Color color,
    required BlendMode blendMode,
  }) {
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth * 1.75
      ..color = color.withOpacity(0.16)
      ..blendMode = blendMode
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, strokeWidth * 0.7);
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth
      ..color = color
      ..blendMode = blendMode;

    canvas.drawArc(
      rect,
      _turn(startTurn),
      _turn(sweepTurn),
      false,
      glowPaint,
    );
    canvas.drawArc(
      rect,
      _turn(startTurn),
      _turn(sweepTurn),
      false,
      strokePaint,
    );
  }

  void _drawOrbitDot(
    Canvas canvas, {
    required Offset center,
    required double radiusX,
    required double radiusY,
    required double turn,
    required double radius,
    required Color color,
    required BlendMode blendMode,
  }) {
    final point = _ellipsePoint(center, radiusX, radiusY, turn);
    final glowPaint = Paint()
      ..color = color.withOpacity(0.22)
      ..blendMode = blendMode
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 2.6);
    final dotPaint = Paint()
      ..color = color
      ..blendMode = blendMode;

    canvas.drawCircle(point, radius * 2.3, glowPaint);
    canvas.drawCircle(point, radius, dotPaint);
  }

  void _drawSparkle(
    Canvas canvas,
    Offset center,
    double size,
    double rotation,
    Color color,
    BlendMode blendMode,
  ) {
    final glowPaint = Paint()
      ..color = color.withOpacity(0.16)
      ..strokeWidth = size * 0.6
      ..strokeCap = StrokeCap.round
      ..blendMode = blendMode
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size);
    final sparklePaint = Paint()
      ..color = color
      ..strokeWidth = math.max(1.2, size * 0.18)
      ..strokeCap = StrokeCap.round
      ..blendMode = blendMode;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.drawLine(Offset(0, -size), Offset(0, size), glowPaint);
    canvas.drawLine(Offset(-size, 0), Offset(size, 0), glowPaint);
    canvas.drawLine(Offset(0, -size), Offset(0, size), sparklePaint);
    canvas.drawLine(
      Offset(-size * 0.58, 0),
      Offset(size * 0.58, 0),
      sparklePaint,
    );
    canvas.restore();
  }

  void _drawBlob(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required List<Color> colors,
    required BlendMode blendMode,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: colors,
        stops: colors.length == 2 ? const [0.0, 1.0] : const [0.0, 0.52, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..blendMode = blendMode;
    canvas.drawCircle(center, radius, paint);
  }

  Offset _ellipsePoint(
    Offset center,
    double radiusX,
    double radiusY,
    double turn,
  ) {
    final angle = _turn(turn);
    return Offset(
      center.dx + math.cos(angle) * radiusX,
      center.dy + math.sin(angle) * radiusY,
    );
  }

  double _turn(double turn) => turn * math.pi * 2;

  @override
  bool shouldRepaint(covariant _PromptIntegratedPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class FeynmanRaccoonHeroBadge extends StatelessWidget {
  const FeynmanRaccoonHeroBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 172,
      height: 172,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFAA89F8), Color(0xFF8C6CEB)],
          radius: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8F73E8).withOpacity(0.4),
            blurRadius: 0,
            spreadRadius: 13,
          ),
          BoxShadow(
            color: const Color(0xFF8F73E8).withOpacity(0.24),
            blurRadius: 0,
            spreadRadius: 23,
          ),
        ],
      ),
      child: const Center(child: _CuteRaccoon()),
    );
  }
}

class _CuteRaccoon extends StatelessWidget {
  const _CuteRaccoon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 128,
      height: 128,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 8, top: 10, child: _ear()),
          Positioned(right: 8, top: 10, child: _ear()),
          Positioned(
            left: 10,
            right: 10,
            top: 22,
            child: Container(
              height: 84,
              decoration: BoxDecoration(
                color: const Color(0xFFBFAFA2),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: const Color(0xFF5B4C44), width: 3),
              ),
            ),
          ),
          Positioned(
            left: 21,
            right: 21,
            top: 47,
            child: Container(
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFF5D4F47),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(left: 38, top: 55, child: _eye()),
          Positioned(right: 38, top: 55, child: _eye()),
          const Positioned(
            left: 54,
            top: 69,
            child: Icon(
              Icons.favorite_rounded,
              color: Color(0xFFF28E69),
              size: 20,
            ),
          ),
          Positioned(left: 20, top: 72, child: _cheek()),
          Positioned(right: 20, top: 72, child: _cheek()),
        ],
      ),
    );
  }

  Widget _ear() {
    return Container(
      width: 26,
      height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFFBBAA9C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF5B4C44), width: 2.6),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: 12,
          height: 11,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF2B296),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _eye() {
    return Container(
      width: 15,
      height: 15,
      decoration: const BoxDecoration(
        color: Color(0xFF2B2623),
        shape: BoxShape.circle,
      ),
      child: const Align(
        alignment: Alignment(-0.15, -0.2),
        child: SizedBox(
          width: 5.8,
          height: 5.8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFFFEF7EC),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cheek() {
    return Container(
      width: 11,
      height: 8,
      decoration: BoxDecoration(
        color: const Color(0xFFF3A286),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
