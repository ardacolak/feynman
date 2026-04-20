import 'package:flutter/material.dart';

class LivingStudyRoomHotspot extends StatelessWidget {
  final Widget child;
  final bool highlighted;
  final bool primary;
  final String? label;
  final VoidCallback? onTap;
  final Alignment labelAlignment;

  const LivingStudyRoomHotspot({
    super.key,
    required this.child,
    required this.highlighted,
    required this.primary,
    required this.labelAlignment,
    this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor =
        primary ? const Color(0xFFEF9B44) : const Color(0xFFB9A2DA);
    final glowColor =
        primary ? const Color(0x33EF9B44) : const Color(0x26A58FD1);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(28),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: highlighted
                    ? Border.all(
                        color: borderColor.withOpacity(0.68), width: 1.6)
                    : null,
                boxShadow: highlighted
                    ? [
                        BoxShadow(
                          color: glowColor,
                          blurRadius: primary ? 22 : 16,
                          spreadRadius: primary ? 2 : 1,
                        ),
                      ]
                    : null,
              ),
              child: child,
            ),
          ),
        ),
        if (highlighted && primary && label != null && label!.trim().isNotEmpty)
          Positioned.fill(
            child: IgnorePointer(
              child: Align(
                alignment: labelAlignment,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: primary
                        ? const Color(0xFFF5A54A)
                        : const Color(0xFFF3ECFF),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    label!,
                    style: TextStyle(
                      color: primary
                          ? const Color(0xFF4B2C0A)
                          : const Color(0xFF544470),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (highlighted && !primary)
          Positioned.fill(
            child: IgnorePointer(
              child: Align(
                alignment: labelAlignment,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE3FF),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFC1A9E1),
                      width: 1.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x18A58FD1),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
