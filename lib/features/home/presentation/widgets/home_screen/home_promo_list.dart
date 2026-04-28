part of '../../screens/home_screen.dart';

class _FlashcardDemoChip extends StatefulWidget {
  const _FlashcardDemoChip();

  @override
  State<_FlashcardDemoChip> createState() => _FlashcardDemoChipState();
}

class _FlashcardDemoChipState extends State<_FlashcardDemoChip> {
  bool _pressed = false;

  void _open() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => const FlashcardDemoScreen(),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _open,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF9DA),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: const Color(0xFF58CC02).withValues(alpha: 0.35)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                blurRadius: 10,
                offset: Offset(0, 4),
                spreadRadius: -4,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFF58CC02),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.style_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Flashcard Demo',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1F2532),
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Swipe & study with Duolingo-style cards',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF46A302),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Color(0xFF58CC02),
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomePromoList extends StatelessWidget {
  final ProgressSnapshot? progressSnapshot;
  final double responsiveScale;
  final double phase;
  final AnimationController intro;
  final AnimationController ambient;
  final VoidCallback onPaywallTap;
  final VoidCallback onGoalsStreakTap;
  final VoidCallback onFeynmanExploreTap;
  final VoidCallback onCreateSheetTap;

  const _HomePromoList({
    required this.progressSnapshot,
    required this.responsiveScale,
    required this.phase,
    required this.intro,
    required this.ambient,
    required this.onPaywallTap,
    required this.onGoalsStreakTap,
    required this.onFeynmanExploreTap,
    required this.onCreateSheetTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, contentConstraints) {
        final hasStreak = progressSnapshot != null;
        final baseFitScale = _homeContentFitScale(
          viewportHeight: contentConstraints.maxHeight,
          hasStreak: hasStreak,
          responsiveScale: responsiveScale,
        );
        final fitScale = baseFitScale;
        final gap =
            (10 * responsiveScale * fitScale).clamp(6.0, 12.0).toDouble();
        final bottomPadding = (_HomeScreenState._homeBottomPadding * fitScale)
            .clamp(8.0, 12.0)
            .toDouble();
        final backToSchoolHeight = _HomeScreenState._backToSchoolBaseHeight *
            responsiveScale *
            fitScale;
        final feynmanHeight =
            _HomeScreenState._feynmanBaseHeight * responsiveScale * fitScale;
        final notesHeight =
            _HomeScreenState._notesBaseHeight * responsiveScale * fitScale;
        final promoCardsHeight =
            backToSchoolHeight + feynmanHeight + notesHeight;
        final streakHeight = hasStreak
            ? _HomeScreenState._streakSummaryConservativeHeight * fitScale
            : 0.0;
        final occupiedHeight = promoCardsHeight +
            streakHeight +
            ((hasStreak ? 3 : 2) * gap) +
            bottomPadding;
        final allowPromoGrowth = !hasStreak && baseFitScale >= .99;
        final extraPromoHeight = math.max(
          0.0,
          allowPromoGrowth
              ? contentConstraints.maxHeight - occupiedHeight
              : 0.0,
        );
        final promoHeightUnit =
            promoCardsHeight <= 0 ? 0.0 : extraPromoHeight / promoCardsHeight;
        final grownBackToSchoolHeight =
            backToSchoolHeight * (1 + promoHeightUnit);
        final grownFeynmanHeight = feynmanHeight * (1 + promoHeightUnit);
        final grownNotesHeight = notesHeight * (1 + promoHeightUnit);

        return SingleChildScrollView(
          key: const Key('homeScrollView'),
          padding: EdgeInsets.fromLTRB(
            18,
            0,
            18,
            bottomPadding,
          ),
          child: Column(
            children: [
              if (progressSnapshot != null) ...[
                _homeEntry(
                  intro: intro,
                  ambient: ambient,
                  a: .08,
                  b: .34,
                  dy: 14,
                  dx: -14,
                  ss: .976,
                  tilt: -.012,
                  child: GestureDetector(
                    key: const Key('homeProgressOverviewSection'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onGoalsStreakTap,
                    child: SizedBox(
                      width: double.infinity,
                      child: StreakCard(snapshot: progressSnapshot!),
                    ),
                  ),
                ),
                SizedBox(height: gap),
              ],
              _homeEntry(
                intro: intro,
                ambient: ambient,
                a: .14,
                b: .48,
                dy: 20,
                dx: -24,
                ss: .972,
                tilt: -.02,
                c: Curves.easeOutExpo,
                child: GestureDetector(
                  key: const Key('backToSchoolCard'),
                  behavior: HitTestBehavior.opaque,
                  onTap: PremiumAccessPolicy.entryPointsEnabled
                      ? onPaywallTap
                      : null,
                  child: BackToSchoolCard(
                    h: grownBackToSchoolHeight,
                    phase: phase,
                    onTap: PremiumAccessPolicy.entryPointsEnabled
                        ? onPaywallTap
                        : null,
                  ),
                ),
              ),
              SizedBox(height: gap),
              _homeEntry(
                intro: intro,
                ambient: ambient,
                a: .30,
                b: .70,
                dy: 22,
                dx: 26,
                ss: .972,
                tilt: .018,
                c: Curves.easeOutExpo,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onFeynmanExploreTap,
                  child: FeynmanCard(
                    h: grownFeynmanHeight,
                    phase: phase + .9,
                    introT: _homeSt(
                      intro,
                      .26,
                      .9,
                      c: Curves.easeOutBack,
                    ),
                    onTap: onFeynmanExploreTap,
                  ),
                ),
              ),
              SizedBox(height: gap),
              _homeEntry(
                intro: intro,
                ambient: ambient,
                a: .46,
                b: .90,
                dy: 20,
                dx: -18,
                ss: .972,
                tilt: -.015,
                c: Curves.easeOutExpo,
                child: GestureDetector(
                  key: const Key('createNotesCard'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onCreateSheetTap,
                  child: NotesCard(
                    h: grownNotesHeight,
                    phase: phase + 1.8,
                    onActionTap: onCreateSheetTap,
                  ),
                ),
              ),
              SizedBox(height: gap),
              _homeEntry(
                intro: intro,
                ambient: ambient,
                a: .62,
                b: .98,
                dy: 14,
                dx: 0,
                ss: .978,
                tilt: 0,
                child: const _FlashcardDemoChip(),
              ),
              SizedBox(height: gap),
              _homeEntry(
                intro: intro,
                ambient: ambient,
                a: .72,
                b: 1.0,
                dy: 14,
                dx: 0,
                ss: .978,
                tilt: 0,
                child: const _QuizPracticeChip(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuizPracticeChip extends StatefulWidget {
  const _QuizPracticeChip();

  @override
  State<_QuizPracticeChip> createState() => _QuizPracticeChipState();
}

class _QuizPracticeChipState extends State<_QuizPracticeChip> {
  bool _pressed = false;

  void _open() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => const QuizPracticeScreen(),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _open,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: BoxDecoration(
            color: const Color(0xFFF0EDFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF7C3AED).withValues(alpha: 0.22),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                blurRadius: 10,
                offset: Offset(0, 4),
                spreadRadius: -4,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFF7C3AED),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.quiz_rounded,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Quiz Practice',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1F2532),
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Test your knowledge with 5 quick questions',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6D28D9),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Color(0xFF7C3AED),
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
