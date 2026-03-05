import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const CloneApp());

class CloneApp extends StatelessWidget {
  const CloneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: const TextScaler.linear(1.0)),
          child: child!,
        );
      },
      theme: ThemeData(
        useMaterial3: false,
        scaffoldBackgroundColor: const Color(0xFFFCF6FC),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        fontFamily: 'SF Pro Text',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController intro;
  late final AnimationController ambient;
  late final AnimationController plusIn;

  @override
  void initState() {
    super.initState();
    intro = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..forward();
    ambient = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 4200))
      ..repeat(reverse: true);
    plusIn = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 620))
      ..forward();
  }

  @override
  void dispose() {
    intro.dispose();
    ambient.dispose();
    plusIn.dispose();
    super.dispose();
  }

  double st(double a, double b, {Curve c = Curves.easeOutCubic}) {
    final t = ((intro.value - a) / (b - a)).clamp(0.0, 1.0);
    return c.transform(t);
  }

  Widget entry(
      {required Widget child,
      required double a,
      required double b,
      double dy = 14,
      double ss = .975,
      Curve c = Curves.easeOutCubic}) {
    final t = st(a, b, c: c);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * dy),
        child: Transform.scale(scale: ss + (1 - ss) * t, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final sx = (mq.size.width / 390).clamp(0.92, 1.08);
    final vy = (mq.size.height / 844).clamp(0.78, 1.0);
    final s = (sx * vy).clamp(0.74, 1.0);

    return AnimatedBuilder(
      animation: Listenable.merge([intro, ambient, plusIn]),
      builder: (context, _) {
        final p = ambient.value * math.pi * 2;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: entry(
                      a: 0, b: .22, dy: 10, ss: .985, child: const HeaderRow()),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      children: [
                        entry(
                          a: .14,
                          b: .48,
                          dy: 16,
                          ss: .972,
                          c: Curves.easeOutExpo,
                          child: BackToSchoolCard(h: 156 * s, phase: p),
                        ),
                        SizedBox(height: 14 * s),
                        entry(
                          a: .30,
                          b: .70,
                          dy: 16,
                          ss: .972,
                          c: Curves.easeOutExpo,
                          child: FeynmanCard(
                              h: 166 * s,
                              phase: p + .9,
                              introT: st(.26, .9, c: Curves.easeOutBack)),
                        ),
                        SizedBox(height: 14 * s),
                        entry(
                          a: .46,
                          b: .90,
                          dy: 16,
                          ss: .972,
                          c: Curves.easeOutExpo,
                          child: NotesCard(h: 160 * s, phase: p + 1.8),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: ThemedBottomDockNav(
            safeBottom: mq.padding.bottom,
            introT: Curves.easeOutBack.transform(plusIn.value),
          ),
        );
      },
    );
  }
}

class HeaderRow extends StatelessWidget {
  const HeaderRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 37,
          height: 37,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF7A4CC8), Color(0xFF252B46)]),
            boxShadow: [
              BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                  spreadRadius: -3)
            ],
          ),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: Text(
            'Hi, Baran Öner!',
            style: TextStyle(
                color: Color(0xFF23252B),
                fontSize: 23.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -.35,
                height: 1),
          ),
        ),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE6E7EC)),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x13000000),
                  blurRadius: 12,
                  offset: Offset(0, 3),
                  spreadRadius: -5)
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MiniFlagUS(),
              SizedBox(width: 5),
              MiniFlagIS(),
              SizedBox(width: 7),
              Text('en',
                  style: TextStyle(
                      color: Color(0xFF25272D),
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    );
  }
}

class MiniFlagUS extends StatelessWidget {
  const MiniFlagUS({super.key});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          width: 22,
          height: 15,
          child: Stack(children: [
            Container(color: Colors.white),
            for (int i = 0; i < 7; i++)
              Positioned(
                  top: i * 2.2,
                  left: 0,
                  right: 0,
                  child:
                      Container(height: 1.1, color: const Color(0xFFD9505A))),
            Positioned(
                left: 0,
                top: 0,
                child: Container(
                    width: 9, height: 8, color: const Color(0xFF3564B0))),
          ]),
        ),
      );
}

class MiniFlagIS extends StatelessWidget {
  const MiniFlagIS({super.key});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          width: 22,
          height: 15,
          child: Stack(children: [
            Container(color: const Color(0xFF2D57A4)),
            Center(
                child: Container(width: 22, height: 3.1, color: Colors.white)),
            Center(
                child: Container(width: 3.1, height: 15, color: Colors.white)),
            Center(
                child: Container(
                    width: 22, height: 1.5, color: const Color(0xFFE04E56))),
            Center(
                child: Container(
                    width: 1.5, height: 15, color: const Color(0xFFE04E56))),
          ]),
        ),
      );
}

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
  const CuteButton(
      {super.key, required this.w, required this.h, required this.child});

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
  const BackToSchoolCard({super.key, required this.h, required this.phase});

  @override
  Widget build(BuildContext context) {
    return CardShell(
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
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Back to school',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 25.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.4,
                      height: 1)),
              const SizedBox(height: 7),
              Text('Sale 50% off',
                  style: TextStyle(
                      color: Colors.white.withOpacity(.95),
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              CuteButton(
                w: math.min(236, left - 4),
                h: 54,
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Text.rich(TextSpan(
                      style: TextStyle(
                          color: Color(0xFF35383D),
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700),
                      children: [
                        TextSpan(text: 'Get Now '),
                        TextSpan(
                            text: '50% off',
                            style: TextStyle(
                                color: Color(0xFFE6464D),
                                fontWeight: FontWeight.w800))
                      ])),
                  SizedBox(width: 6),
                  Icon(Icons.card_giftcard_rounded,
                      size: 20, color: Color(0xFFE6464D)),
                ]),
              ),
            ]),
          ),
          Positioned(
              right: -8,
              bottom: -10 + math.sin(phase) * 2.6,
              child: SchoolArt(phase: phase)),
        ]);
      }),
    );
  }
}

class FeynmanCard extends StatelessWidget {
  final double h;
  final double phase;
  final double introT;
  const FeynmanCard(
      {super.key, required this.h, required this.phase, required this.introT});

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
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('Start\nLearning',
                      style: TextStyle(
                          color: Color(0xFF35383D),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          height: 1.05)),
                  SizedBox(width: 8),
                  Icon(Icons.auto_awesome_rounded,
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
  const NotesCard({super.key, required this.h, required this.phase});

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
              const Text('Create Notes',
                  style: TextStyle(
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
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('Create Notes',
                      style: TextStyle(
                          color: Color(0xFF35383D),
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800)),
                  SizedBox(width: 8),
                  Icon(Icons.auto_awesome_rounded,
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

class ThemedBottomDockNav extends StatefulWidget {
  final double safeBottom;
  final double introT;
  const ThemedBottomDockNav(
      {super.key, required this.safeBottom, required this.introT});

  @override
  State<ThemedBottomDockNav> createState() => _ThemedBottomDockNavState();
}

class _ThemedBottomDockNavState extends State<ThemedBottomDockNav>
    with TickerProviderStateMixin {
  int activeIndex = 0;
  bool plusPressed = false;
  late final AnimationController tapPulse;
  late final AnimationController idleBreath;

  @override
  void initState() {
    super.initState();
    tapPulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 360))
      ..addListener(() => setState(() {}));
    idleBreath = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat(reverse: true)
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    tapPulse.dispose();
    idleBreath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const dockHeight = 78.0;
    const plusSize = 58.0;
    const notchGap = 2.0;
    const navPad = 20.0;

    final t = Curves.easeOutCubic.transform(widget.introT.clamp(0.0, 1.0));
    final pulse = math.sin(tapPulse.value * math.pi);
    final breath = 1 + math.sin(idleBreath.value * math.pi * 2) * .012;
    final plusScale =
        (0.9 + t * .1) * breath * (plusPressed ? .96 : 1) * (1 + pulse * .06);
    final bottomInset = widget.safeBottom > 0 ? widget.safeBottom : 8.0;
    final plusBottom = bottomInset + 14.0;
    final totalHeight = bottomInset + dockHeight + 6;
    final screenW = MediaQuery.of(context).size.width;
    final navWidth = screenW - (navPad * 2);
    final plusCenterX = navPad + (navWidth * 0.625);
    final notchCenterX = plusCenterX - 8;

    return SizedBox(
      height: totalHeight,
      child: Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 8),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned.fill(
                child: ColoredBox(color: Color(0xFFFCF6FC)),
              ),
              Positioned(
                left: 8,
                right: 8,
                bottom: 0,
                height: dockHeight + bottomInset,
                child: ClipPath(
                  clipper: _DockNotchClipper(
                    cornerRadius: 26,
                    notchRadius: (plusSize / 2) + notchGap,
                    notchDepth: 16,
                    centerX: notchCenterX,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFEFD),
                      border: Border.all(color: const Color(0xFFECEEF4)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1F000000),
                          blurRadius: 28,
                          offset: Offset(0, -6),
                          spreadRadius: -14,
                        ),
                        BoxShadow(
                          color: Color(0x0BFFFFFF),
                          blurRadius: 18,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 20,
                          right: 20,
                          top: 0,
                          child: Container(
                            height: 3.5,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0x20F86A73),
                                  Color(0x204D4BE0),
                                  Color(0x202EC8BC),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: bottomInset + 8,
                child: Row(
                  children: [
                    Expanded(
                      child: _DockTabItem(
                        icon: Icons.home_rounded,
                        label: 'Home',
                        active: activeIndex == 0,
                        onTap: () => setState(() => activeIndex = 0),
                      ),
                    ),
                    Expanded(
                      child: _DockTabItem(
                        icon: Icons.library_books_outlined,
                        label: 'Library',
                        active: activeIndex == 1,
                        onTap: () => setState(() => activeIndex = 1),
                      ),
                    ),
                    const Expanded(child: SizedBox()),
                    Expanded(
                      child: _DockTabItem(
                        icon: Icons.person_outline_rounded,
                        label: 'Profile',
                        active: activeIndex == 3,
                        onTap: () => setState(() => activeIndex = 3),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: plusCenterX - (plusSize / 2),
                bottom: plusBottom,
                child: GestureDetector(
                  onTapDown: (_) => setState(() => plusPressed = true),
                  onTapUp: (_) {
                    setState(() => plusPressed = false);
                    tapPulse
                      ..reset()
                      ..forward();
                  },
                  onTapCancel: () => setState(() => plusPressed = false),
                  child: Transform.scale(
                    scale: plusScale,
                    child: Container(
                      width: plusSize,
                      height: plusSize,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF484D57), Color(0xFF30343C)],
                        ),
                        borderRadius: BorderRadius.circular(19),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 22,
                            offset: Offset(0, 7),
                            spreadRadius: -9,
                          ),
                          BoxShadow(
                            color: Color(0x10000000),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                            spreadRadius: -3,
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            left: 8,
                            right: 8,
                            top: 7,
                            child: Container(
                              height: 9.5,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.15),
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                          ),
                          const Center(
                            child: Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockNotchClipper extends CustomClipper<Path> {
  final double cornerRadius;
  final double notchRadius;
  final double notchDepth;
  final double centerX;
  const _DockNotchClipper(
      {required this.cornerRadius,
      required this.notchRadius,
      required this.notchDepth,
      required this.centerX});

  @override
  Path getClip(Size size) {
    final cx = centerX.clamp(notchRadius + 24, size.width - notchRadius - 24);
    final notchStart = cx - notchRadius - 8;
    final notchEnd = cx + notchRadius + 8;

    return Path()
      ..moveTo(0, cornerRadius)
      ..quadraticBezierTo(0, 0, cornerRadius, 0)
      ..lineTo(notchStart, 0)
      ..cubicTo(
        cx - notchRadius - 5,
        0,
        cx - notchRadius + 1,
        0,
        cx - notchRadius + 5,
        notchDepth * .68,
      )
      ..arcToPoint(
        Offset(cx + notchRadius - 5, notchDepth * .68),
        radius: Radius.circular(notchRadius + 3),
        clockwise: false,
      )
      ..cubicTo(
        cx + notchRadius - 1,
        0,
        cx + notchRadius + 5,
        0,
        notchEnd,
        0,
      )
      ..lineTo(size.width - cornerRadius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, cornerRadius)
      ..lineTo(size.width, size.height - cornerRadius)
      ..quadraticBezierTo(
          size.width, size.height, size.width - cornerRadius, size.height)
      ..lineTo(cornerRadius, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - cornerRadius)
      ..close();
  }

  @override
  bool shouldReclip(covariant _DockNotchClipper oldClipper) =>
      oldClipper.cornerRadius != cornerRadius ||
      oldClipper.notchRadius != notchRadius ||
      oldClipper.notchDepth != notchDepth ||
      oldClipper.centerX != centerX;
}

class _DockTabItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _DockTabItem(
      {required this.icon,
      required this.label,
      required this.active,
      required this.onTap});

  @override
  State<_DockTabItem> createState() => _DockTabItemState();
}

class _DockTabItemState extends State<_DockTabItem> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.active ? const Color(0xFF1F2532) : const Color(0xFF707684);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => pressed = true),
      onTapCancel: () => setState(() => pressed = false),
      onTapUp: (_) => setState(() => pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        curve: Curves.fastOutSlowIn,
        scale: pressed ? .96 : 1,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          offset: Offset.zero,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.fastOutSlowIn,
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: widget.active
                      ? const Color(0x132F3653)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(13),
                  border: widget.active
                      ? Border.all(color: const Color(0xFFE1E6F3))
                      : null,
                ),
                child: Icon(widget.icon, size: 24, color: c),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  color: c,
                  fontSize: 12.5,
                  fontWeight: widget.active ? FontWeight.w700 : FontWeight.w500,
                  height: 1,
                ),
                child: Text(widget.label),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: widget.active ? 1 : 0,
                child: Container(
                  width: 5,
                  height: 5,
                  margin: const EdgeInsets.only(top: 3),
                  decoration: const BoxDecoration(
                      color: Color(0xFF2C3347), shape: BoxShape.circle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
