part of '../../screens/profile_screen.dart';

class _ProfileScreenContent extends StatelessWidget {
  final double safeBottom;
  final User? user;
  final bool firebaseReady;
  final bool signedIn;
  final String displayName;
  final String email;
  final String joinedDate;
  final String firebaseConfigMessage;
  final bool authBusy;
  final double promoPhase;
  final VoidCallback? onGoogleSignIn;
  final VoidCallback? onPaywallTap;
  final VoidCallback onAccountStatusTap;
  final VoidCallback onVersionTap;
  final VoidCallback onGoalsStreakTap;
  final VoidCallback onProgressTap;
  final VoidCallback onRateTap;
  final VoidCallback onShareTap;
  final VoidCallback onChangeLanguageTap;
  final VoidCallback onHelpTap;
  final VoidCallback onPrivacyTap;
  final VoidCallback onTermsTap;
  final VoidCallback? onLogoutTap;
  final VoidCallback onDeleteAccountTap;
  final VoidCallback onPlusTap;
  final ValueChanged<int> onTabSelected;

  const _ProfileScreenContent({
    required this.safeBottom,
    required this.user,
    required this.firebaseReady,
    required this.signedIn,
    required this.displayName,
    required this.email,
    required this.joinedDate,
    required this.firebaseConfigMessage,
    required this.authBusy,
    required this.promoPhase,
    required this.onGoogleSignIn,
    required this.onPaywallTap,
    required this.onAccountStatusTap,
    required this.onVersionTap,
    required this.onGoalsStreakTap,
    required this.onProgressTap,
    required this.onRateTap,
    required this.onShareTap,
    required this.onChangeLanguageTap,
    required this.onHelpTap,
    required this.onPrivacyTap,
    required this.onTermsTap,
    required this.onLogoutTap,
    required this.onDeleteAccountTap,
    required this.onPlusTap,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 28),
          child: Column(
            children: [
              const SizedBox(height: 20),
              _ProfileHeader(
                user: user,
                displayName: displayName,
                email: email,
                joinedDate: joinedDate,
              ),
              if (!firebaseReady)
                _FirebaseConfigWarning(message: firebaseConfigMessage),
              if (!signedIn)
                _GoogleSignInButton(
                  authBusy: authBusy,
                  onTap: onGoogleSignIn,
                ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: BackToSchoolCard(
                  h: 172,
                  phase: promoPhase,
                  onTap: onPaywallTap,
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: _ProfileSettingsList(
                  signedIn: signedIn,
                  onAccountStatusTap: onAccountStatusTap,
                  onVersionTap: onVersionTap,
                  onGoalsStreakTap: onGoalsStreakTap,
                  onProgressTap: onProgressTap,
                  onRateTap: onRateTap,
                  onShareTap: onShareTap,
                  onChangeLanguageTap: onChangeLanguageTap,
                  onHelpTap: onHelpTap,
                  onPrivacyTap: onPrivacyTap,
                  onTermsTap: onTermsTap,
                  onLogoutTap: onLogoutTap,
                  onDeleteAccountTap: onDeleteAccountTap,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ThemedBottomDockNav(
        safeBottom: safeBottom,
        introT: 1,
        initialIndex: 4,
        onPlusTap: onPlusTap,
        onTabSelected: onTabSelected,
      ),
    );
  }
}
