import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/progress/application/weekly_goal_stats_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/goal_progress_models.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/progress_ui_shell.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/weekly_goal_stats_widgets.dart';

const Color _kCompactStatsTextPrimary = Color(0xFF1F1F2A);
const Color _kCompactStatsTextSecondary = Color(0xFF7A7A8A);
const Color _kCompactStatsPrimary = Color(0xFFC7C9FF);
const Color _kCompactStatsPrimaryDark = Color(0xFFA8ABF5);
const Color _kCompactStatsTrack = Color(0xFFF5F6FC);
const Color _kCompactStatsError = Color(0xFFEF4444);

class CompactWeeklyGoalStatsSection extends StatelessWidget {
  const CompactWeeklyGoalStatsSection({
    super.key,
    required this.controller,
  });

  final WeeklyGoalStatsController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final progress = controller.progress ??
            WeeklyGoalProgress.empty(controller.selectedWeek);

        if (!controller.isWeeklyMode) {
          return const _CompactStatsMessageCard(
            title: 'Haftalik gorunum aktif',
            body: 'Bu alanda simdilik haftalik istatistikler gosteriliyor.',
          );
        }

        if (controller.isInitialLoading) {
          return const _CompactStatsLoadingCard();
        }

        if (controller.errorMessage != null && controller.progress == null) {
          return _CompactStatsErrorCard(onRetry: controller.reload);
        }

        return Stack(
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _CompactWeeklyStatsCard(
                  key: ValueKey(
                    'compact-weekly-${progress.year}-${progress.weekNumber}',
                  ),
                  progress: progress,
                ),
              ),
            ),
            if (controller.isRefreshing)
              const Positioned(
                left: 18,
                right: 18,
                top: 8,
                child: LinearProgressIndicator(
                  minHeight: 3,
                  borderRadius: BorderRadius.all(Radius.circular(999)),
                  color: _kCompactStatsPrimaryDark,
                  backgroundColor: _kCompactStatsTrack,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CompactWeeklyStatsCard extends StatelessWidget {
  const _CompactWeeklyStatsCard({
    super.key,
    required this.progress,
  });

  final WeeklyGoalProgress progress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final heightTightness = ((320.0 - constraints.maxHeight) / 110.0).clamp(
          0.0,
          1.0,
        );
        final widthTightness = ((360.0 - constraints.maxWidth) / 80.0).clamp(
          0.0,
          1.0,
        );
        final tightness = math.max(heightTightness, widthTightness);
        final horizontalPadding = _lerp(20, 16, tightness);
        final verticalPadding = _lerp(18, 14, tightness);
        final titleSize = _lerp(18, 16, tightness);
        final bodySize = _lerp(13, 12, tightness);
        final captionSize = _lerp(12, 11, tightness);
        final titleGap = _lerp(6, 4, tightness);
        final bodyGap = _lerp(4, 2, tightness);
        final chartGap = _lerp(12, 8, tightness);
        final summaryGap = _lerp(14, 10, tightness);
        final chartBarHeight =
            (constraints.maxHeight - _lerp(206, 168, tightness))
                .clamp(76.0, 110.0);
        final barWidth = math.max(
          _lerp(28, 24, tightness),
          math.min(_lerp(48, 42, tightness), (constraints.maxWidth - 24) / 7),
        );

        return ProgressSurfaceCard(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            verticalPadding,
            horizontalPadding,
            verticalPadding,
          ),
          child: LayoutBuilder(
            builder: (context, cardConstraints) {
              return FittedBox(
                alignment: Alignment.topLeft,
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: cardConstraints.maxWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Istatistikler',
                        style: TextStyle(
                          fontSize: titleSize,
                          fontWeight: FontWeight.w800,
                          color: _kCompactStatsTextPrimary,
                        ),
                      ),
                      SizedBox(height: titleGap),
                      Text(
                        'Bu hafta ${progress.totalCompletedMinutes} dakika tamamladin',
                        style: TextStyle(
                          fontSize: bodySize,
                          fontWeight: FontWeight.w500,
                          color: _kCompactStatsTextSecondary,
                          height: 1.35,
                        ),
                      ),
                      SizedBox(height: bodyGap),
                      Text(
                        'Hafta ${progress.weekNumber} - ${progress.year}',
                        style: TextStyle(
                          fontSize: captionSize,
                          fontWeight: FontWeight.w600,
                          color: _kCompactStatsTextSecondary,
                        ),
                      ),
                      SizedBox(height: chartGap),
                      Row(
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
                              animationDelay: Duration(milliseconds: 55 * index),
                              maxHeight: chartBarHeight,
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: summaryGap),
                      _CompactWeeklySummaryProgress(
                        completedMinutes: progress.totalCompletedMinutes,
                        goalMinutes: progress.totalGoalMinutes,
                        progress: progress.weeklyProgress,
                        tightness: tightness,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _CompactStatsLoadingCard extends StatelessWidget {
  const _CompactStatsLoadingCard();

  @override
  Widget build(BuildContext context) {
    return const _CompactStatsMessageCard(
      title: 'Istatistikler',
      body: 'Haftalik ilerleme yukleniyor...',
      loading: true,
    );
  }
}

class _CompactStatsErrorCard extends StatelessWidget {
  const _CompactStatsErrorCard({
    required this.onRetry,
  });

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ProgressSurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 36,
              color: _kCompactStatsError,
            ),
            const SizedBox(height: 12),
            const Text(
              'Veriler yuklenemedi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _kCompactStatsTextPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Lutfen tekrar dene.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _kCompactStatsTextSecondary,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: _kCompactStatsPrimaryDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactStatsMessageCard extends StatelessWidget {
  const _CompactStatsMessageCard({
    required this.title,
    required this.body,
    this.loading = false,
  });

  final String title;
  final String body;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return ProgressSurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading) ...[
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
              const SizedBox(height: 14),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _kCompactStatsTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _kCompactStatsTextSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactWeeklySummaryProgress extends StatelessWidget {
  const _CompactWeeklySummaryProgress({
    required this.completedMinutes,
    required this.goalMinutes,
    required this.progress,
    required this.tightness,
  });

  final int completedMinutes;
  final int goalMinutes;
  final double progress;
  final double tightness;

  @override
  Widget build(BuildContext context) {
    final safeProgress = progress.clamp(0.0, 1.0);
    final percentage = (safeProgress * 100).round();
    final titleSize = _lerp(13, 12, tightness);
    final percentageSize = _lerp(15, 13, tightness);
    final labelGap = _lerp(12, 8, tightness);
    final badgeGap = _lerp(12, 8, tightness);
    final barHeight = _lerp(22, 16, tightness);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Haftalik tamamlanma',
                style: TextStyle(
                  fontSize: titleSize,
                  fontWeight: FontWeight.w700,
                  color: _kCompactStatsTextPrimary,
                ),
              ),
            ),
            Text(
              '$completedMinutes / $goalMinutes dk',
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.w700,
                color: _kCompactStatsTextPrimary,
              ),
            ),
          ],
        ),
        SizedBox(height: labelGap),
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
                      height: barHeight,
                      child: Stack(
                        children: [
                          Container(color: _kCompactStatsTrack),
                          FractionallySizedBox(
                            widthFactor: animatedValue,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    _kCompactStatsPrimary,
                                    _kCompactStatsPrimaryDark,
                                  ],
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
            SizedBox(width: badgeGap),
            Text(
              '%$percentage',
              style: TextStyle(
                fontSize: percentageSize,
                fontWeight: FontWeight.w800,
                color: _kCompactStatsTextPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

double _lerp(double start, double end, double t) {
  return start + ((end - start) * t);
}

String _weekdayLabel(int weekday) {
  const labels = <String>['Pzt', 'Sal', 'Car', 'Per', 'Cum', 'Cmt', 'Paz'];
  return labels[weekday - 1];
}
