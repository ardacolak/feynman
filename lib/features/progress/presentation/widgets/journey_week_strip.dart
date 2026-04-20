import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';

class JourneyWeekStrip extends StatelessWidget {
  final List<WeekDayProgress> weekDays;

  const JourneyWeekStrip({super.key, required this.weekDays});

  static const _labels = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  @override
  Widget build(BuildContext context) {
    final days = weekDays.take(7).toList();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x13000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(days.length, (i) {
          final day = days[i];
          final isToday = _sameDay(day.date, DateTime.now());
          return _DayDot(
            label: _labels[i % 7],
            isActive: day.isActive,
            isToday: isToday,
          );
        }),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DayDot extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isToday;

  const _DayDot({
    required this.label,
    required this.isActive,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? const Color(0xFFFF9F0A) : const Color(0xFFF3EFE7),
            border: Border.all(
              color:
                  isToday ? const Color(0xFFFF9F0A) : const Color(0xFFE0D8C8),
              width: isToday ? 2.5 : 1.5,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: const Color(0xFFFF9F0A).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: isActive
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
              : null,
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color: isToday ? const Color(0xFFFF9F0A) : const Color(0xFF8C8C8C),
          ),
        ),
      ],
    );
  }
}
