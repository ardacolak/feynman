part of '../../screens/note_detail_screen.dart';

class _HeadingSparkles extends StatelessWidget {
  final bool alignLeft;

  const _HeadingSparkles({required this.alignLeft});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 24,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: alignLeft ? 1 : null,
            right: alignLeft ? null : 1,
            top: 2,
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: Color(0xFFFAD18B),
            ),
          ),
          Positioned(
            left: alignLeft ? 16 : null,
            right: alignLeft ? null : 16,
            top: 10,
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 10,
              color: Color(0xFFFFDF9E),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardSparkles extends StatelessWidget {
  final Color color;

  const _CardSparkles({required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 24,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: color,
            ),
          ),
          Positioned(
            left: 2,
            top: 8,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 10,
              color: color.withOpacity(0.92),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionArtworkFrame extends StatelessWidget {
  final _ActionCardPalette palette;
  final double size;
  final Widget child;

  const _ActionArtworkFrame({
    required this.palette,
    required this.size,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.artworkFrame,
        ),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: palette.artworkBorder, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: palette.shadow.withOpacity(0.18),
            blurRadius: 9,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
}
