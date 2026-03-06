import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ogrenme_ui_clone/auth/auth_service.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/header_row.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/promo_cards.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/paywall_screen.dart';
import 'package:ogrenme_ui_clone/profile_screen.dart';
import 'package:ogrenme_ui_clone/screens/change_language_screen.dart';
import 'package:ogrenme_ui_clone/screens/feynman/feynman_explore_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/progress_screen.dart';
import 'package:ogrenme_ui_clone/sheets/create_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final AuthService _authService = AuthService.instance;
  late final AnimationController intro;
  late final AnimationController ambient;
  late final AnimationController plusIn;
  Key _navKey = UniqueKey();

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
  }

  Future<void> _openProgress() async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => const ProgressScreen(),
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

  void _openFeynmanExplore() {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => const FeynmanExploreScreen(),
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
  }

  @override
  void dispose() {
    intro.dispose();
    ambient.dispose();
    plusIn.dispose();
    super.dispose();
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
      double ss = .975,
      Curve c = Curves.easeOutCubic}) {
    final t = st(a, b, c: c);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * dy),
        child: Transform.scale(scale: ss + (1 - ss) * t, child: child),
      ),
    );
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
            child: Column(
              children: [
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: entry(
                      a: 0,
                      b: .22,
                      dy: 10,
                      ss: .985,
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
                                          : 'User')
                                      : 'Baran \u00d6ner';
                          return HeaderRow(
                            onLanguageTap: _openChangeLanguage,
                            displayName: displayName,
                          );
                        },
                      )),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      children: [
                        entry(
                          a: .14,
                          b: .48,
                          dy: 16,
                          ss: .972,
                          c: Curves.easeOutExpo,
                          child: GestureDetector(
                            key: const Key('backToSchoolCard'),
                            behavior: HitTestBehavior.opaque,
                            onTap: _openPaywall,
                            child: BackToSchoolCard(
                              h: 156 * s,
                              phase: p,
                              onTap: _openPaywall,
                            ),
                          ),
                        ),
                        SizedBox(height: 14 * s),
                        entry(
                          a: .30,
                          b: .70,
                          dy: 16,
                          ss: .972,
                          c: Curves.easeOutExpo,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _openFeynmanExplore,
                            child: FeynmanCard(
                              h: 166 * s,
                              phase: p + .9,
                              introT: st(.26, .9, c: Curves.easeOutBack),
                              onTap: _openFeynmanExplore,
                            ),
                          ),
                        ),
                        SizedBox(height: 14 * s),
                        entry(
                          a: .46,
                          b: .90,
                          dy: 16,
                          ss: .972,
                          c: Curves.easeOutExpo,
                          child: GestureDetector(
                            key: const Key('createNotesCard'),
                            behavior: HitTestBehavior.opaque,
                            onTap: _openCreateSheet,
                            child: NotesCard(
                              h: 160 * s,
                              phase: p + 1.8,
                              onActionTap: _openCreateSheet,
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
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
