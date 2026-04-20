import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/library/application/flashcard_service.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/study_review_ui.dart';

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
  late final PageController _pageController;

  bool _loading = true;
  bool _showAnswer = false;
  int _index = 0;
  String? _error;
  List<StudyFlashcard> _cards = const <StudyFlashcard>[];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
    _load();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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
    if (_cards.isEmpty) return;
    setState(() => _showAnswer = !_showAnswer);
  }

  Future<void> _goToCard(int nextIndex) async {
    if (nextIndex < 0 || nextIndex >= _cards.length || nextIndex == _index) {
      return;
    }
    if (_pageController.hasClients) {
      await _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    setState(() {
      _index = nextIndex;
      _showAnswer = false;
    });
  }

  void _handlePageChanged(int nextIndex) {
    setState(() {
      _index = nextIndex;
      _showAnswer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeCard = _cards.isEmpty ? null : _cards[_index];
    return Scaffold(
      backgroundColor: const Color(0xFFF2F0FA),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEDEAF9),
              Color(0xFFF8F5EF),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            child: Column(
              children: [
                _FlashcardsHero(note: widget.note),
                const SizedBox(height: 18),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                          ? Center(
                              child: StudyStateSurface(
                                icon: Icons.error_outline_rounded,
                                tint: const Color(0xFFFFF0F1),
                                iconColor: const Color(0xFFD45B69),
                                title: context.l10n.flashcardsLoadErrorTitle,
                                message: _error!,
                              ),
                            )
                          : activeCard == null
                              ? Center(
                                  child: StudyStateSurface(
                                    icon: Icons.style_rounded,
                                    tint: const Color(0xFFFFF6E5),
                                    iconColor: const Color(0xFFCC8B34),
                                    title: context.l10n.flashcardsEmptyTitle,
                                    message:
                                        context.l10n.flashcardsEmptyMessage,
                                  ),
                                )
                              : LayoutBuilder(
                                  builder: (context, constraints) {
                                    return Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        IgnorePointer(
                                          child: _FlashcardBackdropStack(
                                            height: constraints.maxHeight,
                                          ),
                                        ),
                                        PageView.builder(
                                          key: const Key(
                                            'flashcardsDeckPageView',
                                          ),
                                          controller: _pageController,
                                          physics:
                                              const BouncingScrollPhysics(),
                                          itemCount: _cards.length,
                                          onPageChanged: _handlePageChanged,
                                          itemBuilder: (context, cardIndex) {
                                            return AnimatedBuilder(
                                              animation: _pageController,
                                              builder: (context, child) {
                                                final page = _pageController
                                                            .hasClients &&
                                                        _pageController.position
                                                            .hasContentDimensions
                                                    ? (_pageController.page ??
                                                        _index.toDouble())
                                                    : _index.toDouble();
                                                final distance =
                                                    (page - cardIndex).abs();
                                                final scale =
                                                    (1 - (distance * 0.08))
                                                        .clamp(0.9, 1.0)
                                                        .toDouble();
                                                final translateY = math
                                                    .min(distance * 22, 34)
                                                    .toDouble();
                                                return Transform.translate(
                                                  offset: Offset(0, translateY),
                                                  child: Transform.scale(
                                                    scale: scale,
                                                    child: child,
                                                  ),
                                                );
                                              },
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        4, 12, 4, 14),
                                                child: _FlashcardDeckCard(
                                                  key: cardIndex == _index
                                                      ? const Key(
                                                          'flashcardsPrimaryCard')
                                                      : ValueKey<String>(
                                                          _cards[cardIndex].id),
                                                  note: widget.note,
                                                  card: _cards[cardIndex],
                                                  showAnswer:
                                                      cardIndex == _index &&
                                                          _showAnswer,
                                                  currentIndex: cardIndex,
                                                  totalCards: _cards.length,
                                                  onTap: cardIndex == _index
                                                      ? _toggleAnswer
                                                      : null,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    );
                                  },
                                ),
                ),
                if (!_loading && _error == null && activeCard != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    key: const Key('flashcardsStudyDock'),
                    children: [
                      Expanded(
                        child: StudyDockButton(
                          key: const Key('flashcardsPreviousButton'),
                          label: context.l10n.studyPrevious,
                          icon: Icons.arrow_back_rounded,
                          enabled: _index > 0,
                          onTap: () => _goToCard(_index - 1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StudyDockButton(
                          key: const Key('flashcardsToggleAnswerButton'),
                          label: _showAnswer
                              ? context.l10n.studyHideAnswer
                              : context.l10n.studyShowAnswer,
                          icon: _showAnswer
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          emphasized: true,
                          onTap: _toggleAnswer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StudyDockButton(
                          key: const Key('flashcardsNextButton'),
                          label: context.l10n.studyNext,
                          icon: Icons.arrow_forward_rounded,
                          enabled: _index < _cards.length - 1,
                          onTap: () => _goToCard(_index + 1),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FlashcardsHero extends StatelessWidget {
  final LibraryWork note;

  const _FlashcardsHero({required this.note});

  @override
  Widget build(BuildContext context) {
    return StudyReviewHeroShell(
      key: const Key('flashcardsHero'),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF245BE3),
          Color(0xFF7290F8),
          Color(0xFFF1DBC8),
        ],
        stops: [0.0, 0.56, 1.0],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StudyReviewIconButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.of(context).pop(),
              ),
              const Spacer(),
              StudyReviewChip(
                label: note.source,
                backgroundColor: Colors.white.withOpacity(0.18),
                textColor: Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            context.l10n.flashcardsFeature,
            style: TextStyle(
              color: Colors.white.withOpacity(0.82),
              fontSize: 18,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            note.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w900,
              height: 1.04,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0x255A658F),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              context.l10n.flashcardsSwipeHint,
              style: TextStyle(
                color: Colors.white.withOpacity(0.92),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlashcardBackdropStack extends StatelessWidget {
  final double height;

  const _FlashcardBackdropStack({required this.height});

  @override
  Widget build(BuildContext context) {
    final cardHeight = math.min(height * 0.82, 520.0);
    return Center(
      child: SizedBox(
        width: double.infinity,
        height: cardHeight,
        child: const Stack(
          alignment: Alignment.center,
          children: [
            _BackdropDeckCard(offsetY: 42, rotation: 0.0, opacity: 0.32),
            _BackdropDeckCard(offsetY: 22, rotation: -0.02, opacity: 0.55),
          ],
        ),
      ),
    );
  }
}

class _BackdropDeckCard extends StatelessWidget {
  final double offsetY;
  final double rotation;
  final double opacity;

  const _BackdropDeckCard({
    required this.offsetY,
    required this.rotation,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, offsetY),
      child: Transform.rotate(
        angle: rotation,
        child: Opacity(
          opacity: opacity,
          child: FractionallySizedBox(
            widthFactor: 0.78,
            child: AspectRatio(
              aspectRatio: 0.72,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 18,
                      offset: Offset(0, 16),
                      spreadRadius: -12,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlashcardDeckCard extends StatelessWidget {
  final LibraryWork note;
  final StudyFlashcard card;
  final bool showAnswer;
  final int currentIndex;
  final int totalCards;
  final VoidCallback? onTap;

  const _FlashcardDeckCard({
    super.key,
    required this.note,
    required this.card,
    required this.showAnswer,
    required this.currentIndex,
    required this.totalCards,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = showAnswer
        ? context.l10n.studyAnswerLabel
        : context.l10n.studyPromptLabel;
    final footerLabel = showAnswer
        ? context.l10n.studySourceSnippetLabel
        : context.l10n.studyHintLabel;
    final accent =
        showAnswer ? const Color(0xFF2E8B65) : const Color(0xFF4A63D1);
    final progressText = context.l10n.studyCardProgress(
      currentIndex + 1,
      totalCards,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(32),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.98),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: const Color(0xFFF0E8DE)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A172243),
                blurRadius: 26,
                offset: Offset(0, 16),
                spreadRadius: -16,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          StudyReviewChip(
                            label: card.sourceLabel.trim().isEmpty
                                ? note.source
                                : card.sourceLabel,
                            backgroundColor: const Color(0xFFE9F0FF),
                            textColor: const Color(0xFF4C66C4),
                          ),
                          StudyReviewChip(
                            label: progressText,
                            backgroundColor: const Color(0xFFF5F1FF),
                            textColor: const Color(0xFF7B5ADF),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        showAnswer
                            ? Icons.check_circle_outline_rounded
                            : Icons.psychology_alt_rounded,
                        color: accent,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.04),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      key: ValueKey<bool>(showAnswer),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            color: accent,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Text(
                              showAnswer ? card.answer : card.prompt,
                              style: const TextStyle(
                                fontSize: 31,
                                height: 1.22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF202535),
                                letterSpacing: -0.7,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBF7),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFF0E5DA)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      footerLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF8C7E73),
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      showAnswer ? card.sourceSnippet : card.hint,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.2,
                        height: 1.42,
                        color: Color(0xFF5A6172),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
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
                              color: Color(0xFF7E8495),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        StudyReviewChip(
                          label: showAnswer
                              ? context.l10n.studyRecallComplete
                              : context.l10n.studyThinkFirst,
                          backgroundColor: showAnswer
                              ? const Color(0xFFE9F7EF)
                              : const Color(0xFFF8EEDA),
                          textColor: showAnswer
                              ? const Color(0xFF2F8A65)
                              : const Color(0xFFA1701E),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
