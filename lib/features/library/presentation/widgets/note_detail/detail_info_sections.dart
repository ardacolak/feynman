part of '../../screens/note_detail_screen.dart';

class _SourceChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _SourceChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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

class _InfoSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _InfoSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDDE3EE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF42C8E6),
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _InfoEmptyState extends StatelessWidget {
  final String message;

  const _InfoEmptyState({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: const TextStyle(
        fontSize: 14,
        height: 1.45,
        color: Color(0xFF6E7587),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _BottomModes extends StatelessWidget {
  final bool feynmanMode;
  final bool showAskAi;
  final VoidCallback onAskAi;
  final VoidCallback onFeynman;

  const _BottomModes({
    required this.feynmanMode,
    required this.showAskAi,
    required this.onAskAi,
    required this.onFeynman,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD8DCE6)),
      ),
      child: Row(
        children: [
          if (showAskAi) ...[
            Expanded(
              child: _ModeButton(
                key: const Key('noteBottomAskAi'),
                text: context.l10n.askAiFeatureLabel,
                icon: Icons.auto_awesome_rounded,
                active: !feynmanMode,
                color: const Color(0xFFF5EEDB),
                onTap: onAskAi,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: _ModeButton(
              key: const Key('noteBottomFeynman'),
              text: context.l10n.feynmanModeLabel,
              icon: Icons.psychology_alt_outlined,
              active: feynmanMode,
              color: const Color(0xFFD7F4CB),
              onTap: onFeynman,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _ModeButton({
    super.key,
    required this.text,
    required this.icon,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Ink(
        height: 42,
        decoration: BoxDecoration(
          color: active ? color : const Color(0xFFF6F7FA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFD9DDE7)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: const Color(0xFF3C4252)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
