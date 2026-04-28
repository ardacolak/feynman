import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/progress/application/weekly_goal_stats_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/goal_progress_models.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/progress_ui_shell.dart';

const Color _kStatsPrimary = Color(0xFFC7C9FF);
const Color _kStatsPrimaryDark = Color(0xFFA8ABF5);
const Color _kStatsTextPrimary = Color(0xFF1F1F2A);
const Color _kStatsTextSecondary = Color(0xFF7A7A8A);
const Color _kStatsBorder = Color(0xFFE6E6EE);
const Color _kStatsTrack = Color(0xFFF5F6FC);
const Color _kStatsStripe = Color(0xFFE1E3EE);
const Color _kStatsBadgeDark = Color(0xFF1F2230);
const Color _kStatsError = Color(0xFFEF4444);

class WeeklyGoalStatsSection extends StatelessWidget {
  const WeeklyGoalStatsSection({
    super.key,
    required this.controller,
    this.fillHeight = false,
    this.showPeriodSelector = false,
    this.showWeekNavigator = false,
    this.showComponentSheet = false,
  });

  final WeeklyGoalStatsController controller;
  final bool fillHeight;
  final bool showPeriodSelector;
  final bool showWeekNavigator;
  final bool showComponentSheet;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final progress = controller.progress ??
            WeeklyGoalProgress.empty(controller.selectedWeek);

        final content = <Widget>[
          if (showPeriodSelector) ...[
            PeriodSelector(
              selectedPeriod: controller.selectedPeriod,
              onSelected: controller.selectPeriod,
            ),
            const SizedBox(height: 16),
          ],
          if (showWeekNavigator && controller.isWeeklyMode) ...[
            WeekNavigator(
              week: controller.selectedWeek,
              isBusy: controller.isRefreshing,
              onPrevious: controller.goToPreviousWeek,
              onNext: controller.goToNextWeek,
            ),
            const SizedBox(height: 16),
          ],
          if (!controller.isWeeklyMode)
            _maybeFill(const _UnsupportedPeriodCard())
          else if (controller.isInitialLoading)
            _maybeFill(const _WeeklyStatsLoadingCard())
          else if (controller.errorMessage != null &&
              controller.progress == null)
            _maybeFill(WeeklyStatsErrorCard(onRetry: controller.reload))
          else ...[
            if (controller.isRefreshing)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(
                  minHeight: 3,
                  borderRadius: BorderRadius.all(Radius.circular(999)),
                  color: _kStatsPrimaryDark,
                  backgroundColor: _kStatsTrack,
                ),
              ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.03),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: WeeklyGoalStatsCard(
                key: ValueKey(
                  'weekly-stats-${progress.year}-${progress.weekNumber}',
                ),
                progress: progress,
                fillHeight: fillHeight,
              ),
            ),
          ],
          if (showComponentSheet) ...[
            const SizedBox(height: 18),
            StatsComponentSheetSection(progress: progress),
          ],
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: content,
        );
      },
    );
  }

  Widget _maybeFill(Widget child) {
    if (!fillHeight) return child;
    return SizedBox.expand(child: child);
  }
}

class WeeklyGoalStatsCard extends StatelessWidget {
  const WeeklyGoalStatsCard({
    super.key,
    required this.progress,
    this.fillHeight = false,
  });

  final WeeklyGoalProgress progress;
  final bool fillHeight;

  @override
  Widget build(BuildContext context) {
    final card = WeeklyStatsCard(
      progress: progress,
      fillHeight: fillHeight,
    );
    if (!fillHeight) return card;
    return SizedBox.expand(child: card);
  }
}

class WeeklyStatsCard extends StatelessWidget {
  const WeeklyStatsCard({
    super.key,
    required this.progress,
    this.fillHeight = false,
  });

  final WeeklyGoalProgress progress;
  final bool fillHeight;

  @override
  Widget build(BuildContext context) {
    return ProgressSurfaceCard(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'İstatistikler',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _kStatsTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Bu hafta ${progress.totalCompletedMinutes} dakika tamamladın',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _kStatsTextSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Hafta ${progress.weekNumber} · ${progress.year}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _kStatsTextSecondary,
            ),
          ),
          const SizedBox(height: 20),
          WeekProgressChart(progress: progress),
          const SizedBox(height: 22),
          WeeklySummaryProgress(
            completedMinutes: progress.totalCompletedMinutes,
            goalMinutes: progress.totalGoalMinutes,
            progress: progress.weeklyProgress,
          ),
        ],
      ),
    );
  }
}

class WeekProgressChart extends StatelessWidget {
  const WeekProgressChart({
    super.key,
    required this.progress,
  });

  final WeeklyGoalProgress progress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = math.max(
          34.0,
          math.min(54.0, (constraints.maxWidth - 24) / 7),
        );

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List<Widget>.generate(progress.days.length, (index) {
            final day = progress.days[index];
            return SizedBox(
              width: barWidth,
              child: DayProgressBar(
                label: _weekdayLabel(day.date.weekday),
                completedMinutes: day.completedMinutes,
                goalMinutes: day.goalMinutes,
                progress: day.progress,
                isCompleted: day.isCompleted,
                isToday: DateUtils.isSameDay(day.date, DateTime.now()),
                hasData: day.hasRecordedMinutes,
                animationDelay: Duration(milliseconds: 70 * index),
              ),
            );
          }),
        );
      },
    );
  }
}

class DayProgressBar extends StatefulWidget {
  const DayProgressBar({
    super.key,
    required this.label,
    required this.completedMinutes,
    required this.goalMinutes,
    required this.progress,
    required this.isCompleted,
    required this.isToday,
    required this.hasData,
    this.animationDelay = Duration.zero,
    this.maxHeight = 156,
  });

  final String label;
  final int completedMinutes;
  final int goalMinutes;
  final double progress;
  final bool isCompleted;
  final bool isToday;
  final bool hasData;
  final Duration animationDelay;
  final double maxHeight;

  @override
  State<DayProgressBar> createState() => _DayProgressBarState();
}

class _DayProgressBarState extends State<DayProgressBar> {
  double _animatedProgress = 0;
  int _animationToken = 0;

  @override
  void initState() {
    super.initState();
    _queueAnimation();
  }

  @override
  void didUpdateWidget(covariant DayProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress ||
        oldWidget.completedMinutes != widget.completedMinutes ||
        oldWidget.goalMinutes != widget.goalMinutes ||
        oldWidget.isCompleted != widget.isCompleted ||
        oldWidget.isToday != widget.isToday) {
      _queueAnimation();
    }
  }

  void _queueAnimation() {
    _animationToken++;
    final currentToken = _animationToken;
    setState(() => _animatedProgress = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        Future<void>.delayed(widget.animationDelay, () {
          if (!mounted || currentToken != _animationToken) return;
          setState(() => _animatedProgress = widget.progress);
        }),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.maxHeight,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _animatedProgress),
            duration: const Duration(milliseconds: 860),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) {
              final safeProgress = animatedValue.clamp(0.0, 1.0);
              final fillHeight = widget.maxHeight * safeProgress;
              return DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: _kStatsBorder),
                  color: Colors.white,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(27),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const StripedPlaceholderBar(),
                      if (fillHeight > 0)
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            height: fillHeight,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [_kStatsPrimary, _kStatsPrimaryDark],
                              ),
                            ),
                          ),
                        ),
                      if (widget.isCompleted)
                        const Positioned(
                          top: 12,
                          left: 0,
                          right: 0,
                          child: Icon(
                            Icons.check_rounded,
                            size: 23,
                            color: _kStatsTextPrimary,
                          ),
                        ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 12,
                        child: Text(
                          '${widget.completedMinutes}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: widget.hasData || widget.completedMinutes > 0
                                ? _kStatsTextPrimary
                                : _kStatsTextSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        _DayLabel(label: widget.label, isToday: widget.isToday),
      ],
    );
  }
}

class StripedPlaceholderBar extends StatelessWidget {
  const StripedPlaceholderBar({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StripedPlaceholderPainter(),
    );
  }
}

class WeeklySummaryProgress extends StatelessWidget {
  const WeeklySummaryProgress({
    super.key,
    required this.completedMinutes,
    required this.goalMinutes,
    required this.progress,
  });

  final int completedMinutes;
  final int goalMinutes;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final safeProgress = progress.clamp(0.0, 1.0);
    final percentage = (safeProgress * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Haftalık tamamlanma',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _kStatsTextPrimary,
                ),
              ),
            ),
            Text(
              '$completedMinutes / $goalMinutes dk',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _kStatsTextPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: safeProgress),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, animatedValue, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 22,
                      child: Stack(
                        children: [
                          Container(color: _kStatsTrack),
                          FractionallySizedBox(
                            widthFactor: animatedValue,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [_kStatsPrimary, _kStatsPrimaryDark],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '%$percentage',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _kStatsTextPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.onSelected,
  });

  final StatsPeriod selectedPeriod;
  final ValueChanged<StatsPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    return ProgressSurfaceCard(
      padding: const EdgeInsets.all(6),
      child: Row(
        children: StatsPeriod.values.map((period) {
          final isSelected = period == selectedPeriod;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? _kStatsPrimaryDark : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  period.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : _kStatsTextSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class WeekNavigator extends StatelessWidget {
  const WeekNavigator({
    super.key,
    required this.week,
    required this.onPrevious,
    required this.onNext,
    this.isBusy = false,
  });

  final WeekReference week;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _WeekArrowButton(
          icon: Icons.chevron_left_rounded,
          onTap: isBusy ? null : onPrevious,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              Text(
                'Yılın ${week.weekNumber}. Haftası',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _kStatsTextPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _weekRangeLabel(week),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _kStatsTextSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _WeekArrowButton(
          icon: Icons.chevron_right_rounded,
          onTap: isBusy ? null : onNext,
        ),
      ],
    );
  }
}

class StatsComponentSheetSection extends StatelessWidget {
  const StatsComponentSheetSection({
    super.key,
    required this.progress,
  });

  final WeeklyGoalProgress progress;

  @override
  Widget build(BuildContext context) {
    final goalMinutes = _previewGoalMinutes(progress);
    final completedExample = DailyGoalProgress(
      date: DateTime.now(),
      goalMinutes: goalMinutes,
      completedMinutes: goalMinutes,
    );
    final partialExample = DailyGoalProgress(
      date: DateTime.now(),
      goalMinutes: goalMinutes,
      completedMinutes: math.max(1, (goalMinutes * 0.5).round()),
    );
    final lightExample = DailyGoalProgress(
      date: DateTime.now(),
      goalMinutes: goalMinutes,
      completedMinutes: math.max(1, (goalMinutes * 0.16).round()),
    );
    final emptyExample = DailyGoalProgress(
      date: DateTime.now(),
      goalMinutes: goalMinutes,
      completedMinutes: 0,
    );

    return ProgressSurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Component Preview Sheet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _kStatsTextPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 18,
            children: [
              _PreviewTile(
                title: 'Tamamlandı',
                child: SizedBox(
                  width: 54,
                  child: DayProgressBar(
                    label: 'Per',
                    completedMinutes: completedExample.completedMinutes,
                    goalMinutes: completedExample.goalMinutes,
                    progress: completedExample.progress,
                    isCompleted: true,
                    isToday: false,
                    hasData: true,
                  ),
                ),
              ),
              _PreviewTile(
                title: 'Kısmi',
                child: SizedBox(
                  width: 54,
                  child: DayProgressBar(
                    label: 'Cum',
                    completedMinutes: partialExample.completedMinutes,
                    goalMinutes: partialExample.goalMinutes,
                    progress: partialExample.progress,
                    isCompleted: false,
                    isToday: false,
                    hasData: true,
                  ),
                ),
              ),
              _PreviewTile(
                title: 'Az ilerleme',
                child: SizedBox(
                  width: 54,
                  child: DayProgressBar(
                    label: 'Sal',
                    completedMinutes: lightExample.completedMinutes,
                    goalMinutes: lightExample.goalMinutes,
                    progress: lightExample.progress,
                    isCompleted: false,
                    isToday: false,
                    hasData: true,
                  ),
                ),
              ),
              _PreviewTile(
                title: 'Boş gün',
                child: SizedBox(
                  width: 54,
                  child: DayProgressBar(
                    label: 'Çar',
                    completedMinutes: emptyExample.completedMinutes,
                    goalMinutes: emptyExample.goalMinutes,
                    progress: emptyExample.progress,
                    isCompleted: false,
                    isToday: false,
                    hasData: false,
                  ),
                ),
              ),
              _PreviewTile(
                title: 'Bugün',
                child: SizedBox(
                  width: 54,
                  child: DayProgressBar(
                    label: 'Paz',
                    completedMinutes: partialExample.completedMinutes,
                    goalMinutes: partialExample.goalMinutes,
                    progress: partialExample.progress,
                    isCompleted: false,
                    isToday: true,
                    hasData: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: 280,
                child: WeeklySummaryProgress(
                  completedMinutes: progress.totalCompletedMinutes,
                  goalMinutes: progress.totalGoalMinutes,
                  progress: progress.weeklyProgress,
                ),
              ),
              const SizedBox(
                width: 270,
                child: PeriodSelector(
                  selectedPeriod: StatsPeriod.weekly,
                  onSelected: _noopPeriodSelect,
                ),
              ),
              SizedBox(
                width: 320,
                child: WeekNavigator(
                  week: WeekReference.fromYearWeek(
                    year: progress.year,
                    weekNumber: progress.weekNumber,
                  ),
                  onPrevious: _noopVoidCallback,
                  onNext: _noopVoidCallback,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: const [
              SizedBox(width: 250, child: _WeeklyStatsLoadingCard()),
              SizedBox(width: 250, child: WeeklyStatsEmptyCard()),
              SizedBox(width: 250, child: WeeklyStatsErrorCard()),
            ],
          ),
        ],
      ),
    );
  }
}

class WeeklyStatsEmptyCard extends StatelessWidget {
  const WeeklyStatsEmptyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ProgressSurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.fact_check_outlined,
            size: 42,
            color: _kStatsPrimaryDark,
          ),
          SizedBox(height: 14),
          Text(
            'Bu hafta için henüz veri yok',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _kStatsTextPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Hedef belirlediğinde ilerlemen burada görünecek',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _kStatsTextSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class WeeklyStatsErrorCard extends StatelessWidget {
  const WeeklyStatsErrorCard({
    super.key,
    this.onRetry,
  });

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return ProgressSurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 44,
            color: _kStatsError,
          ),
          const SizedBox(height: 14),
          const Text(
            'Veriler yüklenemedi',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _kStatsTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Lütfen daha sonra tekrar deneyin',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _kStatsTextSecondary,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: _kStatsPrimaryDark,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ],
      ),
    );
  }
}

class _WeeklyStatsLoadingCard extends StatelessWidget {
  const _WeeklyStatsLoadingCard();

  @override
  Widget build(BuildContext context) {
    return ProgressSurfaceCard(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _skeletonLine(width: 120, height: 18),
          const SizedBox(height: 10),
          _skeletonLine(width: 180, height: 14),
          const SizedBox(height: 8),
          _skeletonLine(width: 90, height: 12),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List<Widget>.generate(
              7,
              (index) => Container(
                width: 32,
                height: 136 - (index.isEven ? 0 : 18),
                decoration: BoxDecoration(
                  color: _kStatsTrack,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _skeletonLine(width: 140, height: 12),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 18,
              color: _kStatsTrack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _skeletonLine({
    required double width,
    required double height,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _kStatsTrack,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _UnsupportedPeriodCard extends StatelessWidget {
  const _UnsupportedPeriodCard();

  @override
  Widget build(BuildContext context) {
    return ProgressSurfaceCard(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Haftalık görünüm aktif',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _kStatsTextPrimary,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Bu ekran şu an günlük, aylık ve yıllık modlar için hazırlanıyor. Haftalık istatistikler aktif olarak çalışıyor.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _kStatsTextSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  const _DayLabel({
    required this.label,
    required this.isToday,
  });

  final String label;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    if (isToday) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _kStatsBadgeDark,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      );
    }

    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _kStatsTextPrimary,
      ),
    );
  }
}

class _WeekArrowButton extends StatelessWidget {
  const _WeekArrowButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: onTap == null ? 0.5 : 1,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _kStatsBorder),
            boxShadow: const [
              BoxShadow(
                color: progressSurfaceCardShadowColor,
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: _kStatsTextPrimary, size: 26),
        ),
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  const _PreviewTile({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      child: Column(
        children: [
          SizedBox(height: 216, child: Center(child: child)),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _kStatsTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StripedPlaceholderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _kStatsStripe
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = _kStatsTrack,
    );

    for (double startX = -size.height;
        startX < size.width + size.height;
        startX += 12) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

int _previewGoalMinutes(WeeklyGoalProgress progress) {
  for (final day in progress.days) {
    if (day.goalMinutes > 0) return day.goalMinutes;
  }
  return 60;
}

String _weekdayLabel(int weekday) {
  const labels = <String>[
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];
  return labels[weekday - 1];
}

String _weekRangeLabel(WeekReference week) {
  final start = week.weekStartDate;
  final end = week.weekEndDate;
  return '${start.day} ${_monthLabel(start.month)} - ${end.day} ${_monthLabel(end.month)} ${end.year}';
}

String _monthLabel(int month) {
  const months = <String>[
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];
  return months[month - 1];
}

void _noopVoidCallback() {}

void _noopPeriodSelect(StatsPeriod _) {}
