import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/progress_room_model.dart';

class LivingStudyRoomContextPanel extends StatelessWidget {
  final ProgressRoomModel model;
  final VoidCallback onPrimaryTap;
  final VoidCallback onSecondaryTap;

  const LivingStudyRoomContextPanel({
    super.key,
    required this.model,
    required this.onPrimaryTap,
    required this.onSecondaryTap,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final noteChips = _noteChips(locale);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF7).withOpacity(0.95),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFF0E4D5), width: 1.1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 20,
            spreadRadius: -4,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PanelTag(
                label: locale.languageCode.toLowerCase() == 'tr'
                    ? 'Odada degisen'
                    : 'Changed in room',
                tinted: true,
              ),
              for (final chip in noteChips)
                _PanelTag(
                  label: chip,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            model.stateMessage,
            style: const TextStyle(
              fontSize: 21,
              height: 1.16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF25273A),
              letterSpacing: -0.5,
            ),
          ),
          if (model.supportingMessage != null &&
              model.supportingMessage!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              model.supportingMessage!,
              style: const TextStyle(
                fontSize: 14,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: Color(0xFF676D82),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onPrimaryTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D3351),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    model.primaryCta,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (model.secondaryCta != null &&
                  model.secondaryCta!.trim().isNotEmpty) ...[
                const SizedBox(width: 10),
                TextButton(
                  onPressed: onSecondaryTap,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF665C79),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  ),
                  child: Text(
                    model.secondaryCta!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  List<String> _noteChips(Locale locale) {
    final tr = locale.languageCode.toLowerCase() == 'tr';
    final chips = <String>[];

    switch (model.taskState) {
      case ProgressRoomTaskState.dueReview:
        chips.add(tr ? 'Tekrar tepsisi' : 'Review tray');
        chips.add(tr ? 'Bekleyen kartlar' : 'Waiting cards');
        break;
      case ProgressRoomTaskState.weakPoints:
        chips.add(tr ? 'Tahta notlari' : 'Board notes');
        chips.add(tr ? 'Masa kagitlari' : 'Desk papers');
        break;
      case ProgressRoomTaskState.inProgress:
        chips.add(tr ? 'Acik defter' : 'Open notebook');
        chips.add(tr ? 'Yarim tahta' : 'Half-filled board');
        break;
      case ProgressRoomTaskState.idle:
        chips.add(tr ? 'Hazir masa' : 'Ready desk');
        chips.add(tr ? 'Sicak lamba' : 'Warm lamp');
        break;
    }

    switch (model.mood) {
      case ProgressRoomMood.masteredRecently:
        if (chips.length == 2) chips.removeLast();
        chips.add(tr ? 'Yeni raf izi' : 'New shelf mark');
        break;
      case ProgressRoomMood.comeback:
        if (chips.length == 2) chips.removeLast();
        chips.add(tr ? 'Yeniden yanan lamba' : 'Relit lamp');
        break;
      case ProgressRoomMood.streakActive:
        if (chips.length == 2) chips.removeLast();
        chips.add(tr ? 'Ritim izi' : 'Routine mark');
        break;
      case ProgressRoomMood.none:
        break;
    }

    return chips.take(2).toList(growable: false);
  }
}

class _PanelTag extends StatelessWidget {
  final String label;
  final bool tinted;

  const _PanelTag({
    required this.label,
    this.tinted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tinted ? const Color(0xFFF5EFE5) : const Color(0xFFF8F4EE),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: tinted ? const Color(0xFFE6D6BF) : const Color(0xFFEEE5D9),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: tinted ? const Color(0xFF745F40) : const Color(0xFF70697C),
        ),
      ),
    );
  }
}
