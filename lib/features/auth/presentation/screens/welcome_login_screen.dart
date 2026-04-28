import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_illustrations.dart';
import 'package:ogrenme_ui_clone/features/auth/application/auth_service.dart'
    as real_auth;
import 'package:ogrenme_ui_clone/features/auth/application/guest_session.dart';
import 'package:ogrenme_ui_clone/features/onboarding/presentation/screens/onboarding_gate.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/privacy_policy_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/terms_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';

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
    if (!mounted) return;
    _applyEntryState();
    unawaited(_syncSubscriptionSession(user: _authService.currentUser));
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
        backgroundColor: Color(0xFFF7E3C4),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_loggedIn) return const OnboardingGate();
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
  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;

  const WelcomeLoginScreen({
    super.key,
    required this.authService,
    this.onSignedIn,
    this.onContinueAsGuest,
    this.onTermsTap,
    this.onPrivacyTap,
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
        pageBuilder: (_, __, ___) => const OnboardingGate(),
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
      MaterialPageRoute<void>(builder: (_) => const OnboardingGate()),
    );
  }

  void _openTerms() {
    if (widget.onTermsTap != null) {
      widget.onTermsTap!.call();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TermsScreen()),
    );
  }

  void _openPrivacy() {
    if (widget.onPrivacyTap != null) {
      widget.onPrivacyTap!.call();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = context.l10n.appTaglineTitle.replaceAll('"', '');
    final subtitle = context.l10n.appTaglineSubtitle;

    return Scaffold(
      backgroundColor: const Color(0xFFF8E9D2),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF7ED),
              Color(0xFFF8E4C5),
              Color(0xFFF3D5AA),
            ],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = math.min(constraints.maxWidth - 40, 540.0);
              final titleSize = maxWidth < 360 ? 30.0 : 38.0;
              final subtitleSize = maxWidth < 360 ? 18.0 : 22.0;

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  18,
                  20,
                  24 + MediaQuery.of(context).padding.bottom,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Column(
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF251713),
                            fontSize: titleSize,
                            height: 1.02,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF2E1F18),
                            fontSize: subtitleSize,
                            height: 1.18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _HeroScene(maxWidth: maxWidth),
                        const SizedBox(height: 14),
                        _WelcomeHeading(maxWidth: maxWidth),
                        const SizedBox(height: 22),
                        _GoogleActionButton(
                          loading: _loading,
                          onPressed: _onGoogleTap,
                        ),
                        const SizedBox(height: 14),
                        TextButton(
                          key: const Key('skipForNowButton'),
                          onPressed:
                              _loading ? null : () => unawaited(_onSkipTap()),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF4D4038),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 6,
                            ),
                            textStyle: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          child: Text(context.l10n.skipForNow),
                        ),
                        const SizedBox(height: 8),
                        const _SecurityLine(),
                        const SizedBox(height: 14),
                        Text(
                          context.l10n.byContinuingAgree,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF6D5A4E),
                            fontSize: 15,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _FooterLinkButton(
                              key: const Key('termsOfServiceLink'),
                              label: context.l10n.termsOfService,
                              onTap: _openTerms,
                            ),
                            Text(
                              ' ${context.l10n.andWord} ',
                              style: const TextStyle(
                                color: Color(0xFF6D5A4E),
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            _FooterLinkButton(
                              key: const Key('privacyPolicyLink'),
                              label: context.l10n.privacyPolicy,
                              onTap: _openPrivacy,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroScene extends StatelessWidget {
  final double maxWidth;

  const _HeroScene({required this.maxWidth});

  @override
  Widget build(BuildContext context) {
    final sceneHeight = (maxWidth * 1.14).clamp(430.0, 620.0);
    final assetHeight = sceneHeight * 0.88;

    return SizedBox(
      height: sceneHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: maxWidth * 0.01,
            right: maxWidth * 0.01,
            top: sceneHeight * 0.13,
            bottom: sceneHeight * 0.04,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(sceneHeight * 0.24),
                gradient: const RadialGradient(
                  center: Alignment(0, -0.1),
                  radius: 1.04,
                  colors: [
                    Color(0xFFFFFEFA),
                    Color(0xFFFFF0D3),
                    Color(0xFFF5C977),
                  ],
                  stops: [0.0, 0.58, 1.0],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x44F0B85C),
                    blurRadius: 48,
                    spreadRadius: 10,
                    offset: Offset(0, 24),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: maxWidth * 0.02,
            right: maxWidth * 0.02,
            top: sceneHeight * 0.17,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0x99FFF6CF),
                    const Color(0x22FFD071).withOpacity(0.6),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            left: maxWidth * 0.04,
            top: sceneHeight * 0.53,
            child: Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                color: Color(0x66F5B255),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: maxWidth * 0.05,
            top: sceneHeight * 0.48,
            child: Container(
              width: 15,
              height: 15,
              decoration: const BoxDecoration(
                color: Color(0x55F0C672),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: maxWidth * 0.02,
            top: sceneHeight * 0.39,
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: Color(0xAAE6B252),
            ),
          ),
          Positioned(
            right: maxWidth * 0.01,
            top: sceneHeight * 0.60,
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: Color(0xAACC9850),
            ),
          ),
          Positioned(
            bottom: sceneHeight * 0.02,
            child: SizedBox(
              width: maxWidth * 0.92,
              height: assetHeight,
              child: Container(
                decoration: const BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x16000000),
                      blurRadius: 28,
                      offset: Offset(0, 18),
                    ),
                  ],
                ),
                child: Image.asset(
                  WelcomeIllustrations.hero,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeHeading extends StatelessWidget {
  final double maxWidth;

  const _WelcomeHeading({required this.maxWidth});

  @override
  Widget build(BuildContext context) {
    final titleSize = maxWidth < 360 ? 28.0 : 34.0;
    final chipSize = maxWidth < 360 ? 26.0 : 32.0;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        Text(
          context.l10n.welcomeTo,
          style: TextStyle(
            color: const Color(0xFF281814),
            fontSize: titleSize,
            height: 1.0,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF43372F),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x29000000),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Text(
            'Feynman AI',
            style: TextStyle(
              color: Colors.white,
              fontSize: chipSize,
              height: 1.0,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _GoogleActionButton extends StatelessWidget {
  final bool loading;
  final Future<void> Function() onPressed;

  const _GoogleActionButton({
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('googleSignInButton'),
        borderRadius: BorderRadius.circular(24),
        onTap: loading ? null : () => unawaited(onPressed()),
        child: Ink(
          height: 84,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF473930), width: 2.7),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF514037),
                offset: Offset(0, 10),
                blurRadius: 0,
                spreadRadius: -2,
              ),
              BoxShadow(
                color: Color(0x26FFFFFF),
                offset: Offset(0, 6),
                blurRadius: 26,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _GoogleGlyph(),
                    const SizedBox(width: 16),
                    if (loading)
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Color(0xFF473930),
                        ),
                      )
                    else
                      Text(
                        context.l10n.signInWithGoogle,
                        style: const TextStyle(
                          color: Color(0xFF2D221C),
                          fontSize: 21,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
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

class _SecurityLine extends StatelessWidget {
  const _SecurityLine();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFFD2C0B3),
            borderRadius: BorderRadius.circular(17),
          ),
          child: const Icon(
            Icons.verified_user_rounded,
            size: 20,
            color: Color(0xFF69584B),
          ),
        ),
        Text(
          context.l10n.accountSecure,
          style: const TextStyle(
            color: Color(0xFF6D5A4E),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _FooterLinkButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLinkButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF34261F),
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _GoogleGlyph extends StatelessWidget {
  const _GoogleGlyph();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 28,
      height: 28,
      child: CustomPaint(
        size: Size(28, 28),
        painter: _GoogleGlyphPainter(),
      ),
    );
  }
}

class _GoogleGlyphPainter extends CustomPainter {
  const _GoogleGlyphPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;

    final radius = math.min(size.width, size.height) / 2 - 2.5;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    stroke.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -1.10, 1.70, false, stroke);
    stroke.color = const Color(0xFFFBBC04);
    canvas.drawArc(rect, 0.58, 1.08, false, stroke);
    stroke.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 1.70, 1.28, false, stroke);
    stroke.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, 2.95, 1.18, false, stroke);

    final bar = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.56, size.height * 0.52),
      Offset(size.width * 0.90, size.height * 0.52),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
