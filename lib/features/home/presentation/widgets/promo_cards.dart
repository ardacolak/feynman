import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';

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
                  Center(child: widget.child),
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
          final left = c.maxWidth * .58;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 18,
              top: 10,
              bottom: 8,
              width: left,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppStrings.of(context, 'back_to_school'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.4,
                            height: 1)),
                    const SizedBox(height: 7),
                    Text(AppStrings.of(context, 'sale_50_off'),
                        style: TextStyle(
                            color: Colors.white.withOpacity(.95),
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    const Spacer(),
                    CuteButton(
                      w: math.min(236, left - 4),
                      h: 54,
                      onTap: onTap,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text.rich(TextSpan(
                            style: const TextStyle(
                                color: Color(0xFF35383D),
                                fontSize: 15.5,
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
            Positioned(
                right: -8,
                bottom: -10 + math.sin(phase) * 2.6,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: onTap,
                  child: SchoolArt(phase: phase),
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
    return CardShell(
      h: h,
      g: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF4D4BE0), Color(0xFFD1CEF3)]),
      child: LayoutBuilder(builder: (context, c) {
        final left = c.maxWidth * .54;
        return Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 18,
            top: 8,
            bottom: 6,
            width: left,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Feynman AI',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.35,
                      height: 1)),
              const SizedBox(height: 6),
              const Text('Use Feynman Technique',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.1)),
              Text('to learn and memorize anything',
                  style: TextStyle(
                      color: Colors.white.withOpacity(.95),
                      fontSize: 12.8,
                      fontWeight: FontWeight.w600,
                      height: 1.2)),
              const Spacer(),
              CuteButton(
                w: math.min(172, left - 6),
                h: 72,
                onTap: onTap,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(AppStrings.of(context, 'start_learning'),
                      style: const TextStyle(
                          color: Color(0xFF35383D),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          height: 1.05)),
                  const SizedBox(width: 8),
                  const Icon(Icons.auto_awesome_rounded,
                      size: 21, color: Color(0xFF6656F0)),
                ]),
              ),
            ]),
          ),
          Positioned(
            left: left - 6,
            top: 8 + math.sin(phase * 1.8) * 1.2,
            child: Transform.rotate(
              angle: -.24 + (1 - introT) * .24 + math.sin(phase * 1.7) * .035,
              child: Transform.scale(
                  scale: .9 + introT * .1, child: const APlusBadge()),
            ),
          ),
          Positioned(
              right: -16,
              bottom: -28 + math.sin(phase * 1.1) * 2.8,
              child: RaccoonArt(phase: phase, introT: introT)),
        ]);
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
        final left = c.maxWidth * .57;
        return Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 18,
            top: 12,
            bottom: 10,
            width: left,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(AppStrings.of(context, 'create_notes'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.35,
                      height: 1)),
              const SizedBox(height: 10),
              Text(
                  'Create notes, quizzes,\nflashcards and more to help\nyou learn faster.',
                  style: TextStyle(
                      color: Colors.white.withOpacity(.95),
                      fontSize: 13.8,
                      fontWeight: FontWeight.w600,
                      height: 1.18)),
              const Spacer(),
              CuteButton(
                w: math.min(196, left - 4),
                h: 48,
                onTap: onActionTap,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(AppStrings.of(context, 'create_notes'),
                      style: const TextStyle(
                          color: Color(0xFF35383D),
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  const Icon(Icons.auto_awesome_rounded,
                      size: 18, color: Color(0xFF7A46F1)),
                ]),
              ),
            ]),
          ),
          Positioned(
              right: -8,
              bottom: -22 + math.sin(phase * 1.12) * 2.4,
              child: NotebookArt(phase: phase)),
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

class NotebookArt extends StatelessWidget {
  final double phase;
  const NotebookArt({super.key, required this.phase});

  @override
  Widget build(BuildContext context) {
    final bob = math.sin(phase * 1.28) * 2.6;
    final tilt = -0.2 + math.sin(phase * 1.45) * 0.055;
    final blink = math.sin(phase * 3.1) > .92 ? .14 : 1.0;
    final smile = 19 + math.sin(phase * 1.8) * 2.8;
    final twinkle = .55 + .45 * ((math.sin(phase * 2.4) + 1) / 2);
    return SizedBox(
      width: 174,
      height: 158,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(
          right: 6,
          bottom: 2 + bob,
          child: Transform.rotate(
            angle: tilt,
            child: Container(
              width: 130,
              height: 148,
              decoration: BoxDecoration(
                color: const Color(0xFFA4DD63),
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: const Color(0xFF3C7A22), width: 4),
              ),
              child: Stack(children: [
                Positioned(
                  left: -6,
                  top: 20,
                  child: Column(
                    children: List.generate(
                      4,
                      (_) => Container(
                        width: 13,
                        height: 9,
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                            color: const Color(0xFF95D854),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                                color: const Color(0xFF3C7A22), width: 2)),
                      ),
                    ),
                  ),
                ),
                Positioned(
                    right: -6, top: 28 + math.sin(phase) * 1.2, child: _tab()),
                Positioned(
                    right: -6,
                    top: 60 + math.sin(phase + .8) * 1.2,
                    child: _tab()),
                Positioned(
                    right: -6,
                    top: 92 + math.sin(phase + 1.6) * 1.2,
                    child: _tab()),
                Positioned(
                    left: 41,
                    top: 74,
                    child: Row(children: [
                      _eye(blink),
                      const SizedBox(width: 22),
                      _eye(blink)
                    ])),
                Positioned(
                    left: 53,
                    top: 93,
                    child: Container(
                        width: smile,
                        height: 10,
                        decoration: const BoxDecoration(
                            border: Border(
                                bottom: BorderSide(
                                    color: Color(0xFF394A2C), width: 3)),
                            borderRadius:
                                BorderRadius.all(Radius.circular(10))))),
                Positioned(left: 38, top: 94, child: _blush()),
                Positioned(left: 83, top: 94, child: _blush()),
              ]),
            ),
          ),
        ),
        Positioned(
          left: 2,
          top: 31,
          child: Opacity(
            opacity: twinkle,
            child: Transform.scale(
              scale: .83 + (math.sin(phase * 2.2) + 1) * .07,
              child: const Icon(Icons.auto_awesome_rounded,
                  size: 12, color: Colors.white),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _tab() => Container(
      width: 15,
      height: 28,
      decoration: BoxDecoration(
          color: const Color(0xFF83C744),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF3C7A22), width: 3)));
  Widget _eye(double blink) => Transform.scale(
      scaleY: blink,
      child: Container(
          width: 9,
          height: 9,
          decoration: const BoxDecoration(
              color: Color(0xFF394A2C), shape: BoxShape.circle)));
  Widget _blush() => Container(
      width: 8,
      height: 6,
      decoration: BoxDecoration(
          color: const Color(0x66FFFFFF),
          borderRadius: BorderRadius.circular(6)));
}
