import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_illustrations.dart';

// ─── colors (Image 2 section 11) ─────────────────────────────────────────────

const _kGreen = Color(0xFF22C55E);
const _kGreenDark = Color(0xFF16A34A);
const _kPurple = Color(0xFF7C3AED);
const _kBlue = Color(0xFF3B82F6);
const _kYellow = Color(0xFFF5CB4C);
const _kRed = Color(0xFFEF4444);
const _kTextDark = Color(0xFF111827);
const _kTextGray = Color(0xFF6B7280);

// A/B/C/D circle colors — always fixed per slot (Image 2 section 7)
const _kOptionColors = [
  Color(0xFF22C55E), // A — green
  Color(0xFF3B82F6), // B — blue
  Color(0xFFEF4444), // C — red
  Color(0xFFF5CB4C), // D — yellow
];

// ─── demo data ────────────────────────────────────────────────────────────────

class _QuizQ {
  final String source;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  const _QuizQ({
    required this.source,
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });
}

const _kQuestions = <_QuizQ>[
  _QuizQ(
    source: 'Capture Text or Image',
    prompt: 'In this note, what best defines Captured Notes?',
    options: [
      'The captured text was converted into review-ready notes.',
      'A topic described only by interface colors and layout choices.',
      'An idea that the note says has no real-world meaning.',
      'A label for unrelated material outside the saved source.',
    ],
    correctIndex: 0,
  ),
  _QuizQ(
    source: 'Capture Text or Image',
    prompt: 'What is the main benefit of AI-powered note-taking?',
    options: [
      'It makes notes longer and more detailed.',
      'It structures and summarizes content for faster review.',
      'It only works with handwritten text on paper.',
      'It replaces the need to read the source material.',
    ],
    correctIndex: 1,
  ),
  _QuizQ(
    source: 'Capture Text or Image',
    prompt: 'How does Faymen help you study captured content?',
    options: [
      'By generating quizzes and flashcards from your notes.',
      'By printing the notes and mailing them to you.',
      'By converting notes to audio-only format.',
      'By sharing your notes publicly.',
    ],
    correctIndex: 0,
  ),
  _QuizQ(
    source: 'Capture Text or Image',
    prompt: 'Which feature converts an image into study material?',
    options: [
      'The calendar scheduling tool.',
      'The Capture Text or Image function.',
      'The profile settings page.',
      'The language change menu.',
    ],
    correctIndex: 1,
  ),
  _QuizQ(
    source: 'Capture Text or Image',
    prompt: 'What format do captured notes typically end up in?',
    options: [
      'A video lecture with timestamps.',
      'A raw unedited transcript only.',
      'Review-ready, structured study notes.',
      'A spreadsheet with numerical data.',
    ],
    correctIndex: 2,
  ),
];

// ─── screen ───────────────────────────────────────────────────────────────────

class QuizPracticeScreen extends StatefulWidget {
  const QuizPracticeScreen({super.key});

  @override
  State<QuizPracticeScreen> createState() => _QuizPracticeScreenState();
}

class _QuizPracticeScreenState extends State<QuizPracticeScreen>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  int _score = 0;
  int? _selectedIndex;
  bool _submitted = false;
  bool _completed = false;
  late final AnimationController _bounce;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _selectAnswer(int i) {
    if (_submitted) return;
    setState(() => _selectedIndex = i);
  }

  void _checkAnswer() {
    if (_selectedIndex == null || _submitted) return;
    setState(() {
      _submitted = true;
      if (_selectedIndex == _kQuestions[_index].correctIndex) _score++;
    });
  }

  void _advance() {
    if (!_submitted) return;
    if (_index >= _kQuestions.length - 1) {
      setState(() => _completed = true);
      return;
    }
    setState(() {
      _index++;
      _selectedIndex = null;
      _submitted = false;
    });
  }

  void _skip() {
    if (_index >= _kQuestions.length - 1) {
      setState(() => _completed = true);
      return;
    }
    setState(() {
      _index++;
      _selectedIndex = null;
      _submitted = false;
    });
  }

  void _retry() => setState(() {
        _index = 0;
        _score = 0;
        _selectedIndex = null;
        _submitted = false;
        _completed = false;
      });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          SizedBox(height: mq.padding.top),
          _QuizTopBar(onBack: () => Navigator.of(context).pop()),
          if (!_completed)
            _QuizProgressSection(
              totalQuestions: _kQuestions.length,
              score: _score,
              currentIndex: _index,
              bounce: _bounce,
            ),
          Expanded(
            child: _completed
                ? _CompletedView(
                    score: _score,
                    total: _kQuestions.length,
                    onRetry: _retry,
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _QuizHeroBanner(bounce: _bounce),
                        const SizedBox(height: 18),
                        _QuizActiveQuestion(
                          question: _kQuestions[_index],
                          questionNumber: _index + 1,
                          total: _kQuestions.length,
                          selectedIndex: _selectedIndex,
                          submitted: _submitted,
                          onSelect: _selectAnswer,
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _completed
          ? null
          : _QuizBottomCTA(
              hasSelection: _selectedIndex != null,
              submitted: _submitted,
              safeBottom: mq.padding.bottom,
              onCheckAnswer: _submitted ? _advance : _checkAnswer,
              onSkip: _skip,
            ),
    );
  }
}

// ─── header (Image 2 section 1) ───────────────────────────────────────────────

class _QuizTopBar extends StatelessWidget {
  final VoidCallback onBack;
  const _QuizTopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
      child: Column(
        children: [
          // Row 1: back | title | avatar
          Row(
            children: [
              _BackSquare(onTap: onBack),
              const Expanded(
                child: Text(
                  'Quiz Practice',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22, // H1 from Image 2
                    fontWeight: FontWeight.w900,
                    color: _kTextDark,
                    letterSpacing: -0.4,
                    height: 1.1,
                  ),
                ),
              ),
              _CnAvatar(),
            ],
          ),
          const SizedBox(height: 6),
          // Row 2: capture chip centred
          const _CaptureChip(),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _BackSquare extends StatelessWidget {
  final VoidCallback onTap;
  const _BackSquare({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child:
            const Icon(Icons.arrow_back_rounded, color: _kTextDark, size: 20),
      ),
    );
  }
}

class _CnAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(color: _kGreen, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: const Text(
        'CN',
        style: TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _CaptureChip extends StatelessWidget {
  const _CaptureChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kGreen.withValues(alpha: 0.30)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.camera_alt_rounded, color: _kGreen, size: 14),
          SizedBox(width: 5),
          Text(
            'Capture Text or Image',
            style: TextStyle(
              color: _kGreenDark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── progress section (Image 2 sections 2-4) ─────────────────────────────────

class _QuizProgressSection extends StatelessWidget {
  final int totalQuestions;
  final int score;
  final int currentIndex;
  final AnimationController bounce;

  const _QuizProgressSection({
    required this.totalQuestions,
    required this.score,
    required this.currentIndex,
    required this.bounce,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalQuestions == 0
        ? 0.0
        : (currentIndex / totalQuestions).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Column(
        children: [
          // Bear + progress bar + star
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: bounce,
                builder: (_, __) {
                  final dy = math.sin(bounce.value * math.pi) * 2.5;
                  return Transform.translate(
                    offset: Offset(0, dy),
                    child: SizedBox(
                      width: 58,
                      height: 58,
                      child: Image.asset(
                        LibraryIllustrations.readingMascot,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const _BearFallback(),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 14,
                    backgroundColor: const Color(0xFFE5E7EB),
                    valueColor: const AlwaysStoppedAnimation<Color>(_kGreen),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8DC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child:
                    const Icon(Icons.star_rounded, color: _kYellow, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Stats pills row (Image 2 section 4)
          Row(
            children: [
              _StatPill(
                icon: Icons.adjust_rounded,
                label: '$totalQuestions Questions',
                textColor: _kGreen,
                bgColor: const Color(0xFFF0FDF4),
              ),
              const SizedBox(width: 6),
              _StatPill(
                icon: Icons.task_alt_rounded,
                label: '$score Correct',
                textColor: _kGreen,
                bgColor: const Color(0xFFF0FDF4),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Question ${currentIndex + 1} of $totalQuestions',
                  style: const TextStyle(
                    color: Color(0xFF92400E),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color textColor;
  final Color bgColor;

  const _StatPill({
    required this.icon,
    required this.label,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 13),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BearFallback extends StatelessWidget {
  const _BearFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: const Text('🐻', style: TextStyle(fontSize: 28)),
    );
  }
}

// ─── hero banner (Image 2 section 5) ─────────────────────────────────────────

class _QuizHeroBanner extends StatelessWidget {
  final AnimationController bounce;
  const _QuizHeroBanner({required this.bounce});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF20B854), Color(0xFF22C55E)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _kGreen.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 6),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Captured Notes Quiz',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20, // H2 bold
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Review your note with quick questions and earn points.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                // White XP pill (Image 2: white pill, dark text)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt_rounded,
                          color: Color(0xFFF59E0B), size: 15),
                      SizedBox(width: 3),
                      Text(
                        '10 XP',
                        style: TextStyle(
                          color: _kTextDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AnimatedBuilder(
            animation: bounce,
            builder: (_, __) {
              final dy = math.sin(bounce.value * math.pi) * 2.5;
              return Transform.translate(
                offset: Offset(0, dy),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const _SpiralNotebook(),
                    // Sparkle top-right
                    Positioned(
                      top: -10,
                      right: 4,
                      child: Icon(Icons.auto_awesome_rounded,
                          size: 14, color: _kYellow),
                    ),
                    Positioned(
                      top: -6,
                      right: 28,
                      child: Icon(Icons.auto_awesome_rounded,
                          size: 10, color: _kYellow.withValues(alpha: 0.80)),
                    ),
                    Positioned(
                      bottom: -6,
                      left: 0,
                      child: Icon(Icons.auto_awesome_rounded,
                          size: 10,
                          color: Colors.white.withValues(alpha: 0.70)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Spiral-bound notebook illustration (Image 2 section 5)
class _SpiralNotebook extends StatelessWidget {
  const _SpiralNotebook();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 82,
          height: 88,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x30000000),
                blurRadius: 14,
                offset: Offset(3, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Spiral binding area
              Container(
                height: 20,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                        5,
                        (i) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 3.5),
                              child: Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: const Color(0xFF9CA3AF),
                                      width: 1.2),
                                ),
                              ),
                            )),
                  ),
                ),
              ),
              // Content lines
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 5,
                        decoration: BoxDecoration(
                          color: _kGreen,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (int i = 0; i < 3; i++) ...[
                        Container(
                          height: 3,
                          margin: EdgeInsets.only(right: i.isOdd ? 14 : 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD1FAE5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        if (i < 2) const SizedBox(height: 6),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Star badge (Image 2 section 5 — bottom-right of notebook)
        Positioned(
          bottom: -8,
          right: -8,
          child: Container(
            width: 26,
            height: 26,
            decoration:
                const BoxDecoration(color: _kYellow, shape: BoxShape.circle),
            child: const Icon(Icons.star_rounded,
                color: Color(0xFF92400E), size: 16),
          ),
        ),
      ],
    );
  }
}

// ─── active question (Image 2 sections 6–7) ──────────────────────────────────

class _QuizActiveQuestion extends StatelessWidget {
  final _QuizQ question;
  final int questionNumber;
  final int total;
  final int? selectedIndex;
  final bool submitted;
  final ValueChanged<int> onSelect;

  const _QuizActiveQuestion({
    required this.question,
    required this.questionNumber,
    required this.total,
    required this.selectedIndex,
    required this.submitted,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Info chips (Image 2 section 6)
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _TagChip(
              icon: Icons.camera_alt_rounded,
              label: question.source,
              bgColor: const Color(0xFFEFF6FF),
              textColor: _kBlue,
            ),
            _TagChip(
              label: 'Question $questionNumber of $total',
              bgColor: const Color(0xFFF5F3FF),
              textColor: _kPurple,
            ),
            const _TagChip(
              label: 'Current',
              bgColor: Color(0xFFFEF3C7),
              textColor: Color(0xFF92400E),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Question text (Image 2 typography: body 14px medium — but bolder)
        Text(
          question.prompt,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            height: 1.28,
            color: _kTextDark,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 16),
        // Options
        for (int i = 0; i < question.options.length; i++) ...[
          _OptionTile(
            label: String.fromCharCode(65 + i),
            text: question.options[i],
            optionIndex: i,
            selected: selectedIndex == i,
            submitted: submitted,
            correct: i == question.correctIndex,
            onTap: () => onSelect(i),
          ),
          if (i < question.options.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color bgColor;
  final Color textColor;

  const _TagChip({
    this.icon,
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: textColor, size: 12),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12, // Small 12px from Image 2
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Answer option tile — always-colored letter circles (Image 2 section 7)
class _OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final int optionIndex;
  final bool selected;
  final bool submitted;
  final bool correct;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.text,
    required this.optionIndex,
    required this.selected,
    required this.submitted,
    required this.correct,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final circleColor = _kOptionColors[optionIndex % 4];

    // Card state
    final bool activeSelected = selected && !submitted;
    final bool confirmedCorrect = submitted && correct;
    final bool confirmedWrong = submitted && selected && !correct;

    late Color bgColor;
    late Color borderColor;
    late double borderWidth;

    if (confirmedCorrect) {
      bgColor = const Color(0xFFF0FDF4);
      borderColor = _kGreen;
      borderWidth = 2.0;
    } else if (confirmedWrong) {
      bgColor = const Color(0xFFFEF2F2);
      borderColor = _kRed;
      borderWidth = 2.0;
    } else if (activeSelected) {
      bgColor = const Color(0xFFF0FDF4);
      borderColor = _kGreen;
      borderWidth = 2.0;
    } else {
      bgColor = Colors.white;
      borderColor = const Color(0xFFE5E7EB);
      borderWidth = 1.5;
    }

    return GestureDetector(
      onTap: submitted ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius:
              BorderRadius.circular(16), // Radius 16px — Image 2 section 13
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: const [
            BoxShadow(
              // Shadow spec from Image 2 section 13
              color: Color(0x0F000000),
              blurRadius: 12,
              offset: Offset(0, 4),
              spreadRadius: -4,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Colored letter circle (always-colored per slot)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: _kTextDark,
                  fontSize: 14, // Body 14px — Image 2 section 12
                  fontWeight: FontWeight.w500,
                  height: 1.38,
                ),
              ),
            ),
            // Star shown for selected or correct answer
            if (activeSelected || confirmedCorrect)
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 2),
                child: Icon(Icons.star_rounded, color: _kGreen, size: 22),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── bottom CTA (Image 2 section 8) ──────────────────────────────────────────

class _QuizBottomCTA extends StatefulWidget {
  final bool hasSelection;
  final bool submitted;
  final double safeBottom;
  final VoidCallback onCheckAnswer;
  final VoidCallback onSkip;

  const _QuizBottomCTA({
    required this.hasSelection,
    required this.submitted,
    required this.safeBottom,
    required this.onCheckAnswer,
    required this.onSkip,
  });

  @override
  State<_QuizBottomCTA> createState() => _QuizBottomCTAState();
}

class _QuizBottomCTAState extends State<_QuizBottomCTA> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final canAct = widget.hasSelection;
    final btnLabel = widget.submitted ? 'Continue' : 'Check answer';
    final btnIcon = widget.submitted
        ? Icons.arrow_forward_rounded
        : Icons.auto_awesome_rounded;

    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + widget.safeBottom),
      child: Row(
        children: [
          Expanded(
            flex: 7,
            child: GestureDetector(
              onTap: canAct ? widget.onCheckAnswer : null,
              onTapDown: canAct ? (_) => setState(() => _pressed = true) : null,
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              child: AnimatedScale(
                scale: _pressed ? 0.97 : 1.0,
                duration: const Duration(milliseconds: 100),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 52,
                  decoration: BoxDecoration(
                    color: canAct ? _kGreen : const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: canAct
                        ? [
                            BoxShadow(
                              // Green shadow spec — Image 2 section 13
                              color: _kGreen.withValues(alpha: 0.32),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                              spreadRadius: -4,
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(btnIcon, color: Colors.white, size: 17),
                      const SizedBox(width: 7),
                      Text(
                        btnLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: widget.onSkip,
              child: Container(
                height: 52,
                alignment: Alignment.center,
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: _kTextGray,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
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

// ─── completed view ───────────────────────────────────────────────────────────

class _CompletedView extends StatelessWidget {
  final int score;
  final int total;
  final VoidCallback onRetry;

  const _CompletedView({
    required this.score,
    required this.total,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : ((score / total) * 100).round();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFFFEF3C7),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.emoji_events_rounded,
                color: Color(0xFFF59E0B), size: 40),
          ),
          const SizedBox(height: 20),
          Text(
            '$score / $total',
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w900,
              color: _kTextDark,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You got $pct% correct — great practice!',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _kTextGray,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                color: _kGreen,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _kGreen.withValues(alpha: 0.32),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                    spreadRadius: -4,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                'Try again',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
