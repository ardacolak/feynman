import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/library/flashcard_service.dart';
import 'package:ogrenme_ui_clone/library/library_store.dart';

class FlashcardsScreen extends StatefulWidget {
  final LibraryWork note;
  final FlashcardService? flashcardService;

  const FlashcardsScreen({
    super.key,
    required this.note,
    this.flashcardService,
  });

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  bool _loading = true;
  bool _showAnswer = false;
  int _index = 0;
  String? _error;
  List<StudyFlashcard> _cards = const <StudyFlashcard>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final cards = await (widget.flashcardService ?? FlashcardService.instance)
          .loadOrCreateForNote(widget.note);
      if (!mounted) return;
      setState(() {
        _cards = cards;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  void _toggleAnswer() {
    setState(() => _showAnswer = !_showAnswer);
  }

  void _nextCard() {
    if (_cards.isEmpty) return;
    setState(() {
      _showAnswer = false;
      _index = (_index + 1) % _cards.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final card = _cards.isEmpty ? null : _cards[_index];
    final progress =
        _cards.isEmpty ? 0.0 : ((_index + 1) / _cards.length).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EE),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFBF6),
              Color(0xFFF5EFE6),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? _StateCard(
                        icon: Icons.error_outline_rounded,
                        tint: const Color(0xFFFFF1F1),
                        iconColor: const Color(0xFFCF6670),
                        title: 'Flashcards could not load',
                        message: _error!,
                      )
                    : card == null
                        ? const _StateCard(
                            icon: Icons.style_outlined,
                            tint: Color(0xFFFFF7EC),
                            iconColor: Color(0xFFC98B2D),
                            title: 'No flashcards yet',
                            message:
                                'Create or enrich a note first, then come back to review it as cards.',
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FlashcardsTopBar(note: widget.note),
                              const SizedBox(height: 14),
                              _FlashcardsHero(
                                note: widget.note,
                                currentIndex: _index,
                                totalCards: _cards.length,
                                progress: progress,
                              ),
                              const SizedBox(height: 16),
                              Expanded(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 260),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: ScaleTransition(
                                        scale: Tween<double>(
                                          begin: 0.985,
                                          end: 1,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: _FlashcardSurface(
                                    key: ValueKey<String>(
                                        '${card.id}_$_showAnswer'),
                                    note: widget.note,
                                    card: card,
                                    showAnswer: _showAnswer,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: _SecondaryActionButton(
                                      onTap: _toggleAnswer,
                                      icon: _showAnswer
                                          ? Icons.visibility_off_rounded
                                          : Icons.visibility_rounded,
                                      label: _showAnswer
                                          ? 'Hide answer'
                                          : 'Show answer',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _PrimaryActionButton(
                                      onTap: _nextCard,
                                      icon: Icons.arrow_forward_rounded,
                                      label: 'Next card',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
          ),
        ),
      ),
    );
  }
}

class _FlashcardsTopBar extends StatelessWidget {
  final LibraryWork note;

  const _FlashcardsTopBar({required this.note});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleIconButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: () => Navigator.of(context).pop(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Flashcards',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF7B6E63),
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                note.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF171A24),
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FlashcardsHero extends StatelessWidget {
  final LibraryWork note;
  final int currentIndex;
  final int totalCards;
  final double progress;

  const _FlashcardsHero({
    required this.note,
    required this.currentIndex,
    required this.totalCards,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF4E6),
            Color(0xFFFBE7FF),
          ],
        ),
        border: Border.all(color: const Color(0xFFF0DED1)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _HeroPill(
                      label: note.source,
                      tint: const Color(0xFFFFF7EC),
                      textColor: const Color(0xFF94601A),
                    ),
                    _HeroPill(
                      label: 'Card ${currentIndex + 1} / $totalCards',
                      tint: const Color(0xFFEAF1FF),
                      textColor: const Color(0xFF4865B6),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Review this note in short, focused recall cycles.',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1D28),
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 10,
                    value: progress,
                    backgroundColor: const Color(0xFFEADCCB),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF7D60F3),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          const _DeckBadge(),
        ],
      ),
    );
  }
}

class _FlashcardSurface extends StatelessWidget {
  final LibraryWork note;
  final StudyFlashcard card;
  final bool showAnswer;

  const _FlashcardSurface({
    super.key,
    required this.note,
    required this.card,
    required this.showAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final label = showAnswer ? 'Answer' : 'Prompt';
    final accent =
        showAnswer ? const Color(0xFF257D58) : const Color(0xFF4A63C7);
    final chipTint =
        showAnswer ? const Color(0xFFE8F6EE) : const Color(0xFFEAF0FF);
    final cardGradient = showAnswer
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFCF8),
              Color(0xFFF3FAF4),
            ],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFCF8),
              Color(0xFFF6F1FF),
            ],
          );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        gradient: cardGradient,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE7DED6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: chipTint,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
              const Spacer(),
              _CardSignalDot(color: accent),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Text(
                showAnswer ? card.answer : card.prompt,
                style: const TextStyle(
                  fontSize: 28,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1B2030),
                  letterSpacing: -0.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.72),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE7E2DA)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showAnswer ? 'Source snippet' : 'Hint',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.25,
                    color: Color(0xFF7B7489),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  showAnswer ? card.sourceSnippet : card.hint,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: Color(0xFF535C70),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        card.sourceLabel.trim().isEmpty
                            ? note.source
                            : card.sourceLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF7C8092),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8EEDF),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        showAnswer ? 'Recall complete' : 'Think first',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF9A6A1E),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final String label;

  const _PrimaryActionButton({
    required this.onTap,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          height: 58,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFF4D71F2),
                Color(0xFF7D60F3),
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x224D71F2),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecondaryActionButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final String label;

  const _SecondaryActionButton({
    required this.onTap,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          height: 58,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE4DCCF)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: const Color(0xFF4967BB)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF46536F),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final String label;
  final Color tint;
  final Color textColor;

  const _HeroPill({
    required this.label,
    required this.tint,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }
}

class _CardSignalDot extends StatelessWidget {
  final Color color;

  const _CardSignalDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.auto_awesome_rounded,
        size: 17,
        color: color,
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE4DBD0)),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF232939)),
        ),
      ),
    );
  }
}

class _DeckBadge extends StatelessWidget {
  const _DeckBadge();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 76,
      child: CustomPaint(
        painter: _DeckBadgePainter(),
        child: const Center(
          child: Icon(
            Icons.style_rounded,
            size: 30,
            color: Color(0xFF4A63C7),
          ),
        ),
      ),
    );
  }
}

class _DeckBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final shadow = Paint()
      ..color = const Color(0x1B000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2 + 6),
      size.width * 0.34,
      shadow,
    );

    final cardPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFF6EDFF),
        ],
      ).createShader(Offset.zero & size);
    final border = Paint()
      ..color = const Color(0xFFD9CEE7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    for (final angle in <double>[-0.18, 0, 0.18]) {
      canvas.save();
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(angle);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 34, height: 44),
        const Radius.circular(12),
      );
      canvas.drawRRect(rect, cardPaint);
      canvas.drawRRect(rect, border);
      canvas.restore();
    }

    final sparkle = Paint()..color = const Color(0xFFFFCB67);
    canvas.drawCircle(
      Offset(size.width * 0.23, size.height * 0.22),
      3.2,
      sparkle,
    );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.28),
      2.2,
      sparkle,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StateCard extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String message;

  const _StateCard({
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE7DDD2)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 18,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: tint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: iconColor),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1A1D28),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: Color(0xFF62697A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
