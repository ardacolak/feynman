part of '../../screens/home_screen.dart';

double _homeSt(
  AnimationController intro,
  double a,
  double b, {
  Curve c = Curves.easeOutCubic,
}) {
  final t = ((intro.value - a) / (b - a)).clamp(0.0, 1.0).toDouble();
  return c.transform(t);
}

Widget _homeEntry({
  required AnimationController intro,
  required AnimationController ambient,
  required Widget child,
  required double a,
  required double b,
  double dy = 14,
  double dx = 0,
  double ss = .975,
  double tilt = 0,
  Curve c = Curves.easeOutCubic,
}) {
  final raw = _homeSt(intro, a, b, c: c);
  final settle = _homeSt(intro, a, b, c: Curves.easeOutBack);
  final introStuck = !intro.isAnimating && intro.value < 0.08;
  final t = introStuck ? 1.0 : raw;
  final settleT = introStuck ? 1.0 : settle;
  final overshoot = math.max(0.0, settleT - 1.0);
  final idleActive = intro.value > b;
  final idleWave = idleActive
      ? math.sin(((ambient.value + (a * 0.73)) * math.pi * 2)) * 0.9
      : 0.0;
  final idleTilt = idleActive
      ? math.sin(((ambient.value * 0.6) + (a * 0.4)) * math.pi * 2) *
          tilt *
          0.16
      : 0.0;
  return Opacity(
    opacity: t.clamp(0.0, 1.0).toDouble(),
    child: Transform.translate(
      offset: Offset(
        (1 - t) * dx,
        ((1 - t) * dy) - (overshoot * dy * 0.55) + idleWave,
      ),
      child: Transform.rotate(
        angle: ((1 - t) * tilt) + idleTilt,
        child: Transform.scale(
          scale: ss + (1 - ss) * settleT,
          child: child,
        ),
      ),
    ),
  );
}

double _homeContentFitScale({
  required double viewportHeight,
  required bool hasStreak,
  required double responsiveScale,
}) {
  if (viewportHeight <= 0) return 1;

  final baseCardsHeight = (_HomeScreenState._backToSchoolBaseHeight +
          _HomeScreenState._feynmanBaseHeight +
          _HomeScreenState._notesBaseHeight) *
      responsiveScale;
  final streakHeight = hasStreak
      ? _HomeScreenState._streakSummaryConservativeHeight * responsiveScale
      : 0;
  final quickActionChipsHeight =
      _HomeScreenState._quickActionChipBaseHeight * responsiveScale * 2;
  final gapCount = hasStreak ? 5 : 4;
  final naturalHeight = baseCardsHeight +
      streakHeight +
      quickActionChipsHeight +
      (gapCount * _HomeScreenState._homeCardGap * responsiveScale) +
      (_HomeScreenState._homeBottomPadding * responsiveScale);

  return (viewportHeight / naturalHeight).clamp(0.7, 1.0).toDouble();
}
