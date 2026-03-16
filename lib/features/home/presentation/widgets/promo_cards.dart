import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';

class CardShell extends StatelessWidget {
  final double h;
  final Gradient g;
  final Widget child;
  const CardShell(
      {super.key, required this.h, required this.g, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
              color: Color(0x24000000),
              blurRadius: 22,
              spreadRadius: -9,
              offset: Offset(0, 10))
        ],
      ),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: DecoratedBox(
              decoration: BoxDecoration(gradient: g), child: child)),
    );
  }
}

class CuteButton extends StatefulWidget {
  final double w;
  final double h;
  final Widget child;
  final VoidCallback? onTap;
  const CuteButton(
      {super.key,
      required this.w,
      required this.h,
      required this.child,
      this.onTap});

  @override
  State<CuteButton> createState() => _CuteButtonState();
}

class _CuteButtonState extends State<CuteButton>
    with SingleTickerProviderStateMixin {
  bool pressed = false;
  late final AnimationController shine;

  @override
  void initState() {
    super.initState();
    shine = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat();
  }

  @override
  void dispose() {
    shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => pressed = true),
      onTapUp: (_) => setState(() => pressed = false),
      onTapCancel: () => setState(() => pressed = false),
      child: AnimatedBuilder(
        animation: shine,
        builder: (context, _) {
          return AnimatedScale(
            duration: const Duration(milliseconds: 120),
            curve: Curves.fastOutSlowIn,
            scale: pressed ? .976 : 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: widget.w,
              height: widget.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                      color: const Color(0x1A000000),
                      blurRadius: pressed ? 7 : 13,
                      spreadRadius: -2,
                      offset: Offset(0, pressed ? 2 : 5))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(children: [
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: math.min(14, widget.w * .1),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: widget.child,
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: Transform.translate(
                      offset:
                          Offset((shine.value * widget.w * 2.0) - widget.w, 0),
                      child: Transform.rotate(
                        angle: -.26,
                        child: Container(
                          width: widget.w * .34,
                          height: widget.h * 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [
                              Colors.white.withOpacity(0),
                              Colors.white.withOpacity(.52),
                              Colors.white.withOpacity(0)
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class BackToSchoolCard extends StatelessWidget {
  final double h;
  final double phase;
  final VoidCallback? onTap;
  const BackToSchoolCard(
      {super.key, required this.h, required this.phase, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CardShell(
        h: h,
        g: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFF86A73), Color(0xFFF8B18E)]),
        child: LayoutBuilder(builder: (context, c) {
          final compact = c.maxWidth < 380 || h < 150;
          final scale = math.min(c.maxWidth / 390, h / 156).clamp(0.86, 1.0);
          final left = c.maxWidth * (compact ? .62 : .58);
          final artScale = compact ? 0.88 : 1.0;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 18,
              top: compact ? 12 : 10,
              bottom: compact ? 10 : 8,
              width: left,
              child: Align(
                alignment: Alignment.topLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: left,
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppStrings.of(context, 'back_to_school'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 25.5 * scale,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.4,
                                  height: 1)),
                          SizedBox(height: compact ? 4 : 7),
                          Text(AppStrings.of(context, 'sale_50_off'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(.95),
                                  fontSize: 16 * scale,
                                  fontWeight: FontWeight.w600)),
                          SizedBox(height: compact ? 12 : 18),
                          CuteButton(
                            w: math.min(compact ? 210 : 236, left - 4),
                            h: compact ? 48 : 54,
                            onTap: onTap,
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Text.rich(TextSpan(
                                  style: TextStyle(
                                      color: const Color(0xFF35383D),
                                      fontSize: 15.5 * scale,
                                      fontWeight: FontWeight.w700),
                                  children: [
                                    TextSpan(
                                        text:
                                            '${AppStrings.of(context, 'get_now')} '),
                                    const TextSpan(
                                        text: '50% off',
                                        style: TextStyle(
                                            color: Color(0xFFE6464D),
                                            fontWeight: FontWeight.w800))
                                  ])),
                              const SizedBox(width: 6),
                              const Icon(Icons.card_giftcard_rounded,
                                  size: 20, color: Color(0xFFE6464D)),
                            ]),
                          ),
                        ]),
                  ),
                ),
              ),
            ),
            Positioned(
                right: -8,
                bottom: -10 + math.sin(phase) * 2.6,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: onTap,
                  child: Transform.scale(
                    scale: artScale,
                    alignment: Alignment.bottomRight,
                    child: BackToSchoolBearArt(phase: phase),
                  ),
                )),
          ]);
        }),
      ),
    );
  }
}

class FeynmanCard extends StatelessWidget {
  final double h;
  final double phase;
  final double introT;
  final VoidCallback? onTap;
  const FeynmanCard(
      {super.key,
      required this.h,
      required this.phase,
      required this.introT,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    final titleAccent = context.l10n.appTaglineTitle.replaceAll('"', '');
    final subtitleAccent = context.l10n.appTaglineSubtitle.replaceAll('"', '');
    return CardShell(
      h: h,
      g: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color(0xFF4B63F3),
          Color(0xFF79C4FF),
          Color(0xFFE7F7FF),
        ],
        stops: [0.0, 0.58, 1.0],
      ),
      child: LayoutBuilder(builder: (context, c) {
        final compact = c.maxWidth < 380 || h < 162;
        final scale = math.min(c.maxWidth / 390, h / 166).clamp(0.84, 1.0);
        final left = c.maxWidth * (compact ? .51 : .49);
        final bob = math.sin(phase * 1.05) * 4;
        final feynmanArtHeight = compact ? h + 52 : h + 64;
        const feynmanArtVisibleRatio = .68;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.06 + (introT * 0.04)),
                          Colors.transparent,
                          const Color(0x2251B4FF),
                        ],
                        stops: const [0.0, 0.48, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 18,
                top: compact ? 10 : 8,
                bottom: compact ? 10 : 10,
                width: left,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: left,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Feynman AI',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 27 * scale,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.5,
                              height: 1.0,
                            ),
                          ),
                          SizedBox(height: compact ? 2 : 4),
                          Text(
                            titleAccent,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(.98),
                              fontSize: 15.5 * scale,
                              fontWeight: FontWeight.w700,
                              height: 1.08,
                            ),
                          ),
                          SizedBox(height: compact ? 4 : 6),
                          Text(
                            subtitleAccent,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFFF4FBFF).withOpacity(.94),
                              fontSize: 12.5 * scale,
                              fontWeight: FontWeight.w600,
                              height: 1.14,
                            ),
                          ),
                          SizedBox(height: compact ? 12 : 16),
                          CuteButton(
                            key: const Key('feynmanStartLearningCardButton'),
                            w: math.min(compact ? 170 : 186, left - 8),
                            h: compact ? 58 : 64,
                            onTap: onTap,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Start\nLearning',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFF23253A),
                                    fontSize: (compact ? 14.8 : 16.1) * scale,
                                    fontWeight: FontWeight.w900,
                                    height: .96,
                                    letterSpacing: -.35,
                                  ),
                                ),
                                SizedBox(width: compact ? 8 : 10),
                                SizedBox(
                                  width: compact ? 26 : 30,
                                  height: compact ? 26 : 30,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        child: Icon(
                                          Icons.auto_awesome,
                                          size: compact ? 18 : 20,
                                          color: const Color(0xFF6D4CFF),
                                        ),
                                      ),
                                      Positioned(
                                        left: 1,
                                        bottom: 2,
                                        child: Icon(
                                          Icons.auto_awesome,
                                          size: compact ? 11 : 12,
                                          color: const Color(0xFF57A7FF),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: compact ? -18 : -16,
                bottom: -8 + bob,
                child: IgnorePointer(
                  child: Transform.translate(
                    offset: Offset(0, bob * .18),
                    child: ClipRect(
                      child: Align(
                        alignment: Alignment.topRight,
                        heightFactor: feynmanArtVisibleRatio,
                        child: Image.asset(
                          'assets/branding/bottom_left_bear_variant (1).png',
                          key: const Key('feynmanPosterArt'),
                          height: feynmanArtHeight,
                          fit: BoxFit.fitHeight,
                          alignment: Alignment.topRight,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class NotesCard extends StatelessWidget {
  final double h;
  final double phase;
  final VoidCallback? onActionTap;
  const NotesCard({
    super.key,
    required this.h,
    required this.phase,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return CardShell(
      h: h,
      g: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF2EC8BC), Color(0xFFBEEB82)]),
      child: LayoutBuilder(builder: (context, c) {
        final compact = c.maxWidth < 380 || h < 156;
        final scale = math.min(c.maxWidth / 390, h / 160).clamp(0.84, 1.0);
        final left = c.maxWidth * (compact ? .61 : .57);
        final artScale = compact ? 0.88 : 1.0;
        return Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 18,
            top: compact ? 14 : 12,
            bottom: compact ? 12 : 10,
            width: left,
            child: Align(
              alignment: Alignment.topLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: left,
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.of(context, 'create_notes'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 24 * scale,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.35,
                                height: 1)),
                        SizedBox(height: compact ? 6 : 10),
                        Text(
                            context.l10n.createNotesDescription
                                .replaceAll(', ', ',\n'),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: Colors.white.withOpacity(.95),
                                fontSize: 13.8 * scale,
                                fontWeight: FontWeight.w600,
                                height: 1.18)),
                        SizedBox(height: compact ? 10 : 14),
                        CuteButton(
                          w: math.min(compact ? 176 : 196, left - 4),
                          h: compact ? 44 : 48,
                          onTap: onActionTap,
                          child: Transform.translate(
                            offset: const Offset(0, -1.5),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(AppStrings.of(context, 'create_notes'),
                                      style: TextStyle(
                                          color: const Color(0xFF35383D),
                                          fontSize: 15.5 * scale,
                                          fontWeight: FontWeight.w800)),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.auto_awesome_rounded,
                                      size: 18, color: Color(0xFF7A46F1)),
                                ]),
                          ),
                        ),
                      ]),
                ),
              ),
            ),
          ),
          Positioned(
              right: -8,
              bottom: -8 + math.sin(phase * 1.12) * 1.8,
              child: Transform.scale(
                scale: artScale,
                alignment: Alignment.bottomRight,
                child: AvocadoArt(phase: phase),
              )),
        ]);
      }),
    );
  }
}

class APlusBadge extends StatelessWidget {
  const APlusBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      height: 74,
      child: CustomPaint(
        painter: _APlusPainter(),
        child: const Center(
            child: Text('A+',
                style: TextStyle(
                    color: Color(0xFFFF4A52),
                    fontSize: 20,
                    fontWeight: FontWeight.w800))),
      ),
    );
  }
}

class _APlusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFFF4A52)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    canvas.drawArc(Rect.fromLTWH(4, 4, size.width - 8, size.height - 8), -.2,
        math.pi * 1.93, false, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SchoolArt extends StatelessWidget {
  final double phase;
  const SchoolArt({super.key, required this.phase});

  @override
  Widget build(BuildContext context) {
    final bob = math.sin(phase * 1.45) * 2.8;
    final blink = math.sin(phase * 2.9) > .92 ? .12 : 1.0;
    final twinkle = .45 + .55 * ((math.sin(phase * 2.3) + 1) / 2);
    final smileLift = math.sin(phase * 2.1) * 1.1;
    final wiggle = math.sin(phase * 1.8);
    return SizedBox(
      width: 194,
      height: 160,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(
          right: 15,
          top: 8 + wiggle * 1.2,
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
                color: const Color(0xFF2BAFB1),
                borderRadius: BorderRadius.circular(27)),
            child: Stack(children: [
              Positioned(
                  left: 13,
                  top: 14,
                  child: Container(
                      width: 16,
                      height: 9,
                      decoration: BoxDecoration(
                          color: const Color(0xFF1D8A91),
                          borderRadius: BorderRadius.circular(8)))),
              Positioned(
                  left: 27,
                  top: 25,
                  child: Container(
                      width: 13,
                      height: 7,
                      decoration: BoxDecoration(
                          color: const Color(0xFF1D8A91),
                          borderRadius: BorderRadius.circular(8)))),
            ]),
          ),
        ),
        Positioned(
          left: 54,
          top: -2 + wiggle * 1.4,
          child: Transform.rotate(
              angle: .2 + wiggle * .12,
              child: const Icon(Icons.content_cut_rounded,
                  size: 31, color: Color(0xFF0EB7B4))),
        ),
        Positioned(
          left: 77,
          top: 19 + math.sin(phase * 1.35) * 1.5,
          child: Transform.rotate(
            angle: -.2 + math.sin(phase * 1.2) * .09,
            child: Container(
              width: 58,
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFFF6B42D),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        Positioned(
          left: 95,
          top: 30 + math.sin(phase * 1.55) * 1.3,
          child: Transform.rotate(
            angle: .32 + wiggle * .04,
            child: Container(
              width: 43,
              height: 11,
              decoration: BoxDecoration(
                  color: const Color(0xFFD44A54),
                  borderRadius: BorderRadius.circular(10)),
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                    width: 9,
                    height: 11,
                    decoration: const BoxDecoration(
                        color: Color(0xFF3D4D98),
                        borderRadius: BorderRadius.horizontal(
                            right: Radius.circular(10)))),
              ),
            ),
          ),
        ),
        Positioned(
          right: 9,
          bottom: 4 + bob,
          child: Transform.rotate(
            angle: math.sin(phase * 1.4) * .055,
            child: Container(
              width: 150,
              height: 112,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFF9F2A), Color(0xFFF36B2F)]),
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: const Color(0xFF8E371E), width: 3),
              ),
              child: Stack(children: [
                Positioned(
                  left: 18,
                  right: 18,
                  top: 10,
                  child: Container(
                    height: 22,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF932B),
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: const Color(0xFF8E371E), width: 2),
                    ),
                  ),
                ),
                _eye(50, 50, blink),
                _eye(84, 50, blink),
                Positioned(
                  left: 61,
                  top: 66 + smileLift,
                  child: Container(
                    width: 25,
                    height: 11,
                    decoration: const BoxDecoration(
                      border: Border(
                          bottom:
                              BorderSide(color: Color(0xFF6A3A1B), width: 2.8)),
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                  ),
                ),
                Positioned(left: 36, top: 64, child: _blush()),
                Positioned(right: 36, top: 64, child: _blush()),
              ]),
            ),
          ),
        ),
        Positioned(
          right: -1,
          top: 10,
          child: Opacity(
              opacity: twinkle,
              child: const Icon(Icons.auto_awesome_rounded,
                  size: 12, color: Color(0xFFFFD25C))),
        ),
      ]),
    );
  }

  Widget _eye(double x, double y, double blink) => Positioned(
        left: x,
        top: y,
        child: Transform.scale(
          scaleY: blink,
          child: Container(
              width: 14,
              height: 8,
              decoration: const BoxDecoration(
                  border: Border(
                      top: BorderSide(color: Color(0xFF6A3A1B), width: 2.3)),
                  borderRadius: BorderRadius.all(Radius.circular(20)))),
        ),
      );

  Widget _blush() => Container(
      width: 10,
      height: 8,
      decoration: BoxDecoration(
          color: const Color(0xFFFF8CA0),
          borderRadius: BorderRadius.circular(8)));
}

class BackToSchoolBearArt extends StatelessWidget {
  final double phase;

  const BackToSchoolBearArt({super.key, required this.phase});

  @override
  Widget build(BuildContext context) {
    final bob = math.sin(phase * 1.2) * 3.2;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    const artWidth = 220.0;
    const artHeight = 228.0;
    final cacheWidth = (artWidth * dpr).round();
    final cacheHeight = (artHeight * dpr).round();
    return SizedBox(
      key: const Key('backToSchoolBearArt'),
      width: 220,
      height: 170,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 16,
            top: 28 + bob,
            child: Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withOpacity(0.22),
                    Colors.white.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: -4,
            bottom: -28 + bob,
            child: SizedBox(
              width: artWidth,
              height: artHeight,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x40FFFFFF),
                      blurRadius: 28,
                      spreadRadius: -14,
                      offset: Offset(-8, -6),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/branding/back_to_school_bear_school_supplies_optimized.png',
                  cacheWidth: cacheWidth,
                  cacheHeight: cacheHeight,
                  fit: BoxFit.fitHeight,
                  alignment: Alignment.bottomRight,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RaccoonArt extends StatelessWidget {
  final double phase;
  final double introT;
  const RaccoonArt({super.key, required this.phase, required this.introT});

  @override
  Widget build(BuildContext context) {
    final bob = math.sin(phase * 1.08) * 3;
    final earWiggle = (1 - introT) * .18 + math.sin(phase * 2.0) * .05;
    final tailSwing = .46 + math.sin(phase * 1.45) * .1;
    final blink = math.sin(phase * 3.1) > .93 ? .13 : 1.0;
    final heartScale = 1 + math.sin(phase * 2.35) * .08;
    final pupilDx = math.sin(phase * 1.35) * 1.2;

    return SizedBox(
      width: 220,
      height: 192,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(
          right: 4,
          bottom: 0 + bob,
          child: Transform.rotate(
            angle: tailSwing,
            child: Container(
              width: 66,
              height: 102,
              decoration: BoxDecoration(
                color: const Color(0xFFB7AC9E),
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: const Color(0xFF5A4B43), width: 3),
              ),
            ),
          ),
        ),
        Positioned(right: 19, top: 34 + bob, child: _tailStripe()),
        Positioned(right: 22, top: 60 + bob, child: _tailStripe(w: 43)),
        Positioned(
            right: 44,
            top: 12 + bob,
            child: Transform.rotate(angle: -0.3 + earWiggle, child: _ear())),
        Positioned(
            right: 132,
            top: 14 + bob,
            child: Transform.rotate(angle: 0.26 - earWiggle, child: _ear())),
        Positioned(
          right: 31,
          top: 22 + bob,
          child: Container(
            width: 154,
            height: 118,
            decoration: BoxDecoration(
              color: const Color(0xFFBDB1A3),
              borderRadius: BorderRadius.circular(62),
              border: Border.all(color: const Color(0xFF5A4B43), width: 4),
            ),
            child: Stack(children: [
              Positioned(
                left: 16,
                right: 16,
                top: 37,
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                      color: const Color(0xFF6A5D53),
                      borderRadius: BorderRadius.circular(24)),
                ),
              ),
              _eye(43, 47, blink, pupilDx),
              _eye(87, 47, blink, pupilDx),
              Positioned(
                left: 69,
                top: 70,
                child: Container(
                    width: 16,
                    height: 11,
                    decoration: BoxDecoration(
                        color: const Color(0xFF4A3D35),
                        borderRadius: BorderRadius.circular(8))),
              ),
              Positioned(
                left: 64,
                top: 80,
                child: Container(
                  width: 26,
                  height: 8,
                  decoration: const BoxDecoration(
                    border: Border(
                        bottom:
                            BorderSide(color: Color(0xFF4A3D35), width: 2.4)),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              ),
              Positioned(left: 27, top: 75, child: _cheek()),
              Positioned(right: 27, top: 75, child: _cheek()),
            ]),
          ),
        ),
        Positioned(
          right: 43,
          bottom: 3 + bob,
          child: Container(
            width: 118,
            height: 112,
            decoration: BoxDecoration(
              color: const Color(0xFFC7BDAF),
              borderRadius: BorderRadius.circular(56),
              border: Border.all(color: const Color(0xFF5A4B43), width: 4),
            ),
            child: Center(
                child: Transform.scale(
                    scale: heartScale,
                    child: const Icon(Icons.favorite_rounded,
                        color: Color(0xFFFF7A3E), size: 30))),
          ),
        ),
      ]),
    );
  }

  Widget _ear() => Container(
        width: 34,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFBEB2A3),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF5A4B43), width: 3),
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: 16,
            height: 14,
            margin: const EdgeInsets.only(bottom: 5),
            decoration: BoxDecoration(
                color: const Color(0xFFF4B093),
                borderRadius: BorderRadius.circular(10)),
          ),
        ),
      );
  Widget _cheek() => Container(
      width: 14,
      height: 10,
      decoration: BoxDecoration(
          color: const Color(0xFFF5A07E),
          borderRadius: BorderRadius.circular(8)));
  Widget _tailStripe({double w = 44}) => Transform.rotate(
        angle: .45,
        child: Container(
            width: w,
            height: 10,
            decoration: BoxDecoration(
                color: const Color(0xFF7B6A5E),
                borderRadius: BorderRadius.circular(10))),
      );
  Widget _eye(double x, double y, double blink, double pupilDx) => Positioned(
        left: x,
        top: y,
        child: Transform.scale(
          scaleY: blink,
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
                color: Color(0xFF3E332E), shape: BoxShape.circle),
            child: Stack(children: [
              Positioned(
                  left: 5,
                  top: 6,
                  child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                          color: Color(0xFFFFFAF2), shape: BoxShape.circle))),
              Positioned(
                left: 10 + pupilDx,
                top: 10,
                child: Container(
                    width: 7.5,
                    height: 7.5,
                    decoration: const BoxDecoration(
                        color: Color(0xFF2A221F), shape: BoxShape.circle)),
              ),
            ]),
          ),
        ),
      );
}

class AvocadoArt extends StatelessWidget {
  final double phase;
  const AvocadoArt({super.key, required this.phase});

  @override
  Widget build(BuildContext context) {
    final bob = math.sin(phase * 1.08) * 2.8;
    const artWidth = 238.0;
    const artHeight = 182.0;
    return SizedBox(
      key: const Key('createNotesBearArt'),
      width: 214,
      height: 174,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(
          right: 20,
          bottom: 9,
          child: Container(
            width: 136,
            height: 20,
            decoration: BoxDecoration(
              color: const Color(0x290E2E35),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Positioned(
          right: 4,
          top: 2,
          child: Container(
            width: 142,
            height: 142,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withOpacity(0.22),
                  Colors.white.withOpacity(0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: -30,
          bottom: -2 + bob,
          child: SizedBox(
            width: artWidth,
            height: artHeight,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.transparent,
                  Colors.white,
                  Colors.white,
                ],
                stops: [0.0, 0.24, 1.0],
              ).createShader(bounds),
              child: Image.asset(
                'assets/branding/create_notes_study_scene.png',
                fit: BoxFit.fitHeight,
                alignment: Alignment.centerRight,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

// ignore: unused_element
class _AvocadoBodyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outer = Path()
      ..moveTo(size.width * 0.53, size.height * 0.04)
      ..cubicTo(
        size.width * 0.26,
        size.height * 0.05,
        size.width * 0.06,
        size.height * 0.29,
        size.width * 0.10,
        size.height * 0.63,
      )
      ..cubicTo(
        size.width * 0.14,
        size.height * 0.88,
        size.width * 0.33,
        size.height * 0.98,
        size.width * 0.50,
        size.height * 0.98,
      )
      ..cubicTo(
        size.width * 0.67,
        size.height * 0.98,
        size.width * 0.86,
        size.height * 0.88,
        size.width * 0.90,
        size.height * 0.63,
      )
      ..cubicTo(
        size.width * 0.94,
        size.height * 0.29,
        size.width * 0.76,
        size.height * 0.05,
        size.width * 0.53,
        size.height * 0.04,
      )
      ..close();

    final flesh = Path()
      ..moveTo(size.width * 0.50, size.height * 0.13)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.14,
        size.width * 0.18,
        size.height * 0.36,
        size.width * 0.22,
        size.height * 0.64,
      )
      ..cubicTo(
        size.width * 0.26,
        size.height * 0.84,
        size.width * 0.38,
        size.height * 0.92,
        size.width * 0.50,
        size.height * 0.92,
      )
      ..cubicTo(
        size.width * 0.62,
        size.height * 0.92,
        size.width * 0.74,
        size.height * 0.84,
        size.width * 0.78,
        size.height * 0.64,
      )
      ..cubicTo(
        size.width * 0.82,
        size.height * 0.36,
        size.width * 0.70,
        size.height * 0.14,
        size.width * 0.50,
        size.height * 0.13,
      )
      ..close();

    canvas.drawShadow(outer, const Color(0xFF0D3537), 10, false);

    final shellFill = Paint()
      ..color = const Color(0xFF7AC83C)
      ..style = PaintingStyle.fill;
    final shellStroke = Paint()
      ..color = const Color(0xFF103A3B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5;
    final fleshFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFF7EE9A),
          Color(0xFFF5E78A),
          Color(0xFFEEDB63),
        ],
      ).createShader(Offset.zero & size);
    final fleshStroke = Paint()
      ..color = const Color(0xFFB0C239)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawPath(outer, shellFill);
    canvas.drawPath(outer, shellStroke);
    canvas.drawPath(flesh, fleshFill);
    canvas.drawPath(flesh, fleshStroke);

    final highlight = Paint()
      ..color = const Color(0x66FFF59B)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.18, size.height * 0.11, 34, 12),
      highlight,
    );

    final edgeDot = Paint()..color = const Color(0xFF16412F);
    final lightDot = Paint()..color = const Color(0x55FFF59B);
    final dots = <Offset>[
      Offset(size.width * 0.79, size.height * 0.18),
      Offset(size.width * 0.83, size.height * 0.27),
      Offset(size.width * 0.85, size.height * 0.34),
      Offset(size.width * 0.87, size.height * 0.42),
      Offset(size.width * 0.88, size.height * 0.50),
      Offset(size.width * 0.86, size.height * 0.58),
      Offset(size.width * 0.83, size.height * 0.66),
      Offset(size.width * 0.77, size.height * 0.86),
      Offset(size.width * 0.27, size.height * 0.23),
      Offset(size.width * 0.22, size.height * 0.33),
      Offset(size.width * 0.17, size.height * 0.57),
      Offset(size.width * 0.24, size.height * 0.77),
    ];
    for (final dot in dots) {
      canvas.drawCircle(dot, 2.4, edgeDot);
    }

    final glowDots = <Offset>[
      Offset(size.width * 0.31, size.height * 0.15),
      Offset(size.width * 0.68, size.height * 0.21),
      Offset(size.width * 0.19, size.height * 0.74),
      Offset(size.width * 0.72, size.height * 0.73),
      Offset(size.width * 0.61, size.height * 0.33),
    ];
    for (final dot in glowDots) {
      canvas.drawCircle(dot, 3.1, lightDot);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ignore: unused_element
class _AvocadoLeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.08, size.height * 0.56)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.06,
        size.width * 0.88,
        size.height * 0.18,
      )
      ..quadraticBezierTo(
        size.width * 0.86,
        size.height * 0.78,
        size.width * 0.18,
        size.height * 0.86,
      )
      ..quadraticBezierTo(
        size.width * 0.04,
        size.height * 0.74,
        size.width * 0.08,
        size.height * 0.56,
      )
      ..close();

    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFAEE652),
          Color(0xFF3EAF37),
        ],
      ).createShader(Offset.zero & size);
    final stroke = Paint()
      ..color = const Color(0xFF113A3C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final vein = Paint()
      ..color = const Color(0x664A8E27)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
    canvas.drawLine(
      Offset(size.width * 0.18, size.height * 0.68),
      Offset(size.width * 0.80, size.height * 0.34),
      vein,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ignore: unused_element
class _AvocadoLimbPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.48, size.height * 0.02)
      ..quadraticBezierTo(
        size.width * 0.08,
        size.height * 0.28,
        size.width * 0.18,
        size.height * 0.80,
      )
      ..quadraticBezierTo(
        size.width * 0.26,
        size.height * 0.98,
        size.width * 0.50,
        size.height * 0.98,
      )
      ..quadraticBezierTo(
        size.width * 0.74,
        size.height * 0.98,
        size.width * 0.82,
        size.height * 0.80,
      )
      ..quadraticBezierTo(
        size.width * 0.92,
        size.height * 0.28,
        size.width * 0.52,
        size.height * 0.02,
      )
      ..close();

    final fill = Paint()..color = const Color(0xFF67BF37);
    final stroke = Paint()
      ..color = const Color(0xFF103A3B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ignore: unused_element
class _AvocadoMouthPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF11363C)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3.6;
    final path = Path()
      ..moveTo(size.width * 0.14, size.height * 0.42)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.84,
        size.width * 0.42,
        size.height * 0.60,
      )
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.96,
        size.width * 0.60,
        size.height * 0.70,
      )
      ..quadraticBezierTo(
        size.width * 0.76,
        size.height * 0.90,
        size.width * 0.86,
        size.height * 0.42,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
