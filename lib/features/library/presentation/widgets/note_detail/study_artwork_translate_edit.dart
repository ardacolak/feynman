part of '../../screens/note_detail_screen.dart';

class _TranslateActionArtwork extends StatelessWidget {
  const _TranslateActionArtwork();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 1,
            top: 3,
            child: Text(
              'A',
              style: TextStyle(
                color: Color(0xFF5F467A),
                fontSize: 27,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
          Positioned(
            right: 1,
            bottom: 0,
            child: Text(
              'Ã¦â€“â€¡',
              style: TextStyle(
                color: Color(0xFF6A5290),
                fontSize: 23,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
          Positioned(
            left: 3,
            top: 8,
            child: _TranslateStroke(width: 21, angle: 0.0),
          ),
          Positioned(
            left: 10,
            top: 28,
            child: _TranslateStroke(width: 22, angle: 0.0),
          ),
        ],
      ),
    );
  }
}

class _TranslateStroke extends StatelessWidget {
  final double width;
  final double angle;

  const _TranslateStroke({
    required this.width,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: 2.2,
        decoration: BoxDecoration(
          color: const Color(0xFF7F66A5),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _ExplainActionArtwork extends StatelessWidget {
  const _ExplainActionArtwork();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.psychology_alt_rounded,
      color: Color(0xFF6A5290),
      size: 34,
    );
  }
}

class _EditActionArtwork extends StatelessWidget {
  const _EditActionArtwork();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 46,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 3,
            top: 4,
            child: Container(
              width: 29,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBFF),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: const Color(0xFF6E557F), width: 1.8),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _EditLine(),
                  SizedBox(height: 4),
                  _EditLine(width: 12),
                ],
              ),
            ),
          ),
          Positioned(
            right: 1,
            bottom: 2,
            child: Transform.rotate(
              angle: -0.46,
              child: Container(
                width: 20,
                height: 8,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: <Color>[
                      Color(0xFFF4C23D),
                      Color(0xFFFFA93A),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFC36C33), width: 1),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: 5,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6F7B),
                      borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditLine extends StatelessWidget {
  final double width;

  const _EditLine({this.width = 15});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 2.5,
      decoration: BoxDecoration(
        color: const Color(0xFF8A6EA0),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
