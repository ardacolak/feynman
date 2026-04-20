part of '../../screens/journey_progress_screen.dart';

class _JourneyProgressContent extends StatelessWidget {
  final double safeBottom;
  final ProgressSnapshot? snapshot;
  final bool loading;
  final bool analyticsLoaded;
  final List<TopicStat> topics;
  final int totalActiveDays;
  final List<DayPathNode> pathNodes;
  final ScrollController scrollController;
  final VoidCallback onPlusTap;
  final ValueChanged<int> onTabSelected;

  const _JourneyProgressContent({
    required this.safeBottom,
    required this.snapshot,
    required this.loading,
    required this.analyticsLoaded,
    required this.topics,
    required this.totalActiveDays,
    required this.pathNodes,
    required this.scrollController,
    required this.onPlusTap,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF6EE),
      body: Stack(
        children: [
          const Positioned.fill(child: _WarmBackdrop()),
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              controller: scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                const _JourneyTitleSliver(),
                if (snapshot != null)
                  SliverToBoxAdapter(
                    child: JourneyStreakHero(
                      currentStreak: snapshot!.currentStreak,
                      bestStreak: snapshot!.bestStreak,
                      totalActiveDays: totalActiveDays,
                    ),
                  ),
                if (snapshot != null)
                  SliverToBoxAdapter(
                    child: JourneyWeekStrip(weekDays: snapshot!.weekDays),
                  ),
                if (loading) const _JourneyLoadingSliver(),
                if (!loading) ...[
                  const _JourneyPathHeadingSliver(),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: JourneyPath(nodes: pathNodes),
                    ),
                  ),
                ],
                if (!loading && analyticsLoaded) ...[
                  const _JourneyTopicMasteryHeadingSliver(),
                  SliverToBoxAdapter(
                    child: JourneyTopicMastery(topics: topics),
                  ),
                ],
                SliverToBoxAdapter(
                  child: SizedBox(height: 28 + safeBottom),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: ThemedBottomDockNav(
        safeBottom: safeBottom,
        introT: 1,
        initialIndex: 3,
        onPlusTap: onPlusTap,
        onTabSelected: onTabSelected,
      ),
    );
  }
}

class _JourneyTitleSliver extends StatelessWidget {
  const _JourneyTitleSliver();

  @override
  Widget build(BuildContext context) {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Text(
          'Ä°lerlemen',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            color: Color(0xFF333333),
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }
}

class _JourneyLoadingSliver extends StatelessWidget {
  const _JourneyLoadingSliver();

  @override
  Widget build(BuildContext context) {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFFF9F0A),
            strokeWidth: 2.5,
          ),
        ),
      ),
    );
  }
}

class _JourneyPathHeadingSliver extends StatelessWidget {
  const _JourneyPathHeadingSliver();

  @override
  Widget build(BuildContext context) {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 22, 20, 8),
        child: Text(
          'Ã–ÄŸrenme YolculuÄŸun',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF333333),
            letterSpacing: -0.3,
          ),
        ),
      ),
    );
  }
}

class _JourneyTopicMasteryHeadingSliver extends StatelessWidget {
  const _JourneyTopicMasteryHeadingSliver();

  @override
  Widget build(BuildContext context) {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 28, 20, 8),
        child: Text(
          'Konu BaÅŸarÄ±n',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF333333),
            letterSpacing: -0.3,
          ),
        ),
      ),
    );
  }
}

class _WarmBackdrop extends StatelessWidget {
  const _WarmBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF8EE), Color(0xFFFCF6FC)],
        ),
      ),
    );
  }
}
