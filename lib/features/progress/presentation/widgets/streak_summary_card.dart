import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/widgets/animated_fire_icon.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/streak_visuals.dart';

class StreakSummaryCard extends StatelessWidget {
  final ProgressSnapshot snapshot;
  final VoidCallback onTap;
  final double density;

  const StreakSummaryCard({
    super.key,
    required this.snapshot,
    required this.onTap,
    this.density = 1,
  });

  @override
  Widget build(BuildContext context) {
    final progressText = context.l10n.dailyProgressToday(
      snapshot.todayMinutes,
      snapshot.dailyGoalMinutes,
    );
    final scale = density.clamp(0.68, 1.0).toDouble();
    final contentRadius = BorderRadius.circular(28);
    final paddingX = 18.0 * scale;
    final paddingTop = 18.0 * scale;
    final paddingBottom = 16.0 * scale;
    final chipHorizontal = 12.0 * scale;
    final chipVertical = 7.0 * scale;
    final chipGap = 6.0 * scale;
    final chipSpacing = 8.0 * scale;
    final headerGap = 16.0 * scale;
    final numberFont = 54.0 * scale;
    final subtitleFont = 24.0 * scale;
    final messageGap = 10.0 * scale;
    final flameSize = 92.0 * scale;
    final flameGap = 12.0 * scale;
    final weekGap = 16.0 * scale;
    final footerGap = 12.0 * scale;
    final weekCircleSize = 30.0 * scale;
    final weekSpacing = 6.0 * scale;
    final footerFont = 13.0 * scale;
    final chevronSize = 22.0 * scale;

    return Material(
      color: Colors.transparent,
      borderRadius: contentRadius,
      child: InkWell(
        key: const Key('streakSummaryCard'),
        borderRadius: contentRadius,
        onTap: onTap,
        child: Ink(
          padding: EdgeInsets.fromLTRB(
            paddingX,
            paddingTop,
            paddingX,
            paddingBottom,
          ),
          decoration: BoxDecoration(
            borderRadius: contentRadius,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFFCF5), Color(0xFFFFF0D5)],
            ),
            border: Border.all(color: const Color(0xFFF4D6A3)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: chipHorizontal,
                      vertical: chipVertical,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.66),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedFireIcon(
                          size: 18 * scale,
                          fallback: Icon(
                            Icons.local_fire_department_rounded,
                            size: 16 * scale,
                            color: StreakPalette.orange,
                          ),
                        ),
                        SizedBox(width: chipGap),
                        Text(
                          context.l10n.streakLabel,
                          style: TextStyle(
                            fontSize: 13 * scale,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF494239),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: chipSpacing),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: chipHorizontal,
                          vertical: chipVertical,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.72),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          progressText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 12 * scale,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF6A604E),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: headerGap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${snapshot.currentStreak}',
                          style: TextStyle(
                            fontSize: numberFont,
                            height: 0.92,
                            fontWeight: FontWeight.w900,
                            color: StreakPalette.orange,
                          ),
                        ),
                        Text(
                          context.l10n.dayStreak,
                          style: TextStyle(
                            fontSize: subtitleFont,
                            height: 1,
                            fontWeight: FontWeight.w900,
                            color: StreakPalette.orangeDark,
                          ),
                        ),
                        SizedBox(height: messageGap),
                        StreakMessageText(
                          snapshot: snapshot,
                          compact: true,
                          scale: scale,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: flameGap),
                  StreakFlameArt(size: flameSize),
                ],
              ),
              SizedBox(height: weekGap),
              StreakWeekRow(
                snapshot: snapshot,
                compact: true,
                circleSize: weekCircleSize,
                spacing: weekSpacing,
                scale: scale,
              ),
              SizedBox(height: footerGap),
              Row(
                children: [
                  Text(
                    context.l10n.openStreakDetails,
                    style: TextStyle(
                      fontSize: footerFont,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF6B6255),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: chevronSize,
                    color: const Color(0xFF6B6255),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
