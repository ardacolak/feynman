import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/auth/auth_service.dart' as real_auth;
import 'package:ogrenme_ui_clone/auth/guest_session.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/screens/home_screen.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/screens/privacy_policy_screen.dart';
import 'package:ogrenme_ui_clone/subscription/subscription_service.dart';
import 'package:ogrenme_ui_clone/screens/terms_screen.dart';

class AppStartGate extends StatefulWidget {
  const AppStartGate({super.key});

  @override
  State<AppStartGate> createState() => _AppStartGateState();
}

class _AppStartGateState extends State<AppStartGate> {
  final real_auth.AuthService _authService = real_auth.AuthService.instance;
  final GuestSession _guestSession = GuestSession.instance;
  final SubscriptionService _subscriptionService = SubscriptionService.instance;
  late bool _loggedIn;
  bool _ready = false;
  StreamSubscription<Object?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _loggedIn = false;
    _guestSession.addListener(_handleGuestSessionChanged);
    _restoreSession();
    if (_authService.isReady) {
      _authSubscription = _authService.authStateChanges().listen((user) {
        if (!mounted) return;
        unawaited(_syncSubscriptionSession(user: user));
        _applyEntryState(userSignedIn: user != null);
      });
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _guestSession.removeListener(_handleGuestSessionChanged);
    super.dispose();
  }

  Future<void> _restoreSession() async {
    await _guestSession.ensureInitialized();
    await _syncSubscriptionSession(user: _authService.currentUser);
    if (!mounted) return;
    _applyEntryState();
  }

  void _handleGuestSessionChanged() {
    if (!mounted) return;
    unawaited(_syncSubscriptionSession(user: _authService.currentUser));
    _applyEntryState();
  }

  Future<void> _syncSubscriptionSession({
    required User? user,
  }) {
    if (_guestSession.isEnabled) {
      return _subscriptionService.syncCustomerSession();
    }

    return _subscriptionService.syncCustomerSession(
      customerUserId: user?.uid,
      email: user?.email,
      displayName: user?.displayName,
    );
  }

  void _applyEntryState({bool? userSignedIn}) {
    final nextLoggedIn = _guestSession.isEnabled ||
        !_authService.isReady ||
        (userSignedIn ?? _authService.currentUser != null);
    if (_ready && _loggedIn == nextLoggedIn) return;
    setState(() {
      _loggedIn = nextLoggedIn;
      _ready = true;
    });
  }

  void _handleSignedIn() {
    if (!mounted) return;
    _applyEntryState(userSignedIn: true);
  }

  Future<void> _handleContinueAsGuest() async {
    await _guestSession.enable();
    if (!mounted) return;
    _applyEntryState(userSignedIn: false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4E1C4),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_loggedIn) return const HomeScreen();
    return WelcomeLoginScreen(
      authService: _authService,
      onSignedIn: _handleSignedIn,
      onContinueAsGuest: _handleContinueAsGuest,
    );
  }
}

class WelcomeLoginScreen extends StatefulWidget {
  final real_auth.AuthService authService;
  final VoidCallback? onSignedIn;
  final Future<void> Function()? onContinueAsGuest;

  const WelcomeLoginScreen({
    super.key,
    required this.authService,
    this.onSignedIn,
    this.onContinueAsGuest,
  });

  @override
  State<WelcomeLoginScreen> createState() => _WelcomeLoginScreenState();
}

class _WelcomeLoginScreenState extends State<WelcomeLoginScreen> {
  bool _loading = false;

  Future<void> _onGoogleTap() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final result = await widget.authService.signInWithGoogle();
      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.googleSignInCancelled)),
        );
        return;
      }
    } on StateError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message.toString())),
      );
      return;
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.googleSignInFailed('$e'))),
      );
      return;
    } finally {
      if (mounted) setState(() => _loading = false);
    }

    await GuestSession.instance.clear();
    if (!mounted) return;

    if (widget.onSignedIn != null) {
      widget.onSignedIn!.call();
      return;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => const HomeScreen(),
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
                begin: const Offset(0, 0.015),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Future<void> _onSkipTap() async {
    if (_loading) return;
    if (widget.onContinueAsGuest != null) {
      await widget.onContinueAsGuest!.call();
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
  }

  void _openTerms() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TermsScreen()),
    );
  }

  void _openPrivacy() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xFFF4E1C4),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              const SizedBox(height: 16),
              _HeroIllustration(width: width),
              const SizedBox(height: 18),
              Text(
                context.l10n.appTaglineTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF101318),
                  fontSize: 24,
                  height: 1.0,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.appTaglineSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF131722),
                  fontSize: 18,
                  height: 1.08,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _BottomLoginPanel(
                  loading: _loading,
                  onGoogleTap: _onGoogleTap,
                  onSkipTap: _onSkipTap,
                  onTermsTap: _openTerms,
                  onPrivacyTap: _openPrivacy,
                ),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomLoginPanel extends StatelessWidget {
  final bool loading;
  final VoidCallback onGoogleTap;
  final Future<void> Function() onSkipTap;
  final VoidCallback onTermsTap;
  final VoidCallback onPrivacyTap;

  const _BottomLoginPanel({
    required this.loading,
    required this.onGoogleTap,
    required this.onSkipTap,
    required this.onTermsTap,
    required this.onPrivacyTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              context.l10n.welcomeTo,
              style: const TextStyle(
                fontSize: 27,
                height: 1.0,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F121A),
                letterSpacing: -0.4,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF31363F),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Feynman AI',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: loading ? null : onGoogleTap,
          child: Container(
            height: 74,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              border: Border.all(color: const Color(0xFF343942), width: 2.6),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFF363B44),
                  offset: Offset(0, 8),
                  blurRadius: 0,
                  spreadRadius: -2,
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _GoogleGlyph(),
                    const SizedBox(width: 14),
                    if (loading)
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    else
                      Text(
                        context.l10n.signInWithGoogle,
                        style: const TextStyle(
                          fontSize: 21,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2B2F38),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        TextButton(
          key: const Key('skipForNowButton'),
          onPressed: loading ? null : onSkipTap,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF4A4F5D),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          child: Text(context.l10n.skipForNow),
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 4,
          children: [
            const Icon(
              Icons.verified_user_rounded,
              size: 19,
              color: Color(0xFF7A7E88),
            ),
            Text(
              context.l10n.accountSecure,
              style: const TextStyle(
                color: Color(0xFF707682),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          context.l10n.byContinuingAgree,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF7A7F8A),
            fontSize: 16,
            height: 1.35,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            GestureDetector(
              onTap: onTermsTap,
              child: Text(
                context.l10n.termsOfService,
                style: const TextStyle(
                  color: Color(0xFF2B2F38),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              ' ${context.l10n.andWord} ',
              style: const TextStyle(
                color: Color(0xFF7A7F8A),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            GestureDetector(
              onTap: onPrivacyTap,
              child: Text(
                context.l10n.privacyPolicy,
                style: const TextStyle(
                  color: Color(0xFF2B2F38),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GoogleGlyph extends StatelessWidget {
  const _GoogleGlyph();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      height: 26,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(24, 24),
            painter: _GoogleGlyphPainter(),
          ),
        ],
      ),
    );
  }
}

class _GoogleGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final r = math.min(size.width, size.height) / 2 - 2;
    final c = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: c, radius: r);

    stroke.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -1.12, 1.72, false, stroke);
    stroke.color = const Color(0xFFFBBC04);
    canvas.drawArc(rect, 0.60, 1.10, false, stroke);
    stroke.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 1.72, 1.25, false, stroke);
    stroke.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, 2.95, 1.18, false, stroke);

    final bar = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.56, size.height * 0.52),
      Offset(size.width * 0.88, size.height * 0.52),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeroIllustration extends StatelessWidget {
  final double width;
  const _HeroIllustration({required this.width});

  @override
  Widget build(BuildContext context) {
    final h = (width * 0.62).clamp(236.0, 328.0);
    return Container(
      width: double.infinity,
      height: h,
      decoration: BoxDecoration(
        color: const Color(0xFFE5C594),
        borderRadius: BorderRadius.circular(26),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final hh = constraints.maxHeight;
          return Stack(
            children: [
              Positioned(
                left: w * 0.36,
                top: hh * 0.10,
                child: _Board(width: w * 0.38, height: hh * 0.56),
              ),
              Positioned(
                left: w * 0.08,
                bottom: hh * 0.07,
                child: _RaccoonCharacter(
                  size: w * 0.30,
                  outfit: const Color(0xFF3E74B7),
                  accent: const Color(0xFFEF7A3E),
                ),
              ),
              Positioned(
                right: w * 0.08,
                bottom: hh * 0.08,
                child: _RaccoonCharacter(
                  size: w * 0.24,
                  outfit: const Color(0xFFD7D9DE),
                  accent: const Color(0xFFE77A4A),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Board extends StatelessWidget {
  final double width;
  final double height;
  const _Board({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF6E4E38),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4E3626), width: 4),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF3A2A1F),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Icon(
              Icons.psychology_alt_outlined,
              size: 44,
              color: Color(0xFFE6CA8A),
            ),
          ),
        ),
      ),
    );
  }
}

class _RaccoonCharacter extends StatelessWidget {
  final double size;
  final Color outfit;
  final Color accent;

  const _RaccoonCharacter({
    required this.size,
    required this.outfit,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final head = size * 0.58;
    final bodyW = size * 0.64;
    final bodyH = size * 0.52;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: bodyW,
              height: bodyH,
              decoration: BoxDecoration(
                color: outfit,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF4A3A30), width: 3),
              ),
            ),
          ),
          Positioned(
            top: size * 0.08,
            child: Container(
              width: head,
              height: head,
              decoration: BoxDecoration(
                color: const Color(0xFFD8C9B6),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF4A3A30), width: 3),
              ),
            ),
          ),
          Positioned(
            top: size * 0.20,
            child: Container(
              width: head * 0.86,
              height: head * 0.34,
              decoration: BoxDecoration(
                color: const Color(0xFF2D2724),
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
          Positioned(
            top: size * 0.25,
            left: size * 0.31,
            child: const CircleAvatar(radius: 4, backgroundColor: Colors.white),
          ),
          Positioned(
            top: size * 0.25,
            right: size * 0.31,
            child: const CircleAvatar(radius: 4, backgroundColor: Colors.white),
          ),
          Positioned(
            bottom: size * 0.10,
            child: Icon(Icons.favorite_rounded, size: 18, color: accent),
          ),
        ],
      ),
    );
  }
}
