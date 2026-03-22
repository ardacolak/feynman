import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/screens/progress/study_room_progress_models.dart';

class StudyRoomUnlockPanel extends StatelessWidget {
  final List<StudyRoomUnlockItem> items;
  final ValueChanged<StudyRoomUnlockItem> onCardTap;
  final String helperText;
  final List<String> chips;

  const StudyRoomUnlockPanel({
    super.key,
    required this.items,
    required this.onCardTap,
    required this.helperText,
    this.chips = const <String>[],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('studyRoomUnlockPanel'),
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF6),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: const Color(0xFFF1E5D8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 22,
            spreadRadius: -8,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            key: const Key('studyRoomUnlockTitle'),
            const TextSpan(
              children: [
                TextSpan(
                  text: 'Collect and upgrade ',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                TextSpan(
                  text: 'your study room.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              height: 1.2,
              color: Color(0xFF183E71),
              letterSpacing: -0.3,
            ),
          ),
          if (helperText.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              helperText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.8,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6C7385),
                height: 1.3,
              ),
            ),
          ],
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final chip in chips) _StudyRoomMetaChip(label: chip),
              ],
            ),
          ],
          SizedBox(height: helperText.isNotEmpty || chips.isNotEmpty ? 18 : 16),
          GridView.builder(
            key: const Key('studyRoomUnlockGrid'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 302 / 204,
            ),
            itemBuilder: (context, index) {
              return StudyRoomUnlockCard(
                item: items[index],
                onTap: () => onCardTap(items[index]),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StudyRoomMetaChip extends StatelessWidget {
  final String label;

  const _StudyRoomMetaChip({
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5E8),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFF1E2CD)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: Color(0xFF84613B),
        ),
      ),
    );
  }
}

class StudyRoomUnlockCard extends StatelessWidget {
  final StudyRoomUnlockItem item;
  final VoidCallback onTap;

  const StudyRoomUnlockCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor =
        item.isUnlocked ? const Color(0xFFE8C58D) : const Color(0xFFF1E5D8);
    return Semantics(
      label: '${item.title} unlock card',
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: item.isUnlocked ? 1 : 0.94,
            child: Container(
              key: Key('unlockCardDay${item.dayRequired}'),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: item.isUnlocked
                        ? const Color(0x18D3A15C)
                        : const Color(0x10000000),
                    blurRadius: item.isUnlocked ? 16 : 14,
                    spreadRadius: -8,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      item.assetPath,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                    ),
                    if (item.isUnlocked)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3DE),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE8C58D)),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: Color(0xFFB27A2F),
                          ),
                        ),
                      ),
                    if (item.isNextTarget)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF5E7),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFFF0DDC2)),
                          ),
                          child: const Text(
                            'Next',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF8B5A23),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
