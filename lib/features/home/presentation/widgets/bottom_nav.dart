import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';

class ThemedBottomDockNav extends StatefulWidget {
  final double safeBottom;
  final double introT;
  final int initialIndex;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onPlusTap;
  const ThemedBottomDockNav(
      {super.key,
      required this.safeBottom,
      required this.introT,
      this.initialIndex = 0,
      this.onTabSelected,
      this.onPlusTap});

  @override
  State<ThemedBottomDockNav> createState() => _ThemedBottomDockNavState();
}

class _ThemedBottomDockNavState extends State<ThemedBottomDockNav>
    with TickerProviderStateMixin {
  late int activeIndex;
  bool plusPressed = false;
  late final AnimationController tapPulse;
  late final AnimationController idleBreath;

  @override
  void initState() {
    super.initState();
    activeIndex = widget.initialIndex.clamp(0, 4);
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
    final plusCenterX = navPad + (navWidth * 0.5);
    final notchCenterX = plusCenterX;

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
                        tapKey: const Key('homeTab'),
                        icon: Icons.home_rounded,
                        label: context.l10n.homeTab,
                        active: activeIndex == 0,
                        onTap: () {
                          setState(() => activeIndex = 0);
                          widget.onTabSelected?.call(0);
                        },
                      ),
                    ),
                    Expanded(
                      child: _DockTabItem(
                        tapKey: const Key('libraryTab'),
                        icon: Icons.library_books_outlined,
                        label: context.l10n.libraryTab,
                        active: activeIndex == 1,
                        onTap: () {
                          setState(() => activeIndex = 1);
                          widget.onTabSelected?.call(1);
                        },
                      ),
                    ),
                    const Expanded(child: SizedBox()),
                    Expanded(
                      child: _DockTabItem(
                        tapKey: const Key('progressTab'),
                        icon: Icons.bar_chart_rounded,
                        label: context.l10n.progressTab,
                        active: activeIndex == 3,
                        onTap: () {
                          setState(() => activeIndex = 3);
                          widget.onTabSelected?.call(3);
                        },
                      ),
                    ),
                    Expanded(
                      child: _DockTabItem(
                        tapKey: const Key('profileTab'),
                        icon: Icons.person_outline_rounded,
                        label: context.l10n.profileTab,
                        active: activeIndex == 4,
                        onTap: () {
                          setState(() => activeIndex = 4);
                          widget.onTabSelected?.call(4);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: plusCenterX - (plusSize / 2),
                bottom: plusBottom,
                child: GestureDetector(
                  key: const Key('plusButton'),
                  onTapDown: (_) => setState(() => plusPressed = true),
                  onTapUp: (_) {
                    setState(() => plusPressed = false);
                    tapPulse
                      ..reset()
                      ..forward();
                    widget.onPlusTap?.call();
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
  final Key? tapKey;
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _DockTabItem(
      {this.tapKey,
      required this.icon,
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
      key: widget.tapKey,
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
