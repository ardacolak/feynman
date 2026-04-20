part of '../../screens/note_detail_screen.dart';

class _TranscriptActionArtwork extends StatelessWidget {
  const _TranscriptActionArtwork();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 34,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF0),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: const Color(0xFF94581F), width: 2),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFFFFEAB8),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(7),
                bottomLeft: Radius.circular(6),
              ),
            ),
          ),
        ),
        const Positioned(
          left: 8,
          top: 12,
          child: _DocumentLine(width: 16),
        ),
        const Positioned(
          left: 8,
          top: 20,
          child: _DocumentLine(width: 18),
        ),
        const Positioned(
          left: 8,
          top: 28,
          child: _DocumentLine(width: 13),
        ),
      ],
    );
  }
}

class _DocumentLine extends StatelessWidget {
  final double width;

  const _DocumentLine({required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 2.6,
      decoration: BoxDecoration(
        color: const Color(0xFFC38A42),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
