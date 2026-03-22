import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ogrenme_ui_clone/auth/auth_service.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/header_row.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/promo_cards.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/paywall_screen.dart';
import 'package:ogrenme_ui_clone/progress/focus_session_controller.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';
import 'package:ogrenme_ui_clone/profile_screen.dart';
import 'package:ogrenme_ui_clone/screens/change_language_screen.dart';
import 'package:ogrenme_ui_clone/screens/feynman/feynman_topic_prompt_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/goals_streak_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/progress_screen.dart';
import 'package:ogrenme_ui_clone/sheets/create_sheet.dart';
import 'package:ogrenme_ui_clone/widgets/streak_summary_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  static const double _streakSummaryConservativeHeight = 400;
  static const double _backToSchoolBaseHeight = 156;
  static const double _feynmanBaseHeight = 166;
  static const double _notesBaseHeight = 160;
  static const double _homeCardGap = 12;
  static const double _homeBottomPadding = 12;

  final AuthService _authService = AuthService.instance;
  final FocusSessionController _focusSessionController =
      FocusSessionController.instance;
  late final AnimationController intro;
  late final AnimationController ambient;
  late final AnimationController plusIn;
  ProgressSnapshot? _progressSnapshot;
  Key _navKey = UniqueKey();
  bool _hadFocusSession = false;

  void _openPaywall() {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, __, ___) => const PaywallScreen(),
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
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Future<void> _openLibrary() async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => const LibraryScreen(),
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
    if (!mounted) return;
    setState(() => _navKey = UniqueKey());
  }

  Future<void> _openGoalsStreak() async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => const GoalsStreakScreen(),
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
    if (!mounted) return;
    _loadProgress();
  }

  Future<void> _openProfile() async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => const ProfileScreen(),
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
    if (!mounted) return;
    setState(() => _navKey = UniqueKey());
    _loadProgress();
  }

  Future<void> _openProgress() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ProgressScreen(),
      ),
    );
    if (!mounted) return;
    setState(() => _navKey = UniqueKey());
    _loadProgress();
  }

  Future<void> _openChangeLanguage() async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => const ChangeLanguageScreen(),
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
                begin: const Offset(0, 0.02),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _openCreateSheet() {
    showCreateSheet(context);
  }

  Future<void> _loadProgress() async {
    final snapshot = await ProgressTracker.load();
    if (!mounted) return;
    setState(() => _progressSnapshot = snapshot);
  }

  void _openFeynmanExplore() {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => const FeynmanTopicPromptScreen(),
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
                begin: const Offset(0, 0.024),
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
  void initState() {
    super.initState();
    intro = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..forward();
    ambient = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 4200))
      ..repeat(reverse: true);
    plusIn = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 620))
      ..forward();
    _hadFocusSession = _focusSessionController.hasSession;
    _focusSessionController.addListener(_handleFocusSessionChanged);
    _loadProgress();
  }

  @override
  void dispose() {
    _focusSessionController.removeListener(_handleFocusSessionChanged);
    intro.dispose();
    ambient.dispose();
    plusIn.dispose();
    super.dispose();
  }

  void _handleFocusSessionChanged() {
    final hasSession = _focusSessionController.hasSession;
    if (_hadFocusSession && !hasSession) {
      unawaited(_loadProgress());
    }
    _hadFocusSession = hasSession;
  }

  double st(double a, double b, {Curve c = Curves.easeOutCubic}) {
    final t = ((intro.value - a) / (b - a)).clamp(0.0, 1.0);
    return c.transform(t);
  }

  Widget entry(
      {required Widget child,
      required double a,
      required double b,
      double dy = 14,
      double dx = 0,
      double ss = .975,
      double tilt = 0,
      Curve c = Curves.easeOutCubic}) {
    final raw = st(a, b, c: c);
    final settle = st(a, b, c: Curves.easeOutBack);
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
      opacity: t.clamp(0.0, 1.0),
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

    final baseCardsHeight =
        (_backToSchoolBaseHeight + _feynmanBaseHeight + _notesBaseHeight) *
            responsiveScale;
    final streakHeight =
        hasStreak ? _streakSummaryConservativeHeight * responsiveScale : 0;
    final gapCount = hasStreak ? 3 : 2;
    final naturalHeight = baseCardsHeight +
        streakHeight +
        (gapCount * _homeCardGap * responsiveScale) +
        (_homeBottomPadding * responsiveScale);

    return (viewportHeight / naturalHeight).clamp(0.7, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final sx = (mq.size.width / 390).clamp(0.92, 1.08);
    final vy = (mq.size.height / 844).clamp(0.78, 1.0);
    final s = (sx * vy).clamp(0.74, 1.0);

    return AnimatedBuilder(
      animation: Listenable.merge([intro, ambient, plusIn]),
      builder: (context, _) {
        final p = ambient.value * math.pi * 2;
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: entry(
                      a: 0,
                      b: .22,
                      dy: 10,
                      dx: -8,
                      ss: .985,
                      tilt: -.01,
                      child: StreamBuilder<User?>(
                        stream: _authService.authStateChanges(),
                        initialData: _authService.currentUser,
                        builder: (context, snapshot) {
                          final user = snapshot.data;
                          final userName = user?.displayName?.trim();
                          final userEmail = user?.email?.trim();
                          final emailFallback =
                              (userEmail != null && userEmail.contains('@'))
                                  ? userEmail.split('@').first
                                  : null;
                          final displayName =
                              (userName != null && userName.isNotEmpty)
                                  ? userName
                                  : user != null
                                      ? ((emailFallback != null &&
                                              emailFallback.isNotEmpty)
                                          ? emailFallback
                                          : context.l10n.guestUser)
                                      : context.l10n.guestUser;
                          return HeaderRow(
                            onLanguageTap: _openChangeLanguage,
                            onProfileTap: _openProfile,
                            displayName: displayName,
                          );
                        },
                      )),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, contentConstraints) {
                      final hasStreak = _progressSnapshot != null;
                      final baseFitScale = _homeContentFitScale(
                        viewportHeight: contentConstraints.maxHeight,
                        hasStreak: hasStreak,
                        responsiveScale: s,
                      );
                      final fitScale = baseFitScale;
                      final gap =
                          (10 * s * fitScale).clamp(6.0, 12.0).toDouble();
                      final bottomPadding = (_homeBottomPadding * fitScale)
                          .clamp(8.0, 12.0)
                          .toDouble();
                      final backToSchoolHeight =
                          _backToSchoolBaseHeight * s * fitScale;
                      final feynmanHeight = _feynmanBaseHeight * s * fitScale;
                      final notesHeight = _notesBaseHeight * s * fitScale;
                      final promoCardsHeight =
                          backToSchoolHeight + feynmanHeight + notesHeight;
                      final streakHeight = hasStreak
                          ? _streakSummaryConservativeHeight * fitScale
                          : 0.0;
                      final occupiedHeight = promoCardsHeight +
                          streakHeight +
                          ((hasStreak ? 3 : 2) * gap) +
                          bottomPadding;
                      final allowPromoGrowth =
                          !hasStreak && baseFitScale >= .99;
                      final extraPromoHeight = math.max(
                        0.0,
                        allowPromoGrowth
                            ? contentConstraints.maxHeight - occupiedHeight
                            : 0.0,
                      );
                      final promoHeightUnit = promoCardsHeight <= 0
                          ? 0.0
                          : extraPromoHeight / promoCardsHeight;
                      final grownBackToSchoolHeight =
                          backToSchoolHeight * (1 + promoHeightUnit);
                      final grownFeynmanHeight =
                          feynmanHeight * (1 + promoHeightUnit);
                      final grownNotesHeight =
                          notesHeight * (1 + promoHeightUnit);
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
                            if (_progressSnapshot != null) ...[
                              entry(
                                a: .08,
                                b: .34,
                                dy: 14,
                                dx: -14,
                                ss: .976,
                                tilt: -.012,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: StreakSummaryCard(
                                    snapshot: _progressSnapshot!,
                                    onTap: _openGoalsStreak,
                                    density: fitScale,
                                  ),
                                ),
                              ),
                              SizedBox(height: gap),
                            ],
                            entry(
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
                                onTap: _openPaywall,
                                child: BackToSchoolCard(
                                  h: grownBackToSchoolHeight,
                                  phase: p,
                                  onTap: _openPaywall,
                                ),
                              ),
                            ),
                            SizedBox(height: gap),
                            entry(
                              a: .30,
                              b: .70,
                              dy: 22,
                              dx: 26,
                              ss: .972,
                              tilt: .018,
                              c: Curves.easeOutExpo,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _openFeynmanExplore,
                                child: FeynmanCard(
                                  h: grownFeynmanHeight,
                                  phase: p + .9,
                                  introT: st(.26, .9, c: Curves.easeOutBack),
                                  onTap: _openFeynmanExplore,
                                ),
                              ),
                            ),
                            SizedBox(height: gap),
                            entry(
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
                                onTap: _openCreateSheet,
                                child: NotesCard(
                                  h: grownNotesHeight,
                                  phase: p + 1.8,
                                  onActionTap: _openCreateSheet,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: ThemedBottomDockNav(
            key: _navKey,
            safeBottom: mq.padding.bottom,
            introT: Curves.easeOutBack.transform(plusIn.value),
            initialIndex: 0,
            onPlusTap: _openCreateSheet,
            onTabSelected: (index) {
              if (index == 1) {
                _openLibrary();
              } else if (index == 3) {
                _openProgress();
              } else if (index == 4) {
                _openProfile();
              }
            },
          ),
        );
      },
    );
  }
}
