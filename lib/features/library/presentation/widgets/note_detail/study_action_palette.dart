part of '../../screens/note_detail_screen.dart';

class _ActionCardPalette {
  final List<Color> gradient;
  final Color border;
  final Color shadow;
  final List<Color> artworkFrame;
  final Color artworkBorder;
  final Color sparkle;

  const _ActionCardPalette({
    required this.gradient,
    required this.border,
    required this.shadow,
    required this.artworkFrame,
    required this.artworkBorder,
    required this.sparkle,
  });

  static const flashcards = _ActionCardPalette(
    gradient: <Color>[
      Color(0xFFD7F5FF),
      Color(0xFFBDEBFF),
      Color(0xFFAFE4FF),
    ],
    border: Color(0xFF8ED6F5),
    shadow: Color(0xFF7AC8EB),
    artworkFrame: <Color>[
      Color(0xFFEFFFFF),
      Color(0xFFC6EEFF),
    ],
    artworkBorder: Color(0xFF8FD7F6),
    sparkle: Color(0xFFFFE79C),
  );

  static const quiz = _ActionCardPalette(
    gradient: <Color>[
      Color(0xFFFFE2F0),
      Color(0xFFFFCFE7),
      Color(0xFFFFC3E1),
    ],
    border: Color(0xFFF2A8CB),
    shadow: Color(0xFFE8A1C6),
    artworkFrame: <Color>[
      Color(0xFFFFF0F8),
      Color(0xFFF9D0E6),
    ],
    artworkBorder: Color(0xFFE4A3C5),
    sparkle: Color(0xFFFFE6A6),
  );

  static const visual = _ActionCardPalette(
    gradient: <Color>[
      Color(0xFFFFF4CA),
      Color(0xFFFFEEB1),
      Color(0xFFFFE7A0),
    ],
    border: Color(0xFFF3CD6F),
    shadow: Color(0xFFE3BF69),
    artworkFrame: <Color>[
      Color(0xFFFFF9E5),
      Color(0xFFFFE9A9),
    ],
    artworkBorder: Color(0xFFF0CC78),
    sparkle: Color(0xFFFFE9AA),
  );

  static const actions = _ActionCardPalette(
    gradient: <Color>[
      Color(0xFFF0E7FF),
      Color(0xFFE8DBFF),
      Color(0xFFE2D0FF),
    ],
    border: Color(0xFFD2B8F5),
    shadow: Color(0xFFC7ADEE),
    artworkFrame: <Color>[
      Color(0xFFF8F3FF),
      Color(0xFFE7DBFF),
    ],
    artworkBorder: Color(0xFFD7C0F7),
    sparkle: Color(0xFFFFE7A7),
  );
}
