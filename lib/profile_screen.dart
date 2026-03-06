import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:ogrenme_ui_clone/auth/auth_service.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/promo_cards.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';
import 'package:ogrenme_ui_clone/paywall_screen.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';
import 'package:ogrenme_ui_clone/screens/account_status_screen.dart';
import 'package:ogrenme_ui_clone/screens/change_language_screen.dart';
import 'package:ogrenme_ui_clone/screens/delete_account_screen.dart';
import 'package:ogrenme_ui_clone/screens/help_screen.dart';
import 'package:ogrenme_ui_clone/screens/privacy_policy_screen.dart';
import 'package:ogrenme_ui_clone/screens/rate_app_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/goals_streak_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/progress_screen.dart';
import 'package:ogrenme_ui_clone/screens/share_app_screen.dart';
import 'package:ogrenme_ui_clone/screens/terms_screen.dart';
import 'package:ogrenme_ui_clone/screens/version_screen.dart';
import 'package:ogrenme_ui_clone/widgets/streak_summary_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;
  final AuthService _authService = AuthService.instance;
  ProgressSnapshot? _progressSnapshot;
  bool _authBusy = false;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);
    _loadProgress();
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
          title: const Text(
            'Logout?',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: const Text('You will need to sign in again.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Logout',
                style: TextStyle(color: Color(0xFFE25E62)),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || logout != true) return;
    setState(() => _authBusy = true);
    try {
      await _authService.signOut();
      _showToast('Signed out.');
    } catch (_) {
      _showToast('Sign out failed. Please try again.');
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_authBusy) return;
    setState(() => _authBusy = true);
    try {
      final result = await _authService.signInWithGoogle();
      if (result == null) {
        _showToast('Google sign-in was cancelled.');
      }
    } on StateError catch (_) {
      _showToast('Firebase is not configured. Add google-services.json first.');
    } catch (e) {
      final error = e.toString();
      final short =
          error.length > 120 ? '${error.substring(0, 120)}...' : error;
      _showToast('Google sign-in failed: $short');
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

  String _formatJoinedDate(User? user) {
    final created = user?.metadata.creationTime;
    if (created == null) return 'Join date unavailable';
    return 'Joined ${DateFormat('dd MMM yyyy').format(created)}';
  }

  Widget _buildProfileAvatar(User? user) {
    final photo = user?.photoURL;
    if (photo != null && photo.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          photo,
          width: 118,
          height: 118,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.person_rounded,
            color: Colors.white,
            size: 68,
          ),
        ),
      );
    }
    return const Icon(
      Icons.person_rounded,
      color: Colors.white,
      size: 68,
    );
  }

  Future<void> _loadProgress() async {
    final snapshot = await ProgressTracker.load();
    if (!mounted) return;
    setState(() => _progressSnapshot = snapshot);
  }

  Future<void> _openGoalsStreak() async {
    await _pushScreen(const GoalsStreakScreen());
    if (!mounted) return;
    _loadProgress();
  }

  Future<void> _openProgress() async {
    await _pushScreen(const ProgressScreen());
    if (!mounted) return;
    _loadProgress();
  }

  Widget _sectionGroup(List<Widget> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6E6EA)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1)
              const Divider(height: 1, thickness: 1, color: Color(0xFFEDEEF1)),
          ],
        ],
      ),
    );
  }

  Widget _settingRow({
    Key? rowKey,
    required IconData icon,
    required Color iconColor,
    required String title,
    String? trailingText,
    bool showChevron = false,
    Color titleColor = const Color(0xFF121420),
    Color? trailingColor,
    Color? tileColor,
    VoidCallback? onTap,
  }) {
    return Material(
      key: rowKey,
      color: tileColor ?? Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 27),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 26 * 0.56,
                    color: titleColor,
                    fontWeight: FontWeight.w600,
                    height: 1.04,
                  ),
                ),
              ),
              if (trailingText != null)
                Text(
                  trailingText,
                  style: TextStyle(
                    fontSize: 26 * 0.56,
                    color: trailingColor ?? const Color(0xFF10121A),
                    fontWeight: FontWeight.w600,
                    height: 1.04,
                  ),
                ),
              if (showChevron) ...[
                const SizedBox(width: 10),
                Icon(
                  Icons.chevron_right_rounded,
                  color: (trailingColor ?? const Color(0xFF838896)),
                  size: 30,
                ),
              ],
            ],
          ),
        ),
      ),
    );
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
                : 'Guest User';
        final email = (user?.email != null && user!.email!.trim().isNotEmpty)
            ? user.email!.trim()
            : 'Sign in with Google to sync your profile';

        return AnimatedBuilder(
          animation: _ambient,
          builder: (context, _) {
            return Scaffold(
              backgroundColor: const Color(0xFFF6F6F8),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: 118,
                        height: 118,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF5F5FEF), Color(0xFFBE62A8)],
                          ),
                        ),
                        child: _buildProfileAvatar(user),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        displayName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 54 * 0.65,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0E1015),
                          height: 1.04,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          email,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 21 * 0.75,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF727987),
                            height: 1.08,
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            color: Color(0xFF676F7D),
                            size: 21,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatJoinedDate(user),
                            style: const TextStyle(
                              fontSize: 20 * 0.75,
                              color: Color(0xFF676F7D),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (!firebaseReady)
                        Container(
                          margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF5E8),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFFFD8A8)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.info_outline,
                                  color: Color(0xFFB56A0D)),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Firebase not configured yet. Add google-services.json to android/app.',
                                  style: TextStyle(
                                    color: Color(0xFFB56A0D),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (!signedIn)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                          child: InkWell(
                            key: const Key('googleSignInButton'),
                            borderRadius: BorderRadius.circular(16),
                            onTap: _authBusy ? null : _signInWithGoogle,
                            child: Ink(
                              height: 56,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF4776E6),
                                    Color(0xFF8E54E9),
                                  ],
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x22000000),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  _authBusy
                                      ? 'Connecting...'
                                      : 'Continue with Google',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: BackToSchoolCard(
                          h: 172,
                          phase: _ambient.value * 6.28318,
                          onTap: () => _pushScreen(const PaywallScreen()),
                        ),
                      ),
                      if (_progressSnapshot != null) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: StreakSummaryCard(
                            snapshot: _progressSnapshot!,
                            onTap: _openGoalsStreak,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.of(context, 'settings'),
                              style: const TextStyle(
                                fontSize: 56 * 0.66,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0D0F16),
                                height: 1.02,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFE3E5EB),
                            ),
                            const SizedBox(height: 14),
                            _sectionGroup([
                              _settingRow(
                                rowKey: const Key('accountStatusRow'),
                                icon: Icons.auto_fix_high_rounded,
                                iconColor: const Color(0xFF6B707D),
                                title: 'Account Status',
                                trailingText: signedIn ? 'Connected' : 'Free',
                                onTap: () =>
                                    _pushScreen(const AccountStatusScreen()),
                              ),
                              _settingRow(
                                rowKey: const Key('versionRow'),
                                icon: Icons.inventory_2_rounded,
                                iconColor: const Color(0xFF6B707D),
                                title: 'Version',
                                trailingText: '2.0.1',
                                onTap: () => _pushScreen(const VersionScreen()),
                              ),
                              _settingRow(
                                rowKey: const Key('goalsStreakRow'),
                                icon: Icons.local_fire_department_rounded,
                                iconColor: const Color(0xFFFF8D4D),
                                title: 'Goals & Streak',
                                showChevron: true,
                                onTap: _openGoalsStreak,
                              ),
                              _settingRow(
                                rowKey: const Key('progressRow'),
                                icon: Icons.bar_chart_rounded,
                                iconColor: const Color(0xFF5E76F2),
                                title: 'Progress',
                                showChevron: true,
                                onTap: _openProgress,
                              ),
                            ]),
                            const SizedBox(height: 12),
                            _sectionGroup([
                              _settingRow(
                                rowKey: const Key('rateRow'),
                                icon: Icons.star_rounded,
                                iconColor: const Color(0xFFF5BE1C),
                                title: 'Rate Feynman AI 5 stars',
                                showChevron: true,
                                onTap: () => _pushScreen(const RateAppScreen()),
                              ),
                              _settingRow(
                                rowKey: const Key('shareRow'),
                                icon: Icons.send_rounded,
                                iconColor: const Color(0xFF58A3FF),
                                title: 'Share Feynman AI',
                                showChevron: true,
                                onTap: () =>
                                    _pushScreen(const ShareAppScreen()),
                              ),
                              _settingRow(
                                rowKey: const Key('changeLanguageRow'),
                                icon: Icons.translate_rounded,
                                iconColor: const Color(0xFFF29633),
                                title: 'Change Language',
                                showChevron: true,
                                onTap: () =>
                                    _pushScreen(const ChangeLanguageScreen()),
                              ),
                            ]),
                            const SizedBox(height: 12),
                            _sectionGroup([
                              _settingRow(
                                rowKey: const Key('helpRow'),
                                icon: Icons.support_rounded,
                                iconColor: const Color(0xFFF29633),
                                title: 'Get Help',
                                showChevron: true,
                                onTap: () => _pushScreen(const HelpScreen()),
                              ),
                            ]),
                            const SizedBox(height: 12),
                            _sectionGroup([
                              _settingRow(
                                rowKey: const Key('privacyRow'),
                                icon: Icons.privacy_tip_rounded,
                                iconColor: const Color(0xFF727887),
                                title: 'Privacy Policy',
                                showChevron: true,
                                onTap: () =>
                                    _pushScreen(const PrivacyPolicyScreen()),
                              ),
                              _settingRow(
                                rowKey: const Key('termsRow'),
                                icon: Icons.menu_book_rounded,
                                iconColor: const Color(0xFF727887),
                                title: 'Terms of Service',
                                showChevron: true,
                                onTap: () => _pushScreen(const TermsScreen()),
                              ),
                            ]),
                            const SizedBox(height: 12),
                            _sectionGroup([
                              _settingRow(
                                rowKey: const Key('logoutRow'),
                                icon: Icons.logout_rounded,
                                iconColor: const Color(0xFFEE8083),
                                title: 'Logout',
                                showChevron: true,
                                titleColor: const Color(0xFFE46E73),
                                trailingColor: const Color(0xFFF0A8AB),
                                tileColor: const Color(0xFFFFF7F7),
                                onTap: _authBusy ? null : _showLogoutDialog,
                              ),
                            ]),
                            const SizedBox(height: 12),
                            const Text(
                              'Super Danger Zone',
                              style: TextStyle(
                                fontSize: 19 * 0.75,
                                color: Color(0xFFD84E56),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _sectionGroup([
                              _settingRow(
                                rowKey: const Key('deleteAccountRow'),
                                icon: Icons.warning_amber_rounded,
                                iconColor: const Color(0xFFEF7E84),
                                title: 'Delete Account',
                                showChevron: true,
                                titleColor: const Color(0xFFE1656D),
                                trailingColor: const Color(0xFFF0A0A6),
                                tileColor: const Color(0xFFFFF3F4),
                                onTap: () =>
                                    _pushScreen(const DeleteAccountScreen()),
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              bottomNavigationBar: ThemedBottomDockNav(
                safeBottom: mq.padding.bottom,
                introT: 1,
                initialIndex: 4,
                onTabSelected: (index) {
                  if (index == 0) {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  } else if (index == 1) {
                    Navigator.of(context).pushReplacement(
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 300),
                        reverseTransitionDuration:
                            const Duration(milliseconds: 220),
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
                                begin: const Offset(0, 0.022),
                                end: Offset.zero,
                              ).animate(curved),
                              child: child,
                            ),
                          );
                        },
                      ),
                    );
                  } else if (index == 3) {
                    Navigator.of(context).pushReplacement(
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 300),
                        reverseTransitionDuration:
                            const Duration(milliseconds: 220),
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
                },
              ),
            );
          },
        );
      },
    );
  }
}
