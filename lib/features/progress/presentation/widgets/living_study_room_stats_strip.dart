import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/progress_room_model.dart';

class LivingStudyRoomStatsStrip extends StatelessWidget {
  final List<ProgressRoomStat> stats;

  const LivingStudyRoomStatsStrip({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            Localizations.localeOf(context).languageCode.toLowerCase() == 'tr'
                ? 'Sessiz ilerleme izleri'
                : 'Quiet progress marks',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF797284),
              letterSpacing: -0.1,
            ),
          ),
        ),
        SizedBox(
          height: 54,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: stats.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final stat = stats[index];
              return _StatChip(stat: stat);
            },
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final ProgressRoomStat stat;

  const _StatChip({
    required this.stat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 112, maxWidth: 168),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: stat.tint.withOpacity(0.46),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(
              stat.icon,
              color: stat.accent,
              size: 16,
            ),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: RichText(
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${stat.label} ',
                    style: const TextStyle(
                      fontSize: 11.8,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF70778A),
                    ),
                  ),
                  TextSpan(
                    text: stat.value,
                    style: const TextStyle(
                      fontSize: 12.6,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2A3040),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
