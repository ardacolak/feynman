part of '../../screens/home_screen.dart';

class _HomeScreenContent extends StatelessWidget {
  final MediaQueryData mediaQuery;
  final AuthService authService;
  final AnimationController intro;
  final AnimationController ambient;
  final AnimationController plusIn;
  final ProgressSnapshot? progressSnapshot;
  final Key navKey;
  final VoidCallback onLanguageTap;
  final VoidCallback onProfileTap;
  final VoidCallback onPaywallTap;
  final VoidCallback onGoalsStreakTap;
  final VoidCallback onFeynmanExploreTap;
  final VoidCallback onCreateSheetTap;
  final VoidCallback onLibraryTap;
  final VoidCallback onProgressTap;

  const _HomeScreenContent({
    required this.mediaQuery,
    required this.authService,
    required this.intro,
    required this.ambient,
    required this.plusIn,
    required this.progressSnapshot,
    required this.navKey,
    required this.onLanguageTap,
    required this.onProfileTap,
    required this.onPaywallTap,
    required this.onGoalsStreakTap,
    required this.onFeynmanExploreTap,
    required this.onCreateSheetTap,
    required this.onLibraryTap,
    required this.onProgressTap,
  });

  @override
  Widget build(BuildContext context) {
    final sx = (mediaQuery.size.width / 390).clamp(0.92, 1.08).toDouble();
    final vy = (mediaQuery.size.height / 844).clamp(0.78, 1.0).toDouble();
    final s = (sx * vy).clamp(0.74, 1.0).toDouble();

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
                  child: _homeEntry(
                    intro: intro,
                    ambient: ambient,
                    a: 0,
                    b: .22,
                    dy: 10,
                    dx: -8,
                    ss: .985,
                    tilt: -.01,
                    child: _HomeHeaderSection(
                      authService: authService,
                      onLanguageTap: onLanguageTap,
                      onProfileTap: onProfileTap,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _HomePromoList(
                    progressSnapshot: progressSnapshot,
                    responsiveScale: s,
                    phase: p,
                    intro: intro,
                    ambient: ambient,
                    onPaywallTap: onPaywallTap,
                    onGoalsStreakTap: onGoalsStreakTap,
                    onFeynmanExploreTap: onFeynmanExploreTap,
                    onCreateSheetTap: onCreateSheetTap,
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: ThemedBottomDockNav(
            key: navKey,
            safeBottom: mediaQuery.padding.bottom,
            introT: Curves.easeOutBack.transform(plusIn.value),
            initialIndex: 0,
            onPlusTap: onCreateSheetTap,
            onTabSelected: (index) {
              if (index == 1) {
                onLibraryTap();
              } else if (index == 3) {
                onProgressTap();
              } else if (index == 4) {
                onProfileTap();
              }
            },
          ),
        );
      },
    );
  }
}
