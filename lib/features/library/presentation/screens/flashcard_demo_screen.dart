import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_illustrations.dart';

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

class _CardData {
  final String prompt;
  final String hint;
  final String answer;
  const _CardData({
    required this.prompt,
    required this.hint,
    required this.answer,
  });
}

const _kCards = [
  _CardData(
    prompt: 'How would you summarize Captured Notes in one sentence?',
    hint: 'Starts with: The captured text was converted into...',
    answer:
        'The captured text was converted into structured study notes using AI to organize key information.',
  ),
  _CardData(
    prompt: 'What makes AI note-taking different from manual note-taking?',
    hint: 'Think about speed, accuracy and structure...',
    answer:
        'AI note-taking automatically structures and summarizes content, saving time and improving recall.',
  ),
];

// ---------------------------------------------------------------------------
// Colors & constants
// ---------------------------------------------------------------------------

const _kGreen = Color(0xFF58CC02);
const _kGreenDark = Color(0xFF46A302);
const _kGreenLight = Color(0xFFD7F5B1);
const _kYellow = Color(0xFFFFD54A);
const _kBg = Color(0xFFF7F7F2);
const _kCard = Colors.white;
const _kTextDark = Color(0xFF1F2532);
const _kTextMid = Color(0xFF586380);
const _kTextSoft = Color(0xFF8C96A8);

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class FlashcardDemoScreen extends StatefulWidget {
  const FlashcardDemoScreen({super.key});

  @override
  State<FlashcardDemoScreen> createState() => _FlashcardDemoScreenState();
}

class _FlashcardDemoScreenState extends State<FlashcardDemoScreen>
    with SingleTickerProviderStateMixin {
  final _pageController = PageController();
  int _index = 0;
  bool _showAnswer = false;
  late final AnimationController _sparkle;

  @override
  void initState() {
    super.initState();
    _sparkle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _sparkle.dispose();
    super.dispose();
  }

  void _toggleAnswer() => setState(() => _showAnswer = !_showAnswer);

  Future<void> _goTo(int idx) async {
    if (idx < 0 || idx >= _kCards.length) return;
    await _pageController.animateToPage(
      idx,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _onPageChanged(int idx) => setState(() {
        _index = idx;
        _showAnswer = false;
      });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          SizedBox(height: mq.padding.top),
          _TopBar(onBack: () => Navigator.of(context).pop()),
          _HeroSection(sparkle: _sparkle),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: PageView.builder(
                controller: _pageController,
                itemCount: _kCards.length,
                onPageChanged: _onPageChanged,
                itemBuilder: (ctx, i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _FlashCard(
                    card: _kCards[i],
                    cardIndex: i,
                    totalCards: _kCards.length,
                    showAnswer: i == _index && _showAnswer,
                    onTap: i == _index ? _toggleAnswer : null,
                    sparkle: _sparkle,
                  ),
                ),
              ),
            ),
          ),
          _BottomBar(
            index: _index,
            total: _kCards.length,
            showAnswer: _showAnswer,
            onPrev: () => _goTo(_index - 1),
            onShowAnswer: _toggleAnswer,
            onNext: () => _goTo(_index + 1),
            safeBottom: mq.padding.bottom,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar
// ---------------------------------------------------------------------------

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;
  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          _IconPill(icon: Icons.arrow_back_rounded, onTap: onBack),
          const Expanded(
            child: Text(
              'Flashcards',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _kTextDark,
                letterSpacing: -0.3,
              ),
            ),
          ),
          _CaptureButton(compact: true),
        ],
      ),
    );
  }
}

class _IconPill extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconPill({required this.icon, required this.onTap});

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
          boxShadow: const [
            BoxShadow(
                color: Color(0x14000000),
                blurRadius: 8,
                offset: Offset(0, 3),
                spreadRadius: -2),
          ],
        ),
        child: Icon(icon, color: _kTextDark, size: 20),
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  final bool compact;
  const _CaptureButton({this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: _kGreen,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: _kGreen.withOpacity(0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
              spreadRadius: -2),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 15),
          const SizedBox(width: 5),
          Text(
            'Capture Text or Image',
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 11.5 : 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero section
// ---------------------------------------------------------------------------

class _HeroSection extends StatelessWidget {
  final AnimationController sparkle;
  const _HeroSection({required this.sparkle});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 168,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Left content
          Positioned(
            left: 18,
            top: 10,
            right: 160,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Captured\nNotes',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: _kGreen,
                    height: 1.1,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _kGreenLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lightbulb_rounded, color: _kGreen, size: 14),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Swipe left or right to move.\nTap reveal to check the answer.',
                          style: TextStyle(
                            color: _kGreenDark,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bear illustration
          Positioned(
            right: -8,
            bottom: -10,
            child: AnimatedBuilder(
              animation: sparkle,
              builder: (_, __) {
                final bob = math.sin(sparkle.value * math.pi) * 3.5;
                return Transform.translate(
                  offset: Offset(0, bob),
                  child: SizedBox(
                    width: 155,
                    height: 165,
                    child: Image.asset(
                      LibraryIllustrations.readingMascot,
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomRight,
                      errorBuilder: (_, __, ___) => _FallbackBear(),
                    ),
                  ),
                );
              },
            ),
          ),

          // Sparkles
          AnimatedBuilder(
            animation: sparkle,
            builder: (_, __) {
              final t = sparkle.value;
              return Stack(
                children: [
                  _Sparkle(left: 140, top: 14, size: 14, t: t),
                  _Sparkle(right: 160, top: 32, size: 10, t: t * 0.8 + 0.2),
                  _Sparkle(left: 30, bottom: 20, size: 10, t: t * 0.7 + 0.3),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Sparkle extends StatelessWidget {
  final double? left, right, top, bottom;
  final double size;
  final double t;
  const _Sparkle(
      {this.left,
      this.right,
      this.top,
      this.bottom,
      required this.size,
      required this.t});

  @override
  Widget build(BuildContext context) {
    final opacity = (0.4 + 0.6 * math.sin(t * math.pi)).clamp(0.0, 1.0);
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Opacity(
        opacity: opacity,
        child: Icon(Icons.auto_awesome_rounded, color: _kGreen, size: size),
      ),
    );
  }
}

class _FallbackBear extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Text('🐻', style: TextStyle(fontSize: 64)),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Flash Card
// ---------------------------------------------------------------------------

class _FlashCard extends StatelessWidget {
  final _CardData card;
  final int cardIndex;
  final int totalCards;
  final bool showAnswer;
  final VoidCallback? onTap;
  final AnimationController sparkle;

  const _FlashCard({
    required this.card,
    required this.cardIndex,
    required this.totalCards,
    required this.showAnswer,
    required this.onTap,
    required this.sparkle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 20,
              offset: Offset(0, 8),
              spreadRadius: -8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              child: Row(
                children: [
                  _CaptureButton(compact: true),
                  const SizedBox(width: 8),
                  _ProgressPill(index: cardIndex, total: totalCards),
                  const Spacer(),
                  _QuestionMarkButton(),
                ],
              ),
            ),

            // Content area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.04),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: _CardContent(
                    key: ValueKey<bool>(showAnswer),
                    card: card,
                    showAnswer: showAnswer,
                    sparkle: sparkle,
                  ),
                ),
              ),
            ),

            // Hint box
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: _HintBox(card: card, showAnswer: showAnswer),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressPill extends StatelessWidget {
  final int index;
  final int total;
  const _ProgressPill({required this.index, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE9FE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Card ${index + 1} / $total',
        style: const TextStyle(
          color: Color(0xFF7C3AED),
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _QuestionMarkButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        color: _kGreen,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.question_mark_rounded,
          color: Colors.white, size: 18),
    );
  }
}

class _CardContent extends StatelessWidget {
  final _CardData card;
  final bool showAnswer;
  final AnimationController sparkle;

  const _CardContent({
    super.key,
    required this.card,
    required this.showAnswer,
    required this.sparkle,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              showAnswer ? 'Answer' : 'Prompt',
              style: TextStyle(
                color: showAnswer ? const Color(0xFF16A34A) : _kGreen,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Text(
                  showAnswer ? card.answer : card.prompt,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    color: _kTextDark,
                    height: 1.18,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
        // Sparkle decorations overlay
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: sparkle,
              builder: (_, __) {
                final t = sparkle.value;
                return Stack(
                  children: [
                    _Sparkle(right: 4, bottom: 20, size: 16, t: t),
                    _Sparkle(left: 2, bottom: 4, size: 10, t: t * 0.8 + 0.1),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _HintBox extends StatelessWidget {
  final _CardData card;
  final bool showAnswer;

  const _HintBox({required this.card, required this.showAnswer});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDE8D0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_rounded, color: _kYellow, size: 16),
              const SizedBox(width: 6),
              Text(
                showAnswer ? 'Source' : 'Hint',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: _kTextDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            showAnswer
                ? 'From: Captured Notes — AI-generated summary'
                : card.hint,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: _kTextMid,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _SmallPill(
                icon: Icons.camera_alt_rounded,
                label: 'Capture Text or Image',
                bgColor: const Color(0xFFEAF5EA),
                textColor: _kGreenDark,
              ),
              const Spacer(),
              _SmallPill(
                icon: showAnswer
                    ? Icons.check_circle_outline_rounded
                    : Icons.star_rounded,
                label: showAnswer ? 'Got it!' : 'Think first',
                bgColor: showAnswer
                    ? const Color(0xFFDCFCE7)
                    : const Color(0xFFFFF9E6),
                textColor: showAnswer
                    ? const Color(0xFF16A34A)
                    : const Color(0xFF92740A),
                iconColor: showAnswer ? const Color(0xFF16A34A) : _kYellow,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color textColor;
  final Color? iconColor;

  const _SmallPill({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.textColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor ?? textColor, size: 13),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom bar
// ---------------------------------------------------------------------------

class _BottomBar extends StatelessWidget {
  final int index;
  final int total;
  final bool showAnswer;
  final VoidCallback onPrev;
  final VoidCallback onShowAnswer;
  final VoidCallback onNext;
  final double safeBottom;

  const _BottomBar({
    required this.index,
    required this.total,
    required this.showAnswer,
    required this.onPrev,
    required this.onShowAnswer,
    required this.onNext,
    required this.safeBottom,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _kBg,
      padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + safeBottom),
      child: Row(
        children: [
          Expanded(
            child: _GhostNavBtn(
              label: 'Previous',
              icon: Icons.arrow_back_rounded,
              iconLeading: true,
              enabled: index > 0,
              onTap: onPrev,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: _ShowAnswerBtn(
              showAnswer: showAnswer,
              onTap: onShowAnswer,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _GhostNavBtn(
              label: 'Next',
              icon: Icons.arrow_forward_rounded,
              iconLeading: false,
              enabled: index < total - 1,
              onTap: onNext,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShowAnswerBtn extends StatefulWidget {
  final bool showAnswer;
  final VoidCallback onTap;
  const _ShowAnswerBtn({required this.showAnswer, required this.onTap});

  @override
  State<_ShowAnswerBtn> createState() => _ShowAnswerBtnState();
}

class _ShowAnswerBtnState extends State<_ShowAnswerBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: widget.showAnswer
                ? const Color(0xFF1A6B2A)
                : const Color(0xFF1F5C12),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: (widget.showAnswer
                        ? const Color(0xFF1A6B2A)
                        : const Color(0xFF1F5C12))
                    .withOpacity(0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
                spreadRadius: -4,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.showAnswer
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                widget.showAnswer ? 'Hide answer' : 'Show answer',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GhostNavBtn extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool iconLeading;
  final bool enabled;
  final VoidCallback onTap;

  const _GhostNavBtn({
    required this.label,
    required this.icon,
    required this.iconLeading,
    required this.enabled,
    required this.onTap,
  });

  @override
  State<_GhostNavBtn> createState() => _GhostNavBtnState();
}

class _GhostNavBtnState extends State<_GhostNavBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.enabled ? _kTextDark : _kTextSoft;
    return GestureDetector(
      onTap: widget.enabled ? widget.onTap : null,
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.enabled
                  ? const Color(0xFFDDE1EA)
                  : const Color(0xFFEEF0F4),
            ),
            boxShadow: widget.enabled
                ? const [
                    BoxShadow(
                      color: Color(0x0E000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: widget.iconLeading
                ? [
                    Icon(widget.icon, color: color, size: 16),
                    const SizedBox(width: 4),
                    Text(widget.label,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        )),
                  ]
                : [
                    Text(widget.label,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        )),
                    const SizedBox(width: 4),
                    Icon(widget.icon, color: color, size: 16),
                  ],
          ),
        ),
      ),
    );
  }
}
