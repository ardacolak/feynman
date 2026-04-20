part of '../../screens/note_detail_screen.dart';

class _MindMapActionArtwork extends StatelessWidget {
  const _MindMapActionArtwork();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 23,
            child: _MapLink(width: 12, angle: 0.18),
          ),
          Positioned(
            left: 16,
            top: 14,
            child: _MapLink(width: 11, angle: -0.42),
          ),
          Positioned(
            left: 25,
            top: 16,
            child: _MapLink(width: 11, angle: 0.52),
          ),
          Positioned(
            left: 19,
            top: 28,
            child: _MapLink(width: 10, angle: -0.52),
          ),
          Positioned(
              left: 3, top: 15, child: _MapNode(color: Color(0xFFFFC15A))),
          Positioned(
              left: 15, top: 4, child: _MapNode(color: Color(0xFF54D5F0))),
          Positioned(
              left: 15,
              top: 18,
              child: _MapNode(color: Color(0xFFF2D85B), center: true)),
          Positioned(
              left: 32, top: 18, child: _MapNode(color: Color(0xFFFF7C9B))),
          Positioned(
              left: 8, top: 31, child: _MapNode(color: Color(0xFF7DCB57))),
        ],
      ),
    );
  }
}

class _MapLink extends StatelessWidget {
  final double width;
  final double angle;

  const _MapLink({
    required this.width,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: 3,
        decoration: BoxDecoration(
          color: const Color(0xFFE4BF68),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _MapNode extends StatelessWidget {
  final Color color;
  final bool center;

  const _MapNode({
    required this.color,
    this.center = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: center ? 16 : 14,
      height: center ? 16 : 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.72),
            color,
          ],
        ),
        border: Border.all(color: const Color(0xA0A87D2B), width: 1.1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1FA56E22),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
    );
  }
}
