part of '../../screens/note_detail_screen.dart';

class _FlashcardsActionArtwork extends StatelessWidget {
  const _FlashcardsActionArtwork();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 4,
            top: 18,
            child: Transform.rotate(
              angle: 0.30,
              child: const _MiniFlashcard(backLayer: true),
            ),
          ),
          Positioned(
            left: 8,
            top: 8,
            child: Transform.rotate(
              angle: -0.24,
              child: const _MiniFlashcard(),
            ),
          ),
          const Positioned(
            right: 3,
            top: 13,
            child: Icon(
              Icons.bolt_rounded,
              size: 24,
              color: Color(0xFFFFE14A),
              shadows: [
                Shadow(
                  color: Color(0x66FFB31A),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniFlashcard extends StatelessWidget {
  final bool backLayer;

  const _MiniFlashcard({this.backLayer = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 34,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: backLayer
              ? const <Color>[
                  Color(0xFF8FDEFF),
                  Color(0xFF5DB9F1),
                ]
              : const <Color>[
                  Color(0xFFA8E7FF),
                  Color(0xFF5EBEF5),
                ],
        ),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xFF2D92CC), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x330C6FA4),
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 16,
          height: 2.2,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.84),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _QuizActionArtwork extends StatelessWidget {
  const _QuizActionArtwork();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 44,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFFFFBFF),
            Color(0xFFFFD7EA),
          ],
        ),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFC85A8A), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26AD4F79),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 7,
            right: 7,
            top: 7,
            bottom: 7,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFD36B99),
                  width: 1.8,
                ),
              ),
              child: const Icon(
                Icons.check_box_rounded,
                size: 18,
                color: Color(0xFFB54C7A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
