import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_illustrations.dart';
import 'package:ogrenme_ui_clone/app/widgets/animated_fire_icon.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/progress_ui_shell.dart';

const Color _kGreen = Color(0xFF22C55E);
const Color _kGreenDark = Color(0xFF16A34A);
const Color _kGreenSoft = Color(0xFF86EFAC);
const Color _kGreenTint = Color(0xFFF7FEEB);
const Color _kLime = Color(0xFF84CC16);
const Color _kYellow = Color(0xFFFACC15);
const Color _kAmber = Color(0xFFF59E0B);
const Color _kInactiveStroke = Color(0xFFDAD7D2);
const String _kMascotAsset = ProgressIllustrations.headerMascot;

class StatsHeaderCard extends StatelessWidget {
  const StatsHeaderCard({
    super.key,
    this.scale = 1,
  });

  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale.clamp(0.78, 1.0).toDouble();
    return ProgressSurfaceCard(
      padding: EdgeInsets.fromLTRB(18 * s, 14 * s, 12 * s, 12 * s),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final mascotWidth = math.min(142.0 * s, constraints.maxWidth * 0.34);
          return SizedBox(
            height: 108 * s,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 6 * s, bottom: 4 * s),
                    child: LayoutBuilder(
                      builder: (context, textConstraints) {
                        return FittedBox(
                          alignment: Alignment.topLeft,
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: textConstraints.maxWidth,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Progress',
                                  style: TextStyle(
                                    fontSize: 28 * s,
                                    fontWeight: FontWeight.w800,
                                    color: progressTextPrimaryColor,
                                  ),
                                ),
                                SizedBox(height: 8 * s),
                                Text(
                                  'Keep your streak alive and continue\nyour learning journey.',
                                  style: TextStyle(
                                    fontSize: 14 * s,
                                    fontWeight: FontWeight.w500,
                                    color: progressTextSecondaryColor,
                                    height: 1.34,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(
                  width: mascotWidth,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: mascotWidth,
                        height: mascotWidth,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0x14F59E0B),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 2 * s,
                        top: 22 * s,
                        child: ProgressSparkle(size: 9 * s, color: _kYellow),
                      ),
                      Positioned(
                        left: 10 * s,
                        bottom: 28 * s,
                        child: ProgressSparkle(size: 8 * s, color: _kGreenSoft),
                      ),
                      Positioned(
                        right: 20 * s,
                        top: 10 * s,
                        child: ProgressSparkle(size: 8 * s, color: _kYellow),
                      ),
                      Positioned(
                        right: -4 * s,
                        bottom: -2 * s,
                        child: ClipRect(
                          child: Align(
                            alignment: Alignment.bottomRight,
                            widthFactor: 0.78,
                            heightFactor: 0.82,
                            child: Transform.translate(
                              offset: Offset(16 * s, 8 * s),
                              child: Image.asset(
                                _kMascotAsset,
                                width: mascotWidth * 1.62,
                                height: 122 * s,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.medium,
                                errorBuilder: (_, __, ___) =>
                                    const _MascotFallback(),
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
          );
        },
      ),
    );
  }
}

class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.snapshot,
    this.scale = 1,
  });

  final ProgressSnapshot? snapshot;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale.clamp(0.78, 1.0).toDouble();
    final streak = snapshot?.currentStreak ?? 0;
    final bestStreak = snapshot?.bestStreak ?? 0;
    final activeDays = snapshot?.activeDaysThisWeek ?? 0;

    return ProgressSurfaceCard(
      padding: EdgeInsets.fromLTRB(12 * s, 14 * s, 12 * s, 14 * s),
      backgroundColor: _kGreenTint,
      borderColor: const Color(0xFFD9EFB6),
      child: SizedBox(
        height: 108 * s,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 96 * s,
              child: Center(
                child: _FireBadgeDecoration(scale: s),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: 2 * s, right: 8 * s, top: 2 * s),
                child: LayoutBuilder(
                  builder: (context, textConstraints) {
                    return FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: textConstraints.maxWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '$streak',
                                  style: TextStyle(
                                    fontSize: 36 * s,
                                    fontWeight: FontWeight.w800,
                                    color: _kGreenDark,
                                  ),
                                ),
                                SizedBox(width: 6 * s),
                                Flexible(
                                  child: Padding(
                                    padding: EdgeInsets.only(bottom: 7 * s),
                                    child: Text(
                                      'day streak',
                                      maxLines: 1,
                                      overflow: TextOverflow.fade,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 16.5 * s,
                                        fontWeight: FontWeight.w700,
                                        color: _kGreenDark,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6 * s),
                            _MetricLine(
                              icon: Icons.star_rounded,
                              iconColor: _kYellow,
                              scale: s,
                              spans: [
                                TextSpan(
                                  text: 'Best: ',
                                  style: TextStyle(
                                    color: progressTextSecondaryColor,
                                    fontSize: 12.5 * s,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(
                                  text: '$bestStreak',
                                  style: TextStyle(
                                    color: _kGreenDark,
                                    fontSize: 12.5 * s,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(
                                  text: ' days',
                                  style: TextStyle(
                                    color: progressTextSecondaryColor,
                                    fontSize: 12.5 * s,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6 * s),
                            _MetricLine(
                              icon: Icons.calendar_month_rounded,
                              iconColor: _kGreenDark,
                              scale: s,
                              maxLines: 2,
                              spans: [
                                TextSpan(
                                  text: '$activeDays',
                                  style: TextStyle(
                                    color: _kGreenDark,
                                    fontSize: 12.5 * s,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(
                                  text: ' active days this week',
                                  style: TextStyle(
                                    color: progressTextSecondaryColor,
                                    fontSize: 12.5 * s,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Container(
              width: 1,
              margin: EdgeInsets.symmetric(vertical: 4 * s),
              color: const Color(0xFFDCEBC8),
            ),
            SizedBox(width: 9 * s),
            SizedBox(
              width: 72 * s,
              child: LayoutBuilder(
                builder: (context, badgeConstraints) {
                  return FittedBox(
                    alignment: Alignment.center,
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: badgeConstraints.maxWidth,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Keep going!',
                            style: TextStyle(
                              fontSize: 12 * s,
                              fontWeight: FontWeight.w700,
                              color: _kGreenDark,
                            ),
                          ),
                          SizedBox(height: 9 * s),
                          _HexBadge(
                            size: 46 * s,
                            outerColor: Color(0xFFFFD04F),
                            innerColor: Color(0xFFF7B500),
                            insetColor: Color(0xFFFFE079),
                            child: Icon(
                              Icons.bolt_rounded,
                              color: Colors.white,
                              size: 21 * s,
                            ),
                          ),
                          SizedBox(height: 7 * s),
                          Text(
                            '+10 XP',
                            style: TextStyle(
                              fontSize: 12 * s,
                              fontWeight: FontWeight.w800,
                              color: _kGreenDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ThisWeekCard extends StatelessWidget {
  const ThisWeekCard({
    super.key,
    required this.snapshot,
    this.scale = 1,
  });

  final ProgressSnapshot? snapshot;
  final double scale;

  List<_WeekVisualState> _buildWeekStates() {
    if (snapshot == null || snapshot!.weekDays.length != 7) {
      final todayIndex = DateTime.now().weekday - 1;
      return List<_WeekVisualState>.generate(
        7,
        (index) => _WeekVisualState(
          label: _kWeekLabels[index],
          today: index == todayIndex,
        ),
      );
    }

    final days = snapshot!.weekDays;
    return List<_WeekVisualState>.generate(days.length, (index) {
      final day = days[index];
      final isToday = DateUtils.isSameDay(day.date, DateTime.now());
      return _WeekVisualState(
        label: _kWeekLabels[index],
        complete: !isToday && day.hitDailyGoal,
        today: isToday,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = scale.clamp(0.78, 1.0).toDouble();
    final weekStates = _buildWeekStates();
    return ProgressSurfaceCard(
      padding: EdgeInsets.fromLTRB(18 * s, 14 * s, 18 * s, 12 * s),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This week',
                style: TextStyle(
                  fontSize: 15 * s,
                  fontWeight: FontWeight.w800,
                  color: progressTextPrimaryColor,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Great effort! Keep it up!',
                          style: TextStyle(
                            fontSize: 11.5 * s,
                            fontWeight: FontWeight.w700,
                            color: _kGreenDark,
                          ),
                        ),
                        SizedBox(width: 4 * s),
                        ProgressSparkle(size: 10 * s, color: _kYellow),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14 * s),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final state in weekStates)
                _WeekStatusDot(state: state, scale: s),
            ],
          ),
        ],
      ),
    );
  }
}

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.safeBottom,
    required this.onPlusTap,
    required this.onTabSelected,
  });

  final double safeBottom;
  final VoidCallback onPlusTap;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final bottomInset = math.max(safeBottom, 10.0);
    return SizedBox(
      height: bottomInset + 88,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 8,
            right: 8,
            bottom: bottomInset,
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: progressSurfaceCardBorderColor),
                boxShadow: const [
                  BoxShadow(
                    color: progressSurfaceCardShadowColor,
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _BottomNavItem(
                      icon: Icons.home_rounded,
                      label: 'Home',
                      active: false,
                      onTap: () => onTabSelected(0),
                    ),
                  ),
                  Expanded(
                    child: _BottomNavItem(
                      icon: Icons.library_books_outlined,
                      label: 'Library',
                      active: false,
                      onTap: () => onTabSelected(1),
                    ),
                  ),
                  const SizedBox(width: 64),
                  const Expanded(
                    child: _BottomNavItem(
                      icon: Icons.bar_chart_rounded,
                      label: 'Progress',
                      active: true,
                    ),
                  ),
                  Expanded(
                    child: _BottomNavItem(
                      icon: Icons.person_outline_rounded,
                      label: 'Profile',
                      active: false,
                      onTap: () => onTabSelected(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomInset + 17,
            child: Center(
              child: GestureDetector(
                onTap: onPlusTap,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF4A505C), Color(0xFF2E3440)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x26000000),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 33,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MascotFallback extends StatelessWidget {
  const _MascotFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 104,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: progressSurfaceCardShadowColor,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.menu_book_rounded,
        size: 44,
        color: _kGreen,
      ),
    );
  }
}

class _MetricLine extends StatelessWidget {
  const _MetricLine({
    required this.icon,
    required this.iconColor,
    required this.spans,
    this.maxLines = 1,
    this.scale = 1,
  });

  final IconData icon;
  final Color iconColor;
  final List<InlineSpan> spans;
  final int maxLines;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildFireAwareProgressIcon(
          icon: icon,
          color: iconColor,
          size: 15 * scale,
        ),
        SizedBox(width: 7 * scale),
        Expanded(
          child: Text.rich(
            TextSpan(children: spans),
            maxLines: maxLines,
            overflow: maxLines == 1 ? TextOverflow.ellipsis : TextOverflow.fade,
          ),
        ),
      ],
    );
  }
}

Widget _buildFireAwareProgressIcon({
  required IconData icon,
  required Color color,
  required double size,
}) {
  if (icon == Icons.local_fire_department_rounded) {
    return AnimatedFireIcon(
      size: size,
      fallback: Icon(
        Icons.local_fire_department_rounded,
        size: size,
        color: color,
      ),
    );
  }

  return Icon(icon, size: size, color: color);
}

class _FireBadgeDecoration extends StatelessWidget {
  const _FireBadgeDecoration({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100 * scale,
      height: 90 * scale,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 5 * scale,
            top: 5 * scale,
            child: ProgressSparkle(size: 10 * scale, color: _kYellow),
          ),
          Positioned(
            right: 8 * scale,
            top: 6 * scale,
            child: ProgressSparkle(size: 8.5 * scale, color: _kYellow),
          ),
          Positioned(
            top: 9 * scale,
            child: Container(
              width: 76 * scale,
              height: 76 * scale,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: progressSurfaceCardShadowColor,
                    blurRadius: 20,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Center(
                child: AnimatedFireIcon(
                  size: 52 * scale,
                  fallback: Icon(
                    Icons.local_fire_department_rounded,
                    size: 50 * scale,
                    color: const Color(0xFFFFA523),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 2 * scale,
            bottom: 8 * scale,
            child: _LeafDecoration(flip: false, scale: scale),
          ),
          Positioned(
            right: 2 * scale,
            bottom: 8 * scale,
            child: _LeafDecoration(flip: true, scale: scale),
          ),
        ],
      ),
    );
  }
}

class _LeafDecoration extends StatelessWidget {
  const _LeafDecoration({
    required this.flip,
    required this.scale,
  });

  final bool flip;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final leaf = Container(
      width: 20 * scale,
      height: 12 * scale,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF93D53F), _kGreen],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
    );
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..scaleByDouble(flip ? -1.0 : 1.0, 1.0, 1.0, 1.0)
        ..rotateZ(-0.35),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          leaf,
          Positioned(
            left: 9 * scale,
            top: 2 * scale,
            child: Container(
              width: 3 * scale,
              height: 16 * scale,
              decoration: BoxDecoration(
                color: _kLime,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekStatusDot extends StatelessWidget {
  const _WeekStatusDot({
    required this.state,
    required this.scale,
  });

  final _WeekVisualState state;
  final double scale;

  @override
  Widget build(BuildContext context) {
    Widget circle;
    if (state.today) {
      circle = Container(
        width: 38 * scale,
        height: 38 * scale,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: _kAmber, width: 2 * scale),
        ),
        child: Center(
          child: Container(
            width: 22 * scale,
            height: 22 * scale,
            decoration: const BoxDecoration(
              color: _kYellow,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    } else if (state.complete) {
      circle = Container(
        width: 31 * scale,
        height: 31 * scale,
        decoration: const BoxDecoration(
          color: _kLime,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.check_rounded,
          size: 20 * scale,
          color: Colors.white,
        ),
      );
    } else {
      circle = Container(
        width: 31 * scale,
        height: 31 * scale,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: _kInactiveStroke, width: 1.8 * scale),
        ),
      );
    }

    return SizedBox(
      width: 42 * scale,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          circle,
          SizedBox(height: 7 * scale),
          Text(
            state.label,
            style: TextStyle(
              fontSize: 11.5 * scale,
              fontWeight: FontWeight.w700,
              color: state.today ? _kAmber : progressTextSecondaryColor,
            ),
          ),
          SizedBox(
            height: 14 * scale,
            child: state.today
                ? Text(
                    'Today',
                    style: TextStyle(
                      fontSize: 11.5 * scale,
                      fontWeight: FontWeight.w700,
                      color: _kAmber,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _WeekVisualState {
  const _WeekVisualState({
    required this.label,
    this.complete = false,
    this.today = false,
  });

  final String label;
  final bool complete;
  final bool today;
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.active,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = active ? _kGreenDark : progressTextSecondaryColor;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: active ? 50 : 34,
                height: active ? 30 : 26,
                decoration: BoxDecoration(
                  color: active ? const Color(0xFFF4FBEC) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: active ? 21 : 19, color: iconColor),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: iconColor,
                ),
              ),
              SizedBox(
                height: 3,
                child: active
                    ? Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          color: _kLime,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HexBadge extends StatelessWidget {
  const _HexBadge({
    required this.size,
    required this.outerColor,
    required this.innerColor,
    required this.insetColor,
    required this.child,
  });

  final double size;
  final Color outerColor;
  final Color innerColor;
  final Color insetColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HexBadgePainter(
          outerColor: outerColor,
          innerColor: innerColor,
          insetColor: insetColor,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _HexBadgePainter extends CustomPainter {
  const _HexBadgePainter({
    required this.outerColor,
    required this.innerColor,
    required this.insetColor,
  });

  final Color outerColor;
  final Color innerColor;
  final Color insetColor;

  @override
  void paint(Canvas canvas, Size size) {
    final outerPath = _hexagonPath(size, 0.48);
    final innerPath = _hexagonPath(size, 0.40);

    canvas.drawShadow(outerPath, progressSurfaceCardShadowColor, 10, false);
    canvas.drawPath(outerPath, Paint()..color = outerColor);
    canvas.drawPath(innerPath, Paint()..color = innerColor);

    final highlightPath = _hexagonPath(
      Size(size.width * 0.78, size.height * 0.78),
      0.44,
    );
    canvas.save();
    canvas.translate(size.width * 0.11, size.height * 0.08);
    canvas.drawPath(highlightPath, Paint()..color = insetColor);
    canvas.restore();
  }

  Path _hexagonPath(Size size, double radiusFactor) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * radiusFactor;
    final path = Path();
    for (var index = 0; index < 6; index++) {
      final angle = (math.pi / 3 * index) - (math.pi / 6);
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (index == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _HexBadgePainter oldDelegate) {
    return oldDelegate.outerColor != outerColor ||
        oldDelegate.innerColor != innerColor ||
        oldDelegate.insetColor != insetColor;
  }
}

const List<String> _kWeekLabels = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];
