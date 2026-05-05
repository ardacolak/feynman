part of '../../screens/home_screen.dart';

class _HomeHeaderSection extends StatelessWidget {
  final AuthService authService;
  final VoidCallback onLanguageTap;
  final VoidCallback onProfileTap;

  const _HomeHeaderSection({
    required this.authService,
    required this.onLanguageTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authService.authStateChanges(),
      initialData: authService.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        final userName = user?.displayName?.trim();
        final userEmail = user?.email?.trim();
        final emailFallback = (userEmail != null && userEmail.contains('@'))
            ? userEmail.split('@').first
            : null;
        final displayName = (userName != null && userName.isNotEmpty)
            ? userName
            : user != null
                ? ((emailFallback != null && emailFallback.isNotEmpty)
                    ? emailFallback
                    : context.l10n.guestUser)
                : context.l10n.guestUser;
        return HeaderRow(
          onLanguageTap: onLanguageTap,
          onProfileTap: onProfileTap,
          displayName: displayName,
          profileImageUrl: user?.photoURL,
        );
      },
    );
  }
}
