part of '../../screens/library_screen.dart';

class _ActionPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final Key? pillKey;

  const _ActionPill({
    required this.icon,
    required this.color,
    required this.onTap,
    this.pillKey,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: pillKey,
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Ink(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDADDE5)),
        ),
        child: Icon(icon, size: 22, color: color),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _MetaChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }
}

class _WorkThumb extends StatelessWidget {
  final WorkThumbnailType type;

  const _WorkThumb({
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final isEmoji = type == WorkThumbnailType.emoji;
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFAAB0BD), width: 2),
      ),
      alignment: Alignment.center,
      child: isEmoji
          ? const Text('\u{1F914}', style: TextStyle(fontSize: 34))
          : Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF58C6FF), Color(0xFF3E7EFF)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
    );
  }
}
