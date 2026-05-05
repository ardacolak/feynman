part of '../../screens/home_screen.dart';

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
        final occupiedHeight =
            promoCardsHeight + streakHeight + ((hasStreak ? 3 : 2) * gap) + bottomPadding;
        final allowPromoGrowth = baseFitScale >= .99;
        final extraPromoHeight = math.max(
          0.0,
          allowPromoGrowth
              ? contentConstraints.maxHeight - occupiedHeight
              : 0.0,
        );
        final expandableHeight = promoCardsHeight + streakHeight;
        final promoHeightUnit =
            expandableHeight <= 0 ? 0.0 : extraPromoHeight / expandableHeight;
        final grownBackToSchoolHeight =
            backToSchoolHeight * (1 + promoHeightUnit);
        final grownFeynmanHeight = feynmanHeight * (1 + promoHeightUnit);
        final grownNotesHeight = notesHeight * (1 + promoHeightUnit);
        final grownStreakScale = hasStreak ? fitScale * (1 + promoHeightUnit) : fitScale;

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
                      child: StreakCard(
                        snapshot: progressSnapshot!,
                        scale: grownStreakScale,
                      ),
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
                    onActionTap: onCreateSheetTap,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
