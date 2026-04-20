import 'package:flutter/material.dart';

class ProgressKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color tint;
  final Color accent;
  final Color shadowTint;

  const ProgressKpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
    required this.accent,
    required this.shadowTint,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth.isFinite && constraints.maxWidth < 148;
        final cardHeight = compact ? 166.0 : 182.0;
        final iconContainerSize = compact ? 44.0 : 52.0;
        final iconSize = compact ? 24.0 : 27.0;
        final bodyPadding = compact
            ? const EdgeInsets.fromLTRB(12, 14, 12, 14)
            : const EdgeInsets.fromLTRB(16, 16, 16, 16);
        final titleSpacing = compact ? 6.0 : 8.0;
        final valueStyle = TextStyle(
          fontSize: compact ? 31 : 38,
          fontWeight: FontWeight.w800,
          height: 1,
          color: const Color(0xFF171B35),
          letterSpacing: compact ? -1.0 : -1.2,
        );
        final labelStyle = TextStyle(
          fontSize: compact ? 13.5 : 15,
          height: compact ? 1.02 : 1.08,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF4B5273),
        );

        return SizedBox(
          height: cardHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 8,
                right: 8,
                bottom: 2,
                child: Container(
                  height: compact ? 28 : 34,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.24),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: shadowTint.withOpacity(0.28),
                        blurRadius: 20,
                        spreadRadius: 1,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                bottom: compact ? 6 : 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        tint,
                        Colors.white.withOpacity(0.75),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.9),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: shadowTint.withOpacity(0.16),
                        blurRadius: 24,
                        spreadRadius: 1,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: bodyPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: iconContainerSize,
                          height: iconContainerSize,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.6),
                            borderRadius:
                                BorderRadius.circular(compact ? 14 : 16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.75),
                                blurRadius: 12,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            icon,
                            size: iconSize,
                            color: const Color(0xFF262A3F),
                          ),
                        ),
                        const Spacer(),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(value, style: valueStyle),
                        ),
                        SizedBox(height: titleSpacing),
                        Text(
                          label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: labelStyle,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
