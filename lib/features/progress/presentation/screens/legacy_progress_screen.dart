import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/profile_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/kpi_card.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/mini_line_chart.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/sheets/create_sheet.dart';

class LegacyProgressScreen extends StatefulWidget {
  final AnalyticsController? controller;

  const LegacyProgressScreen({super.key, this.controller});

  @override
  State<LegacyProgressScreen> createState() => _LegacyProgressScreenState();
}

class _LegacyProgressScreenState extends State<LegacyProgressScreen> {
  late final AnalyticsController _controller;
  late final bool _ownsController;
  ProgressMetric _metric = ProgressMetric.time;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? AnalyticsController();
    _ownsController = widget.controller == null;
    _controller.addListener(_onControllerUpdated);
    if (!_controller.isLoading && !_controller.isLoaded) {
      _controller.load();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdated);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onControllerUpdated() {
    if (!mounted) return;
    setState(() {});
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
      backgroundColor: const Color(0xFFF5F2F5),
      body: Stack(
        children: [
          const Positioned.fill(child: _ProgressBackdrop()),
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final metrics = _layoutMetrics(constraints);

                if (_controller.isLoading && !_controller.isLoaded) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    metrics.horizontalPadding,
                    metrics.topPadding,
                    metrics.horizontalPadding,
                    metrics.bottomPadding,
                  ),
                  child: Column(
                    children: [
                      _buildSection(
                        index: 0,
                        bottomPadding: metrics.sectionGap,
                        child: _titleSection(context, metrics),
                      ),
                      _buildSection(
                        index: 1,
                        bottomPadding: metrics.sectionGap,
                        child: _kpiSection(context, metrics),
                      ),
                      _buildSection(
                        index: 2,
                        bottomPadding: metrics.sectionGap,
                        child: _timelineHeading(context, metrics),
                      ),
                      _buildSection(
                        index: 3,
                        bottomPadding: metrics.sectionGap,
                        child: _metricSelector(context, metrics),
                      ),
                      Expanded(
                        child: _buildSection(
                          index: 4,
                          bottomPadding: 0,
                          child: SizedBox.expand(
                            child: _lineChartSection(context, metrics),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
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

  Widget _buildSection({
    required int index,
    required Widget child,
    double bottomPadding = 18,
  }) {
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
              padding: EdgeInsets.only(bottom: bottomPadding),
              child: child,
            ),
          ),
        );
      },
    );
  }

  Widget _titleSection(
    BuildContext context,
    _ProgressLayoutMetrics metrics,
  ) {
    return Padding(
      padding: EdgeInsets.only(top: metrics.titleTopPadding),
      child: Center(
        child: Text(
          context.l10n.progressTitle,
          key: const Key('progressTitleHeading'),
          style: TextStyle(
            fontSize: metrics.titleFontSize,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF262938),
            letterSpacing: -1.2,
          ),
        ),
      ),
    );
  }

  Widget _kpiSection(
    BuildContext context,
    _ProgressLayoutMetrics metrics,
  ) {
    final kpis = _controller.kpis;
    final streak = (kpis['streakDays'] ?? 0).round();
    final study = (kpis['studyTimeWeek'] ?? 0).round();
    final notes = (kpis['notesCreated'] ?? 0).round();

    return Container(
      key: const Key('progressKpiRow'),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 380) {
            return SizedBox(
              height: metrics.compactKpiHeight,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  SizedBox(
                    width: metrics.compactKpiWidth,
                    child: _buildStreakCard(context, streak),
                  ),
                  SizedBox(width: metrics.kpiGap),
                  SizedBox(
                    width: metrics.compactKpiWidth,
                    child: _buildStudyCard(context, study),
                  ),
                  SizedBox(width: metrics.kpiGap),
                  SizedBox(
                    width: metrics.compactKpiWidth,
                    child: _buildNotesCard(context, notes),
                  ),
                ],
              ),
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildStreakCard(context, streak)),
              SizedBox(width: metrics.kpiGap),
              Expanded(child: _buildStudyCard(context, study)),
              SizedBox(width: metrics.kpiGap),
              Expanded(child: _buildNotesCard(context, notes)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, int streak) {
    return ProgressKpiCard(
      label: context.l10n.streakLabel,
      value: context.l10n.dayCountLabel(streak),
      icon: Icons.local_fire_department_rounded,
      tint: const Color(0xFFFFF0E9),
      accent: const Color(0xFFFFD0C3),
      shadowTint: const Color(0xFFFFBCAD),
    );
  }

  Widget _buildStudyCard(BuildContext context, int study) {
    return ProgressKpiCard(
      label: context.l10n.studyTimeLabel,
      value: context.l10n.minuteCountLabel(study),
      icon: Icons.schedule_rounded,
      tint: const Color(0xFFEFF3FF),
      accent: const Color(0xFFBFD2FF),
      shadowTint: const Color(0xFFB7C7FF),
    );
  }

  Widget _buildNotesCard(BuildContext context, int notes) {
    return ProgressKpiCard(
      label: context.l10n.notesCreatedLabel,
      value: '$notes',
      icon: Icons.description_rounded,
      tint: const Color(0xFFF3EEFF),
      accent: const Color(0xFFD7C1FF),
      shadowTint: const Color(0xFFD1BAFF),
    );
  }

  Widget _timelineHeading(
    BuildContext context,
    _ProgressLayoutMetrics metrics,
  ) {
    return Padding(
      padding: EdgeInsets.only(top: metrics.headingTopPadding),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              thickness: 1.2,
              indent: metrics.dividerOuterIndent,
              endIndent: metrics.dividerInnerIndent,
              color: const Color(0xFFDCDCE5),
            ),
          ),
          Text(
            context.l10n.last7Days,
            style: TextStyle(
              fontSize: metrics.headingFontSize,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF2A2D3C),
              letterSpacing: -0.9,
            ),
          ),
          Expanded(
            child: Divider(
              thickness: 1.2,
              indent: metrics.dividerInnerIndent,
              endIndent: metrics.dividerOuterIndent,
              color: const Color(0xFFDCDCE5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricSelector(
    BuildContext context,
    _ProgressLayoutMetrics metrics,
  ) {
    final metricOptions = [
      (ProgressMetric.time, context.l10n.metricTime),
      (ProgressMetric.notes, context.l10n.metricNotes),
      (ProgressMetric.quizzes, context.l10n.metricQuizzes),
      (ProgressMetric.flashcards, context.l10n.metricFlashcards),
    ];

    return Container(
      key: const Key('progressMetricSelector'),
      padding: EdgeInsets.all(metrics.selectorPadding),
      decoration: _surfaceDecoration(
        shadowColor: const Color(0xFFDDC8D9),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFF7F9FF),
            Color(0xFFFFFBFF),
            Color(0xFFFFF3EF),
          ],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 360) {
            return Wrap(
              spacing: metrics.pillGap,
              runSpacing: metrics.pillGap,
              children: [
                for (final (metric, label) in metricOptions)
                  _metricPill(
                    context,
                    metric,
                    label,
                    compact: true,
                  ),
              ],
            );
          }

          return Row(
            children: [
              for (var index = 0; index < metricOptions.length; index++) ...[
                Expanded(
                  child: _metricPill(
                    context,
                    metricOptions[index].$1,
                    metricOptions[index].$2,
                    compact: true,
                    fillWidth: true,
                  ),
                ),
                if (index != metricOptions.length - 1)
                  SizedBox(width: metrics.pillGap),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _lineChartSection(
    BuildContext context,
    _ProgressLayoutMetrics metrics,
  ) {
    final values = _controller.metricSeries(_metric, days: 7);
    final chartValues = values.isEmpty ? List<double>.filled(7, 0) : values;
    final total = _controller.metricTotal(_metric, days: 7);
    final latest = chartValues.last.round();
    final visual = _metricVisual(_metric);

    return _card(
      key: const Key('progressLineChartCard'),
      padding: metrics.chartCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SizedBox(
              key: const Key('progressLineChart'),
              child: MiniLineChart(
                values: chartValues,
                lineColor: visual.chartColor,
                fillColor: visual.chartColor,
                gridColor: const Color(0xFFE8EAF3),
              ),
            ),
          ),
          SizedBox(height: metrics.chartLegendGap),
          Row(
            children: [
              Container(
                width: metrics.legendDotSize,
                height: metrics.legendDotSize,
                decoration: BoxDecoration(
                  color: visual.chartColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: visual.chartColor.withOpacity(0.24),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
              SizedBox(width: metrics.legendSpacing),
              Expanded(
                child: Text(
                  '${_metricLabel(context, _metric)}: '
                  '${_metricValueLabel(context, _metric, latest)}'
                  ' | ${context.l10n.totalMetric(total, _metricUnit(context, _metric))}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: metrics.legendFontSize,
                    color: const Color(0xFF4E5879),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricPill(
    BuildContext context,
    ProgressMetric metric,
    String label, {
    bool compact = false,
    bool fillWidth = false,
  }) {
    final selected = _metric == metric;
    final visual = _metricVisual(metric);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _metric = metric),
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 18,
            vertical: compact ? 10 : 14,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: selected
                  ? [
                      visual.surface,
                      visual.tint,
                    ]
                  : [
                      visual.surface.withOpacity(0.84),
                      visual.tint.withOpacity(0.78),
                    ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected
                  ? visual.accent.withOpacity(0.95)
                  : visual.accent.withOpacity(0.62),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: visual.shadow.withOpacity(selected ? 0.28 : 0.14),
                blurRadius: selected ? 16 : 10,
                spreadRadius: selected ? 1 : 0,
                offset: Offset(0, selected ? 8 : 5),
              ),
            ],
          ),
          child: SizedBox(
            width: fillWidth ? double.infinity : null,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: compact ? 14 : 17,
                fontWeight: FontWeight.w800,
                color: visual.text,
                height: compact ? 1.05 : 1.1,
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _surfaceDecoration({
    required Color shadowColor,
    LinearGradient? gradient,
  }) {
    return BoxDecoration(
      gradient: gradient,
      color: gradient == null ? Colors.white.withOpacity(0.92) : null,
      borderRadius: BorderRadius.circular(30),
      border: Border.all(
        color: Colors.white.withOpacity(0.92),
        width: 2,
      ),
      boxShadow: [
        BoxShadow(
          color: shadowColor.withOpacity(0.16),
          blurRadius: 28,
          spreadRadius: 2,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  _ProgressMetricVisual _metricVisual(ProgressMetric metric) {
    switch (metric) {
      case ProgressMetric.time:
        return const _ProgressMetricVisual(
          tint: Color(0xFFB7D6FF),
          surface: Color(0xFFEAF3FF),
          accent: Color(0xFF5AA0FF),
          text: Color(0xFF1560D7),
          shadow: Color(0xFF93BFFF),
          chartColor: Color(0xFF4B7BF4),
        );
      case ProgressMetric.notes:
        return const _ProgressMetricVisual(
          tint: Color(0xFFE4D7FF),
          surface: Color(0xFFF3EEFF),
          accent: Color(0xFFC0ABF7),
          text: Color(0xFF50568C),
          shadow: Color(0xFFD1C5FF),
          chartColor: Color(0xFF8C76E9),
        );
      case ProgressMetric.quizzes:
        return const _ProgressMetricVisual(
          tint: Color(0xFFFFD5ED),
          surface: Color(0xFFFFEFF8),
          accent: Color(0xFFF2A8D1),
          text: Color(0xFF5E3B69),
          shadow: Color(0xFFF2C4DF),
          chartColor: Color(0xFFE87AB6),
        );
      case ProgressMetric.flashcards:
        return const _ProgressMetricVisual(
          tint: Color(0xFFFFE4B8),
          surface: Color(0xFFFFF4DD),
          accent: Color(0xFFF4C57A),
          text: Color(0xFF60533A),
          shadow: Color(0xFFF5D7A5),
          chartColor: Color(0xFFF1B54C),
        );
    }
  }

  Widget _card({
    Key? key,
    required Widget child,
    required EdgeInsetsGeometry padding,
  }) {
    return Container(
      key: key,
      width: double.infinity,
      padding: padding,
      decoration: _surfaceDecoration(
        shadowColor: const Color(0xFFDAD8E8),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFDFDFF),
          ],
        ),
      ),
      child: child,
    );
  }

  String _metricLabel(BuildContext context, ProgressMetric metric) {
    switch (metric) {
      case ProgressMetric.time:
        return context.l10n.metricStudyTimeLegend;
      case ProgressMetric.notes:
        return context.l10n.metricNotesLegend;
      case ProgressMetric.quizzes:
        return context.l10n.metricQuizzesLegend;
      case ProgressMetric.flashcards:
        return context.l10n.metricFlashcardsLegend;
    }
  }

  String _metricUnit(BuildContext context, ProgressMetric metric) {
    switch (metric) {
      case ProgressMetric.time:
        return context.l10n.minutesShortUnit;
      case ProgressMetric.notes:
        return context.l10n.notesUnit;
      case ProgressMetric.quizzes:
        return context.l10n.quizzesUnit;
      case ProgressMetric.flashcards:
        return context.l10n.cardsUnit;
    }
  }

  String _metricValueLabel(
    BuildContext context,
    ProgressMetric metric,
    int value,
  ) {
    switch (metric) {
      case ProgressMetric.time:
        return context.l10n.minuteCountLabel(value);
      case ProgressMetric.notes:
        return '$value ${context.l10n.notesUnit}';
      case ProgressMetric.quizzes:
        return '$value ${context.l10n.quizzesUnit}';
      case ProgressMetric.flashcards:
        return '$value ${context.l10n.cardsUnit}';
    }
  }

  _ProgressLayoutMetrics _layoutMetrics(BoxConstraints constraints) {
    final short = constraints.maxHeight < 780;
    final veryShort = constraints.maxHeight < 720;
    final narrow = constraints.maxWidth < 400;

    return _ProgressLayoutMetrics(
      horizontalPadding: narrow ? 16 : 18,
      topPadding: veryShort ? 6 : 10,
      bottomPadding: veryShort ? 8 : 10,
      sectionGap: veryShort ? 10 : 12,
      titleTopPadding: veryShort ? 0 : 4,
      titleFontSize: veryShort ? 28 : 31,
      compactKpiHeight: veryShort ? 156 : 166,
      compactKpiWidth: veryShort ? 132 : 138,
      kpiGap: veryShort ? 10 : 12,
      headingTopPadding: veryShort ? 0 : 2,
      headingFontSize: veryShort ? 24 : 27,
      dividerOuterIndent: veryShort ? 20 : 28,
      dividerInnerIndent: veryShort ? 10 : 14,
      selectorPadding: veryShort ? 10 : 12,
      pillGap: veryShort ? 8 : 10,
      chartCardPadding: EdgeInsets.fromLTRB(
        veryShort ? 16 : 18,
        short ? 16 : 18,
        veryShort ? 16 : 18,
        short ? 16 : 18,
      ),
      chartLegendGap: veryShort ? 10 : 12,
      legendDotSize: veryShort ? 12 : 14,
      legendSpacing: veryShort ? 10 : 12,
      legendFontSize: veryShort ? 13 : 14,
    );
  }
}

class _ProgressBackdrop extends StatelessWidget {
  const _ProgressBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF7F3F5),
            Color(0xFFF4F2F7),
            Color(0xFFF5F4F8),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -70,
            top: 210,
            child: _BlurBubble(
              size: 220,
              color: Color(0xFFD9E8FF),
            ),
          ),
          Positioned(
            right: -80,
            top: 110,
            child: _BlurBubble(
              size: 230,
              color: Color(0xFFE8DBFF),
            ),
          ),
          Positioned(
            right: -40,
            bottom: 210,
            child: _BlurBubble(
              size: 180,
              color: Color(0xFFFDE0E8),
            ),
          ),
          Positioned(
            left: -90,
            bottom: 100,
            child: _BlurBubble(
              size: 250,
              color: Color(0xFFDCEBFF),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlurBubble extends StatelessWidget {
  final double size;
  final Color color;

  const _BlurBubble({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withOpacity(0.6),
              color.withOpacity(0),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressMetricVisual {
  final Color tint;
  final Color surface;
  final Color accent;
  final Color text;
  final Color shadow;
  final Color chartColor;

  const _ProgressMetricVisual({
    required this.tint,
    required this.surface,
    required this.accent,
    required this.text,
    required this.shadow,
    required this.chartColor,
  });
}

class _ProgressLayoutMetrics {
  final double horizontalPadding;
  final double topPadding;
  final double bottomPadding;
  final double sectionGap;
  final double titleTopPadding;
  final double titleFontSize;
  final double compactKpiHeight;
  final double compactKpiWidth;
  final double kpiGap;
  final double headingTopPadding;
  final double headingFontSize;
  final double dividerOuterIndent;
  final double dividerInnerIndent;
  final double selectorPadding;
  final double pillGap;
  final EdgeInsets chartCardPadding;
  final double chartLegendGap;
  final double legendDotSize;
  final double legendSpacing;
  final double legendFontSize;

  const _ProgressLayoutMetrics({
    required this.horizontalPadding,
    required this.topPadding,
    required this.bottomPadding,
    required this.sectionGap,
    required this.titleTopPadding,
    required this.titleFontSize,
    required this.compactKpiHeight,
    required this.compactKpiWidth,
    required this.kpiGap,
    required this.headingTopPadding,
    required this.headingFontSize,
    required this.dividerOuterIndent,
    required this.dividerInnerIndent,
    required this.selectorPadding,
    required this.pillGap,
    required this.chartCardPadding,
    required this.chartLegendGap,
    required this.legendDotSize,
    required this.legendSpacing,
    required this.legendFontSize,
  });
}
