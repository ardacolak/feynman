import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';

class StreakSummaryCard extends StatelessWidget {
  final ProgressSnapshot snapshot;
  final VoidCallback onTap;

  const StreakSummaryCard({
    super.key,
    required this.snapshot,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progressText =
        '${snapshot.todayMinutes} / ${snapshot.dailyGoalMinutes} min';

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: const Key('streakSummaryCard'),
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF8F1), Color(0xFFFFF2E8)],
            ),
            border: Border.all(color: const Color(0xFFF0DEC9)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFFFF8A4B),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Streak: ${snapshot.currentStreak} days',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF131722),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 26,
                    color: Color(0xFF5A6070),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                progressText,
                style: const TextStyle(
                  color: Color(0xFF5E6576),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 10,
                  value: snapshot.todayProgressValue,
                  backgroundColor: const Color(0xFFECDCCA),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFFFF8E50),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'View details',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF585E6E),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
