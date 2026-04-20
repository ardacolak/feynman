import 'package:flutter/material.dart';

String studyReviewMonogram(String title) {
  final parts = title
      .split(RegExp(r'\s+'))
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'AI';
  if (parts.length == 1) {
    final word = parts.first;
    return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
}

class StudyReviewHeroShell extends StatelessWidget {
  final Widget child;
  final Gradient gradient;
  final EdgeInsetsGeometry padding;

  const StudyReviewHeroShell({
    super.key,
    required this.child,
    required this.gradient,
    this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A304FA4),
            blurRadius: 28,
            offset: Offset(0, 18),
            spreadRadius: -16,
          ),
        ],
      ),
      child: child,
    );
  }
}

class StudyReviewMetricRow extends StatelessWidget {
  final String leadingLabel;
  final String trailingLabel;
  final bool leadingActive;
  final bool trailingActive;

  const StudyReviewMetricRow({
    super.key,
    required this.leadingLabel,
    required this.trailingLabel,
    this.leadingActive = true,
    this.trailingActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricCell(
            label: leadingLabel,
            active: leadingActive,
            alignment: Alignment.centerLeft,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _MetricCell(
            label: trailingLabel,
            active: trailingActive,
            alignment: Alignment.centerRight,
          ),
        ),
      ],
    );
  }
}

class _MetricCell extends StatelessWidget {
  final String label;
  final bool active;
  final Alignment alignment;

  const _MetricCell({
    required this.label,
    required this.active,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final textColor =
        active ? const Color(0xFF23263A) : const Color(0xFF9095A7);
    return Column(
      crossAxisAlignment: alignment == Alignment.centerLeft
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        Text(
          label,
          textAlign: alignment == Alignment.centerLeft
              ? TextAlign.left
              : TextAlign.right,
          style: TextStyle(
            color: textColor,
            fontSize: 15,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: active ? 74 : 0,
          height: 3,
          decoration: BoxDecoration(
            color: active ? const Color(0xFFF3A249) : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ],
    );
  }
}

class StudyReviewChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const StudyReviewChip({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 6),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StudyReviewBadge extends StatelessWidget {
  final String label;
  final double size;

  const StudyReviewBadge({
    super.key,
    required this.label,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF2D8),
            Color(0xFFF8A061),
            Color(0xFFE96870),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.9), width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 18,
            offset: Offset(0, 10),
            spreadRadius: -12,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.26,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

class StudyReviewIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const StudyReviewIconButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.16)),
          ),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
  }
}

class StudyDockButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool enabled;
  final bool emphasized;
  final VoidCallback? onTap;

  const StudyDockButton({
    super.key,
    required this.label,
    required this.icon,
    this.enabled = true,
    this.emphasized = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final background = emphasized
        ? const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF4767EC),
              Color(0xFF8A67F6),
            ],
          )
        : const LinearGradient(
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFFFFFFF),
            ],
          );
    final borderColor =
        emphasized ? Colors.transparent : const Color(0xFFE7DFD7);
    final iconColor = enabled
        ? emphasized
            ? Colors.white
            : const Color(0xFF4E5A76)
        : const Color(0xFFB7BCC8);
    final textColor = iconColor;

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: enabled ? onTap : null,
          child: Ink(
            height: 58,
            decoration: BoxDecoration(
              gradient: background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
              boxShadow: emphasized
                  ? const [
                      BoxShadow(
                        color: Color(0x224A63E8),
                        blurRadius: 18,
                        offset: Offset(0, 10),
                        spreadRadius: -12,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StudyStateSurface extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String message;

  const StudyStateSurface({
    super.key,
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFEAE3DB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 20,
            offset: Offset(0, 12),
            spreadRadius: -14,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: tint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: iconColor),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1B2030),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Color(0xFF697187),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
