import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ogrenme_ui_clone/app/app_version_info.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/app/widgets/animated_fire_icon.dart';
import 'package:ogrenme_ui_clone/features/ai/presentation/providers/ai_provider.dart';
import 'package:ogrenme_ui_clone/features/auth/application/auth_service.dart';
import 'package:ogrenme_ui_clone/features/auth/data/firebase_bootstrap.dart';
import 'package:ogrenme_ui_clone/features/auth/application/guest_session.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/promo_cards.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';
import 'package:ogrenme_ui_clone/localization/formatters.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/screens/paywall_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/account_status_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/change_language_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/delete_account_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/help_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/privacy_policy_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/rate_app_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/progress_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/share_app_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/terms_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/version_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/sheets/create_sheet.dart';
import 'package:provider/provider.dart';

part '../widgets/profile_screen/profile_content.dart';
part '../widgets/profile_screen/profile_header.dart';
part '../widgets/profile_screen/profile_settings_sections.dart';
part '../widgets/profile_screen/profile_setting_row.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;
  final AuthService _authService = AuthService.instance;
  final GuestSession _guestSession = GuestSession.instance;
  bool _authBusy = false;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);
    _guestSession.ensureInitialized();
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  Future<void> _pushScreen(Widget page) async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => page,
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
                begin: const Offset(0, 0.022),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Future<void> _showLogoutDialog() async {
    final logout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            context.l10n.logoutQuestion,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          content: Text(context.l10n.logoutPrompt),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                context.l10n.logout,
                style: const TextStyle(color: Color(0xFFE25E62)),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || logout != true) return;
    setState(() => _authBusy = true);
    try {
      await _guestSession.clear();
      if (_authService.currentUser != null) {
        await _authService.signOut();
      }
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (_) {
      _showToast(context.l10n.googleSignOutFailed);
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_authBusy) return;
    final l10n = context.l10n;
    setState(() => _authBusy = true);
    try {
      final result = await _authService.signInWithGoogle();
      if (result == null) {
        _showToast(l10n.googleSignInCancelled);
      } else {
        await _guestSession.clear();
      }
    } on StateError catch (error) {
      if (!mounted) return;
      final message = error.message.toString().trim();
      _showToast(
        message.isEmpty ? _firebaseConfigMessage(context) : message,
      );
    } catch (e) {
      final error = e.toString();
      if (error.contains('ApiException: 10') ||
          error.contains('DEVELOPER_ERROR')) {
        _showToast(
          'Google girisi Firebase OAuth eslesmesi nedeniyle basarisiz oldu. '
          'Firebase Console > Project settings > Android app (ai.feynman.mobile) '
          'icin debug SHA-1 ekleyip google-services.json dosyasini yeniden indirmen gerekiyor.',
        );
        return;
      }
      final short =
          error.length > 120 ? '${error.substring(0, 120)}...' : error;
      _showToast(l10n.googleSignInFailed(short));
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _firebaseConfigMessage(BuildContext context) {
    final reason = FirebaseBootstrap.failureReason?.trim();
    if (reason != null && reason.isNotEmpty) {
      return reason;
    }
    return context.l10n.firebaseConfigHint;
  }

  String _formatJoinedDate(User? user) {
    final created = user?.metadata.creationTime;
    return AppFormatters.joinedDate(context, created);
  }

  PageRouteBuilder<void> _buildReplacementRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => page,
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
              begin: const Offset(0, 0.022),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  void _handleBottomTabSelected(int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (index == 1) {
      Navigator.of(context).pushReplacement(
        _buildReplacementRoute(const LibraryScreen()),
      );
    } else if (index == 3) {
      Navigator.of(context).pushReplacement(
        _buildReplacementRoute(const ProgressScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return StreamBuilder<User?>(
      stream: _authService.authStateChanges(),
      initialData: _authService.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        final firebaseReady = _authService.isReady;
        final signedIn = user != null;
        final displayName =
            (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
                ? user.displayName!.trim()
                : context.l10n.guestUser;
        final email = (user?.email != null && user!.email!.trim().isNotEmpty)
            ? user.email!.trim()
            : context.l10n.syncYourProfileHint;

        return AnimatedBuilder(
          animation: _ambient,
          builder: (context, _) {
            return _ProfileScreenContent(
              safeBottom: mq.padding.bottom,
              user: user,
              firebaseReady: firebaseReady,
              signedIn: signedIn,
              displayName: displayName,
              email: email,
              joinedDate: _formatJoinedDate(user),
              firebaseConfigMessage: _firebaseConfigMessage(context),
              authBusy: _authBusy,
              promoPhase: _ambient.value * 6.28318,
              onGoogleSignIn: _authBusy ? null : _signInWithGoogle,
              onPaywallTap: PremiumAccessPolicy.entryPointsEnabled
                  ? () => _pushScreen(const PaywallScreen())
                  : null,
              onAccountStatusTap: () =>
                  _pushScreen(const AccountStatusScreen()),
              onVersionTap: () => _pushScreen(const VersionScreen()),
              onRateTap: () => _pushScreen(const RateAppScreen()),
              onShareTap: () => _pushScreen(const ShareAppScreen()),
              onChangeLanguageTap: () =>
                  _pushScreen(const ChangeLanguageScreen()),
              onHelpTap: () => _pushScreen(const HelpScreen()),
              onPrivacyTap: () => _pushScreen(const PrivacyPolicyScreen()),
              onTermsTap: () => _pushScreen(const TermsScreen()),
              onLogoutTap: _authBusy ? null : _showLogoutDialog,
              onDeleteAccountTap: () =>
                  _pushScreen(const DeleteAccountScreen()),
              onPlusTap: () => showCreateSheet(context),
              onTabSelected: _handleBottomTabSelected,
            );
          },
        );
      },
    );
  }
}
