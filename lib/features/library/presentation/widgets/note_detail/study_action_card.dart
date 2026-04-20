part of '../../screens/note_detail_screen.dart';

class _ActionCard extends StatelessWidget {
  final String title;
  final _ActionCardPalette palette;
  final Widget artwork;
  final VoidCallback onTap;

  const _ActionCard({
    super.key,
    required this.title,
    required this.palette,
    required this.artwork,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 170;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(28),
            splashColor: palette.border.withOpacity(0.18),
            highlightColor: Colors.white.withOpacity(0.04),
            child: Ink(
              height: compact ? 84 : 92,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: palette.gradient,
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: palette.border, width: 1.6),
                boxShadow: [
                  BoxShadow(
                    color: palette.shadow.withOpacity(0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 9),
                  ),
                  BoxShadow(
                    color: palette.shadow.withOpacity(0.14),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 12,
                    right: 12,
                    top: 7,
                    child: IgnorePointer(
                      child: Container(
                        height: compact ? 22 : 26,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withOpacity(0.62),
                              Colors.white.withOpacity(0.16),
                              Colors.white.withOpacity(0.0),
                            ],
                            stops: const [0.0, 0.58, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.62),
                            width: 0.9,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 7,
                    child: _CardSparkles(color: palette.sparkle),
                  ),
                  Positioned(
                    left: 13,
                    right: 13,
                    bottom: 7,
                    child: IgnorePointer(
                      child: Container(
                        height: 1.2,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: Colors.white.withOpacity(0.30),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 12 : 14,
                      vertical: compact ? 10 : 12,
                    ),
                    child: Row(
                      children: [
                        _ActionArtworkFrame(
                          palette: palette,
                          size: compact ? 52 : 58,
                          child: artwork,
                        ),
                        SizedBox(width: compact ? 8 : 12),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.visible,
                                style: TextStyle(
                                  fontSize: compact ? 16.0 : 17.4,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                  letterSpacing: -0.35,
                                  color: const Color(0xFF262433),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
