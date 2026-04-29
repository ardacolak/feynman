import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/features/auth/application/auth_service.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/header_row.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/promo_cards.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/screens/paywall_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/application/focus_session_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/profile_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/change_language_screen.dart';
import 'package:ogrenme_ui_clone/features/feynman/presentation/screens/feynman_topic_prompt_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/goals_streak_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/progress_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/sheets/create_sheet.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/progress_overview_sections.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/flashcard_demo_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/quiz_practice_screen.dart';

part '../widgets/home_screen/home_content.dart';
part '../widgets/home_screen/home_header.dart';
part '../widgets/home_screen/home_promo_list.dart';
part '../widgets/home_screen/home_animation_helpers.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  static const double _streakSummaryConservativeHeight = 136;
  static const double _backToSchoolBaseHeight = 156;
  static const double _feynmanBaseHeight = 166;
  static const double _notesBaseHeight = 160;
  static const double _quickActionChipBaseHeight = 66;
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

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return _HomeScreenContent(
      mediaQuery: mq,
      authService: _authService,
      intro: intro,
      ambient: ambient,
      plusIn: plusIn,
      progressSnapshot: _progressSnapshot,
      navKey: _navKey,
      onLanguageTap: _openChangeLanguage,
      onProfileTap: _openProfile,
      onPaywallTap: _openPaywall,
      onGoalsStreakTap: _openGoalsStreak,
      onFeynmanExploreTap: _openFeynmanExplore,
      onCreateSheetTap: _openCreateSheet,
      onLibraryTap: _openLibrary,
      onProgressTap: _openProgress,
    );
  }
}
