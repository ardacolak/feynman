import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/formatters.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';

class StreakPalette {
  static const Color orange = Color(0xFFFF9F0A);
  static const Color orangeDark = Color(0xFFE58800);
  static const Color yellow = Color(0xFFFFCD1F);
  static const Color blue = Color(0xFF46BAFF);
  static const Color blueDark = Color(0xFF129BEA);
  static const Color text = Color(0xFF333333);
  static const Color muted = Color(0xFF8C8C8C);
  static const Color softBackground = Color(0xFFFFF7E8);
  static const Color softShadow = Color(0xFFF6E4A4);
  static const Color idleFill = Color(0xFFF3EFE7);
  static const Color idleBorder = Color(0xFFE0D8C8);
}

class StreakFlameArt extends StatelessWidget {
  final double size;

  const StreakFlameArt({
    super.key,
    this.size = 128,
  });

  @override
  Widget build(BuildContext context) {
    final shadowWidth = size * 0.56;
    final shadowHeight = size * 0.18;

    return SizedBox(
      width: size,
      height: size * 1.04,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: size * 0.07,
            child: Container(
              width: shadowWidth,
              height: shadowHeight,
              decoration: BoxDecoration(
                color: StreakPalette.softShadow,
                borderRadius: BorderRadius.circular(shadowHeight),
              ),
            ),
          ),
          Icon(
            Icons.local_fire_department_rounded,
            size: size,
            color: StreakPalette.orange,
          ),
          Transform.translate(
            offset: Offset(0, size * 0.02),
            child: Icon(
              Icons.local_fire_department_rounded,
              size: size * 0.42,
              color: StreakPalette.yellow,
            ),
          ),
          Positioned(
            top: size * 0.01,
            child: Container(
              width: size * 0.085,
              height: size * 0.085,
              decoration: const BoxDecoration(
                color: StreakPalette.softShadow,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StreakWeekRow extends StatelessWidget {
  final ProgressSnapshot snapshot;
  final double circleSize;
  final double spacing;
  final bool compact;
  final double scale;

  const StreakWeekRow({
    super.key,
    required this.snapshot,
    this.circleSize = 38,
    this.spacing = 8,
    this.compact = false,
    this.scale = 1,
  });

  @override
  Widget build(BuildContext context) {
    final days = snapshot.streakWeekDays;

    return Row(
      children: [
        for (int i = 0; i < days.length; i++) ...[
          Expanded(
            child: _WeekDayStatus(
              day: days[i],
              dailyGoalMinutes: snapshot.dailyGoalMinutes,
              circleSize: circleSize,
              compact: compact,
              scale: scale,
            ),
          ),
          if (i != days.length - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }
}

class StreakMessageText extends StatelessWidget {
  final ProgressSnapshot snapshot;
  final bool compact;
  final TextAlign textAlign;
  final double scale;

  const StreakMessageText({
    super.key,
    required this.snapshot,
    this.compact = false,
    this.textAlign = TextAlign.left,
    this.scale = 1,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: (compact ? 14 : 16) * scale,
      height: 1.35,
      fontWeight: FontWeight.w700,
      color: compact ? const Color(0xFF6B6255) : StreakPalette.muted,
    );

    return Text.rich(
      _buildStreakMessage(
        context,
        snapshot,
        compact: compact,
        baseStyle: style,
      ),
      textAlign: textAlign,
      maxLines: compact ? (scale < 0.8 ? 1 : 2) : null,
      overflow: compact ? TextOverflow.ellipsis : TextOverflow.visible,
    );
  }
}

class _WeekDayStatus extends StatelessWidget {
  final WeekDayProgress day;
  final int dailyGoalMinutes;
  final double circleSize;
  final bool compact;
  final double scale;

  const _WeekDayStatus({
    required this.day,
    required this.dailyGoalMinutes,
    required this.circleSize,
    required this.compact,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = DateUtils.isSameDay(day.date, now);
    final isComplete = day.hitDailyGoal;
    final hasProgress = day.minutes > 0 && dailyGoalMinutes > 0;
    final innerCircleSize =
        hasProgress && !isComplete ? circleSize - 6 : circleSize;
    final progressValue = dailyGoalMinutes <= 0
        ? 0.0
        : (day.minutes / dailyGoalMinutes).clamp(0, 1).toDouble();

    final fillColor = isComplete
        ? (isToday ? StreakPalette.blue : StreakPalette.orange)
        : isToday
            ? Colors.white
            : StreakPalette.idleFill;
    final borderColor = isComplete
        ? Colors.transparent
        : isToday
            ? StreakPalette.blue.withOpacity(0.55)
            : hasProgress
                ? StreakPalette.orange.withOpacity(0.28)
                : StreakPalette.idleBorder;
    final labelColor = isToday
        ? StreakPalette.blueDark
        : isComplete
            ? StreakPalette.orangeDark
            : StreakPalette.muted;
    final labelSize = (compact ? 13.0 : 14.0) * scale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _weekdayLabel(context, day.date),
          style: TextStyle(
            fontSize: labelSize,
            fontWeight: FontWeight.w800,
            color: labelColor,
          ),
        ),
        SizedBox(height: (compact ? 7 : 9) * scale),
        SizedBox(
          width: circleSize,
          height: circleSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (!isComplete && hasProgress)
                SizedBox(
                  width: circleSize,
                  height: circleSize,
                  child: CircularProgressIndicator(
                    value: progressValue,
                    strokeWidth: (compact ? 2.6 : 3.2) * scale,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isToday ? StreakPalette.blue : StreakPalette.orange,
                    ),
                  ),
                ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: math.max(0, innerCircleSize).toDouble(),
                height: math.max(0, innerCircleSize).toDouble(),
                decoration: BoxDecoration(
                  color: fillColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor, width: 1.2),
                  boxShadow: isComplete
                      ? const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: _buildCircleContent(
                    isComplete: isComplete,
                    isToday: isToday,
                    hasProgress: hasProgress,
                    circleSize: circleSize,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCircleContent({
    required bool isComplete,
    required bool isToday,
    required bool hasProgress,
    required double circleSize,
  }) {
    if (isComplete) {
      return Icon(
        Icons.check_rounded,
        size: circleSize * 0.62,
        color: Colors.white,
      );
    }

    if (hasProgress) {
      return Container(
        width: circleSize * 0.18,
        height: circleSize * 0.18,
        decoration: BoxDecoration(
          color: isToday ? StreakPalette.blue : StreakPalette.orange,
          shape: BoxShape.circle,
        ),
      );
    }

    return Container(
      width: circleSize * 0.14,
      height: circleSize * 0.14,
      decoration: const BoxDecoration(
        color: Color(0xFFC4B8A2),
        shape: BoxShape.circle,
      ),
    );
  }

  String _weekdayLabel(BuildContext context, DateTime date) {
    return AppFormatters.weekdayCompact(context, date);
  }
}

TextSpan _buildStreakMessage(
  BuildContext context,
  ProgressSnapshot snapshot, {
  required bool compact,
  required TextStyle baseStyle,
}) {
  final highlightStyle = baseStyle.copyWith(
    color: StreakPalette.orangeDark,
    fontWeight: FontWeight.w900,
  );

  if (snapshot.todayGoalCompleted) {
    final hours = snapshot.hoursLeftToday;
    return TextSpan(
      style: baseStyle,
      children: [
        TextSpan(
          text: compact
              ? context.l10n.streakExtendedHoursCompact(hours)
              : context.l10n.streakExtendedHours(hours),
          style: highlightStyle,
        ),
      ],
    );
  }

  if (snapshot.hasTodayActivity) {
    final minutes = snapshot.remainingMinutesToday;
    return TextSpan(
      style: baseStyle,
      children: [
        TextSpan(
          text: compact
              ? context.l10n.streakStudyMoreMinutesCompact(minutes)
              : context.l10n.streakStudyMoreMinutes(minutes),
          style: highlightStyle,
        ),
      ],
    );
  }

  if (snapshot.currentStreak > 0) {
    return TextSpan(
      style: baseStyle,
      children: [
        TextSpan(
          text: context.l10n.streakProtectMessage(snapshot.currentStreak),
          style: highlightStyle,
        ),
      ],
    );
  }

  return TextSpan(
    style: baseStyle,
    children: [
      TextSpan(text: context.l10n.streakStartNewMessage, style: highlightStyle),
    ],
  );
}
