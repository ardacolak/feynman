import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/profile_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/review_session_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/widgets/activity_heatmap.dart';
import 'package:ogrenme_ui_clone/screens/progress/widgets/kpi_card.dart';
import 'package:ogrenme_ui_clone/screens/progress/widgets/mini_line_chart.dart';
import 'package:ogrenme_ui_clone/sheets/create_sheet.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late final AnalyticsController _controller;
  ProgressMetric _metric = ProgressMetric.time;

  @override
  void initState() {
    super.initState();
    _controller = AnalyticsController()..addListener(_onControllerUpdated);
    _controller.load();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerUpdated)
      ..dispose();
    super.dispose();
  }

  void _onControllerUpdated() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _openReviewSession(ReviewItem item) async {
    final rating = await Navigator.of(context).push<ReviewRating>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => ReviewSessionScreen(item: item),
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

    if (rating == null) return;
    _controller.completeReview(item.id, rating);
  }

  void _openLibrary() {
    Navigator.of(context).pushReplacement(
      _buildFadeRoute(const LibraryScreen()),
    );
  }

  void _openProfile() {
    Navigator.of(context).pushReplacement(
      _buildFadeRoute(const ProfileScreen()),
    );
  }

  Route<dynamic> _buildFadeRoute(Widget page) {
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

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        title: const Text('Progress'),
        backgroundColor: const Color(0xFFF6F6F8),
        elevation: 0,
      ),
      body: _controller.isLoading && !_controller.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
              children: [
                _buildSection(
                  index: 0,
                  child: _kpiSection(),
                ),
                _buildSection(
                  index: 1,
                  child: _lineChartSection(),
                ),
                _buildSection(
                  index: 2,
                  child: _heatmapSection(),
                ),
                _buildSection(
                  index: 3,
                  child: _topicsSection(),
                ),
                _buildSection(
                  index: 4,
                  child: _todayReviewSection(),
                ),
                _buildSection(
                  index: 5,
                  child: _insightsSection(),
                ),
              ],
            ),
      bottomNavigationBar: ThemedBottomDockNav(
        safeBottom: mq.padding.bottom,
        introT: 1,
        initialIndex: 3,
        onPlusTap: () => showCreateSheet(context),
        onTabSelected: (index) {
          if (index == 0) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else if (index == 1) {
            _openLibrary();
          } else if (index == 4) {
            _openProfile();
          }
        },
      ),
    );
  }

  Widget _buildSection({required int index, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + (index * 70)),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: child,
            ),
          ),
        );
      },
    );
  }

  Widget _kpiSection() {
    final kpis = _controller.kpis;
    final streak = (kpis['streakDays'] ?? 0).round();
    final study = (kpis['studyTimeWeek'] ?? 0).round();
    final notes = (kpis['notesCreated'] ?? 0).round();
    final score = (kpis['avgQuizScore'] ?? 0).round();

    return SizedBox(
      key: const Key('progressKpiRow'),
      height: 118,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ProgressKpiCard(
            label: 'Streak',
            value: '$streak d',
            icon: Icons.local_fire_department_rounded,
            tint: const Color(0xFFFFF0E9),
          ),
          const SizedBox(width: 10),
          ProgressKpiCard(
            label: 'Study Time',
            value: '${study}m',
            icon: Icons.schedule_rounded,
            tint: const Color(0xFFEFF2FF),
          ),
          const SizedBox(width: 10),
          ProgressKpiCard(
            label: 'Notes Created',
            value: '$notes',
            icon: Icons.description_rounded,
            tint: const Color(0xFFF1EEFF),
          ),
          const SizedBox(width: 10),
          ProgressKpiCard(
            label: 'Avg Quiz Score',
            value: '$score%',
            icon: Icons.quiz_rounded,
            tint: const Color(0xFFEAF8EF),
          ),
        ],
      ),
    );
  }

  Widget _lineChartSection() {
    final values = _controller.metricSeries(_metric, days: 7);
    final total = _controller.metricTotal(_metric, days: 7);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Last 7 days',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF151B2A),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _metricChip(ProgressMetric.time, 'Time'),
              _metricChip(ProgressMetric.notes, 'Notes'),
              _metricChip(ProgressMetric.quizzes, 'Quizzes'),
              _metricChip(ProgressMetric.flashcards, 'Flashcards'),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            key: const Key('progressLineChart'),
            height: 190,
            child: MiniLineChart(
              values: values,
              lineColor: const Color(0xFF4D71F2),
              fillColor: const Color(0xFF7D9BFF),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Color(0xFF4D71F2),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _metricLabel(_metric),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF384056),
                ),
              ),
              const Spacer(),
              Text(
                'Total: $total ${_metricUnit(_metric)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF5C6375),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricChip(ProgressMetric metric, String label) {
    final selected = _metric == metric;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _metric = metric),
      selectedColor: const Color(0xFFE7EEFF),
      backgroundColor: const Color(0xFFF2F4F8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? const Color(0xFFCBD8FF) : const Color(0xFFE5E8EF),
        ),
      ),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: selected ? const Color(0xFF3452AE) : const Color(0xFF5F6677),
      ),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _heatmapSection() {
    final intensities = _controller.heatmapIntensity(days: 28);

    return _card(
      child: Column(
        key: const Key('progressHeatmap'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Activity',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF151B2A),
            ),
          ),
          const SizedBox(height: 12),
          ActivityHeatmap(intensities: intensities),
          const SizedBox(height: 10),
          const Row(
            children: [
              Text(
                'Less',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6A7284),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 8),
              _LegendSwatch(color: Color(0xFFF1F3F7)),
              SizedBox(width: 4),
              _LegendSwatch(color: Color(0xFFDFF2E7)),
              SizedBox(width: 4),
              _LegendSwatch(color: Color(0xFFC5E9D5)),
              SizedBox(width: 4),
              _LegendSwatch(color: Color(0xFF95D8B6)),
              SizedBox(width: 4),
              _LegendSwatch(color: Color(0xFF63C292)),
              SizedBox(width: 8),
              Text(
                'More',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6A7284),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topicsSection() {
    return _card(
      child: Column(
        key: const Key('progressTopics'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Topics',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF151B2A),
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < _controller.topics.length; i++) ...[
            _topicRow(_controller.topics[i]),
            if (i != _controller.topics.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _topicRow(TopicStat topic) {
    final statusText = topic.improving ? 'Improving' : 'Needs review';
    final statusBg =
        topic.improving ? const Color(0xFFEAF8EF) : const Color(0xFFFFF1F1);
    final statusTextColor =
        topic.improving ? const Color(0xFF2E915E) : const Color(0xFFC05C67);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                topic.topic,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF23293A),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: statusTextColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${topic.progressPercent}%',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF4A5163),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 10,
            value: topic.progressPercent / 100,
            backgroundColor: const Color(0xFFEDEFF4),
            valueColor: AlwaysStoppedAnimation<Color>(
              topic.improving
                  ? const Color(0xFF63C292)
                  : const Color(0xFFED9AA2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _todayReviewSection() {
    final items = _controller.reviewItems;

    return _card(
      child: Column(
        key: const Key('progressTodayReview'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Today\'s review',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF151B2A),
            ),
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF8EF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'All caught up for today. Great job!',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2A7E55),
                ),
              ),
            )
          else
            for (int i = 0; i < items.length; i++) ...[
              _reviewRow(items[i]),
              if (i != items.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Widget _reviewRow(ReviewItem item) {
    final overdue = item.status == ReviewStatus.overdue;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9ECF2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF23293A),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  overdue ? 'Overdue' : 'Today',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: overdue
                        ? const Color(0xFFC05C67)
                        : const Color(0xFF4A5FAF),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _openReviewSession(item),
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: const Color(0xFFE8EEFF),
              foregroundColor: const Color(0xFF4259B5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            child: const Text(
              'Review',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _insightsSection() {
    final stats = _controller.lastDays(7);
    String bestDay = 'Wed';

    if (stats.isNotEmpty) {
      DailyStat best = stats.first;
      for (final day in stats) {
        if (day.studyMinutes > best.studyMinutes) {
          best = day;
        }
      }
      const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      bestDay = dayLabels[(best.date.weekday - 1).clamp(0, 6)];
    }

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Insights',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF151B2A),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _insightPill(
                  icon: Icons.workspace_premium_rounded,
                  label: 'Best day',
                  value: bestDay,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _insightPill(
                  icon: Icons.wb_twilight_rounded,
                  label: 'Productive time',
                  value: 'Evening',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _insightPill({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F0FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF5C4D9D)),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6C6F7C),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF34384A),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EAF0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0E000000),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  String _metricLabel(ProgressMetric metric) {
    switch (metric) {
      case ProgressMetric.time:
        return 'Study time';
      case ProgressMetric.notes:
        return 'Notes created';
      case ProgressMetric.quizzes:
        return 'Quizzes completed';
      case ProgressMetric.flashcards:
        return 'Flashcards reviewed';
    }
  }

  String _metricUnit(ProgressMetric metric) {
    switch (metric) {
      case ProgressMetric.time:
        return 'min';
      case ProgressMetric.notes:
        return 'notes';
      case ProgressMetric.quizzes:
        return 'quizzes';
      case ProgressMetric.flashcards:
        return 'cards';
    }
  }
}

class _LegendSwatch extends StatelessWidget {
  final Color color;

  const _LegendSwatch({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
