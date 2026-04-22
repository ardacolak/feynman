import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/sheets/create_sheet.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/profile_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';

const Color _kPageBackground = Color(0xFFFFFCF7);
const Color _kCardBackground = Colors.white;
const Color _kCardBorder = Color(0xFFF0F2E8);
const Color _kCardShadow = Color(0x0F000000);
const Color _kTextPrimary = Color(0xFF1F2937);
const Color _kTextBody = Color(0xFF6B7280);
const Color _kGreen = Color(0xFF22C55E);
const Color _kGreenDark = Color(0xFF16A34A);
const Color _kGreenSoft = Color(0xFF86EFAC);
const Color _kGreenTint = Color(0xFFF7FEEB);
const Color _kLime = Color(0xFF84CC16);
const Color _kYellow = Color(0xFFFACC15);
const Color _kAmber = Color(0xFFF59E0B);
const Color _kOrange = Color(0xFFFB923C);
const Color _kTrack = Color(0xFFE8E7DD);
const Color _kInactiveStroke = Color(0xFFDAD7D2);
const String _kMascotAsset = 'assets/branding/create_notes_bear.png';
const double _kCardRadius = 16;

class ProgressScreenV3 extends StatefulWidget {
  final AnalyticsController? controller;

  const ProgressScreenV3({super.key, this.controller});

  @override
  State<ProgressScreenV3> createState() => _ProgressScreenV3State();
}

class _ProgressScreenV3State extends State<ProgressScreenV3> {
  ProgressSnapshot? _snapshot;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final snapshot = await ProgressTracker.load();
    if (!mounted) return;
    setState(() => _snapshot = snapshot);
  }

  Route<void> _fadeRoute(Widget page) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.02),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  void _handleTabSelected(int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (index == 1) {
      Navigator.of(context).pushReplacement(_fadeRoute(const LibraryScreen()));
      return;
    }
    if (index == 4) {
      Navigator.of(context).pushReplacement(_fadeRoute(const ProfileScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: _kPageBackground,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ProgressHeader(),
                  const SizedBox(height: 8),
                  _StreakSummaryCard(snapshot: _snapshot),
                  const SizedBox(height: 12),
                  _WeeklyTrackerCard(snapshot: _snapshot),
                  const SizedBox(height: 14),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Learning Journey',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _kTextPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final rightPanelWidth = math.max(
                        106.0,
                        math.min(124.0, constraints.maxWidth * 0.31),
                      );
                      const columnGap = 9.0;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Expanded(child: _LearningJourneyRoadmap()),
                          const SizedBox(width: columnGap),
                          SizedBox(
                            width: rightPanelWidth,
                            child: const _LevelStatsCard(),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _ProgressBottomNavBar(
        safeBottom: mq.padding.bottom,
        onPlusTap: () => showCreateSheet(context),
        onTabSelected: _handleTabSelected,
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mascotWidth = math.min(150.0, constraints.maxWidth * 0.38);
        return SizedBox(
          height: 96,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(10, 8, mascotWidth - 8, 0),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progress',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: _kTextPrimary,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Keep your streak alive and\ncontinue your learning journey.',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _kTextBody,
                        height: 1.36,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -4,
                right: 4,
                child: SizedBox(
                  width: mascotWidth,
                  height: 104,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Positioned(
                        left: 7,
                        top: 26,
                        child: _Sparkle(size: 9, color: _kYellow),
                      ),
                      const Positioned(
                        left: 18,
                        top: 56,
                        child: _Sparkle(size: 9, color: _kLime),
                      ),
                      const Positioned(
                        right: 20,
                        top: 16,
                        child: _Sparkle(size: 9, color: _kYellow),
                      ),
                      const Positioned(
                        right: 5,
                        top: 48,
                        child: _Sparkle(size: 9, color: _kOrange),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: ClipRect(
                          child: Align(
                            alignment: Alignment.bottomRight,
                            widthFactor: 0.76,
                            heightFactor: 0.78,
                            child: Transform.translate(
                              offset: const Offset(10, 7),
                              child: Image.asset(
                                _kMascotAsset,
                                width: mascotWidth * 1.3,
                                height: 108,
                                fit: BoxFit.contain,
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
              ),
            ],
          ),
        );
      },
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
            color: _kCardShadow,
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

class _StreakSummaryCard extends StatelessWidget {
  final ProgressSnapshot? snapshot;

  const _StreakSummaryCard({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final streak = snapshot?.currentStreak ?? 7;
    final bestStreak = snapshot?.bestStreak ?? 12;
    final activeDays = snapshot?.activeDaysThisWeek ?? 5;

    return _SurfaceCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      backgroundColor: _kGreenTint,
      borderColor: const Color(0xFFD9EFB6),
      child: SizedBox(
        height: 98,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(
              width: 100,
              child: Center(
                child: _FireBadgeDecoration(),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 2, right: 8, top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$streak',
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: _kGreenDark,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 7),
                          child: Text(
                            'day streak',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: _kGreenDark,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    _MetricLine(
                      icon: Icons.star_rounded,
                      iconColor: _kYellow,
                      spans: [
                        const TextSpan(
                          text: 'Best: ',
                          style: TextStyle(
                            color: _kTextBody,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text: '$bestStreak',
                          style: const TextStyle(
                            color: _kGreenDark,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const TextSpan(
                          text: ' days',
                          style: TextStyle(
                            color: _kTextBody,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _MetricLine(
                      icon: Icons.calendar_month_rounded,
                      iconColor: _kGreenDark,
                      maxLines: 2,
                      spans: [
                        TextSpan(
                          text: '$activeDays',
                          style: const TextStyle(
                            color: _kGreenDark,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const TextSpan(
                          text: ' active days this week',
                          style: TextStyle(
                            color: _kTextBody,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: 1,
              margin: const EdgeInsets.symmetric(vertical: 6),
              color: const Color(0xFFDCEBC8),
            ),
            const SizedBox(width: 9),
            const SizedBox(
              width: 72,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Keep going!',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _kGreenDark,
                    ),
                  ),
                  SizedBox(height: 9),
                  _HexBadge(
                    size: 46,
                    outerColor: Color(0xFFFFD04F),
                    innerColor: Color(0xFFF7B500),
                    insetColor: Color(0xFFFFE079),
                    child: Icon(
                      Icons.bolt_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    '+10 XP',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: _kGreenDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricLine extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final List<InlineSpan> spans;
  final int maxLines;

  const _MetricLine({
    required this.icon,
    required this.iconColor,
    required this.spans,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 7),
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

class _FireBadgeDecoration extends StatelessWidget {
  const _FireBadgeDecoration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 90,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          const Positioned(
            left: 5,
            top: 5,
            child: _Sparkle(size: 10, color: _kYellow),
          ),
          const Positioned(
            right: 8,
            top: 6,
            child: _Sparkle(size: 8.5, color: _kYellow),
          ),
          Positioned(
            top: 9,
            child: Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _kCardShadow,
                    blurRadius: 20,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Center(
                child: ShaderMask(
                  shaderCallback: (bounds) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFFFE066),
                        Color(0xFFFFA523),
                        Color(0xFFFF6A13),
                      ],
                    ).createShader(bounds);
                  },
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 2,
            bottom: 8,
            child: _LeafDecoration(flip: false),
          ),
          const Positioned(
            right: 2,
            bottom: 8,
            child: _LeafDecoration(flip: true),
          ),
        ],
      ),
    );
  }
}

class _LeafDecoration extends StatelessWidget {
  final bool flip;

  const _LeafDecoration({required this.flip});

  @override
  Widget build(BuildContext context) {
    final leaf = Container(
      width: 20,
      height: 12,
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
            left: 9,
            top: 2,
            child: Container(
              width: 3,
              height: 16,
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

class _WeeklyTrackerCard extends StatelessWidget {
  final ProgressSnapshot? snapshot;

  const _WeeklyTrackerCard({required this.snapshot});

  List<_WeekVisualState> _buildWeekStates() {
    if (snapshot == null || snapshot!.weekDays.length != 7) {
      return const [
        _WeekVisualState(label: 'Mon', complete: true),
        _WeekVisualState(label: 'Tue', complete: true),
        _WeekVisualState(label: 'Wed', complete: true),
        _WeekVisualState(label: 'Thu', complete: true),
        _WeekVisualState(label: 'Fri', complete: true),
        _WeekVisualState(label: 'Sat', today: true),
        _WeekVisualState(label: 'Sun'),
      ];
    }

    final days = snapshot!.weekDays;
    return List<_WeekVisualState>.generate(days.length, (index) {
      final day = days[index];
      final isToday = DateUtils.isSameDay(day.date, DateTime.now());
      return _WeekVisualState(
        label: _kWeekLabels[index],
        complete: !isToday && day.isActive,
        today: isToday,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final weekStates = _buildWeekStates();
    return _SurfaceCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      child: Column(
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This week',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _kTextPrimary,
                ),
              ),
              Spacer(),
              Text(
                'Great effort! Keep it up!',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: _kGreenDark,
                ),
              ),
              SizedBox(width: 4),
              _Sparkle(size: 10, color: _kYellow),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final state in weekStates) _WeekStatusDot(state: state),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekStatusDot extends StatelessWidget {
  final _WeekVisualState state;

  const _WeekStatusDot({required this.state});

  @override
  Widget build(BuildContext context) {
    Widget circle;
    if (state.today) {
      circle = Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: _kAmber, width: 2),
        ),
        child: Center(
          child: Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: _kYellow,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    } else if (state.complete) {
      circle = Container(
        width: 31,
        height: 31,
        decoration: const BoxDecoration(
          color: _kLime,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 20,
          color: Colors.white,
        ),
      );
    } else {
      circle = Container(
        width: 31,
        height: 31,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: _kInactiveStroke, width: 1.8),
        ),
      );
    }

    return SizedBox(
      width: 42,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          circle,
          const SizedBox(height: 7),
          Text(
            state.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: state.today ? _kAmber : _kTextBody,
            ),
          ),
          SizedBox(
            height: 14,
            child: state.today
                ? const Text(
                    'Today',
                    style: TextStyle(
                      fontSize: 11.5,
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

const List<String> _kWeekLabels = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

class _WeekVisualState {
  final String label;
  final bool complete;
  final bool today;

  const _WeekVisualState({
    required this.label,
    this.complete = false,
    this.today = false,
  });
}

class _LearningJourneyRoadmap extends StatelessWidget {
  const _LearningJourneyRoadmap();

  static const Size _designSize = Size(230, 338);
  static const List<_JourneyNodeData> _nodes = [
    _JourneyNodeData(
      center: Offset(82, 58),
      labelOrigin: Offset(2, 49),
      labelWidth: 60,
      labelAlign: TextAlign.right,
      state: _JourneyNodeState.complete,
      size: 40,
      day: 7,
      title: 'Review & Grow',
    ),
    _JourneyNodeData(
      center: Offset(158, 103),
      labelOrigin: Offset(178, 92),
      labelWidth: 50,
      labelAlign: TextAlign.left,
      state: _JourneyNodeState.complete,
      size: 40,
      day: 6,
      title: 'Real World\nPractice',
    ),
    _JourneyNodeData(
      center: Offset(72, 151),
      labelOrigin: Offset(0, 140),
      labelWidth: 60,
      labelAlign: TextAlign.right,
      state: _JourneyNodeState.complete,
      size: 40,
      day: 5,
      title: 'Express Ideas',
    ),
    _JourneyNodeData(
      center: Offset(158, 196),
      labelOrigin: Offset(181, 176),
      labelWidth: 49,
      labelAlign: TextAlign.left,
      state: _JourneyNodeState.today,
      size: 58,
      day: 4,
      title: 'Build Sentences',
    ),
    _JourneyNodeData(
      center: Offset(69, 239),
      labelOrigin: Offset(0, 228),
      labelWidth: 62,
      labelAlign: TextAlign.right,
      state: _JourneyNodeState.complete,
      size: 40,
      day: 3,
      title: 'Key Vocabulary',
    ),
    _JourneyNodeData(
      center: Offset(157, 283),
      labelOrigin: Offset(181, 271),
      labelWidth: 47,
      labelAlign: TextAlign.left,
      state: _JourneyNodeState.locked,
      size: 38,
      day: 2,
      title: 'Simple Phrases',
    ),
    _JourneyNodeData(
      center: Offset(76, 323),
      labelOrigin: Offset(6, 311),
      labelWidth: 56,
      labelAlign: TextAlign.right,
      state: _JourneyNodeState.complete,
      size: 40,
      day: 1,
      title: 'Get Started',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / _designSize.width;
        final height = _designSize.height * scale;
        final pathPoints = <Offset>[
          const Offset(148, 33),
          ..._nodes.map((node) => node.center),
          const Offset(108, 333),
        ];

        return SizedBox(
          height: height,
          child: ClipRect(
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: _designSize.width,
                height: _designSize.height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _JourneyPathPainter(points: pathPoints),
                      ),
                    ),
                    const Positioned(
                      left: 118,
                      top: 2,
                      child: _TreasureChestDecoration(),
                    ),
                    const Positioned(
                      left: 158,
                      top: 18,
                      child: _MilestoneCaption(),
                    ),
                    for (final node in _nodes) _buildNode(node),
                    const Positioned(
                      left: 91,
                      bottom: 1,
                      child: _GrassDecoration(),
                    ),
                    const Positioned(
                      left: 164,
                      bottom: 0,
                      child: _FlowerDecoration(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNode(_JourneyNodeData node) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: node.center.dx - node.size / 2,
          top: node.center.dy - node.size / 2,
          child: _JourneyNode(state: node.state, size: node.size),
        ),
        _JourneyLabel(node: node),
      ],
    );
  }
}

enum _JourneyNodeState { complete, today, locked }

class _JourneyNodeData {
  final Offset center;
  final Offset labelOrigin;
  final double labelWidth;
  final TextAlign labelAlign;
  final _JourneyNodeState state;
  final double size;
  final int day;
  final String title;

  const _JourneyNodeData({
    required this.center,
    required this.labelOrigin,
    required this.labelWidth,
    required this.labelAlign,
    required this.state,
    required this.size,
    required this.day,
    required this.title,
  });
}

class _JourneyNode extends StatelessWidget {
  final _JourneyNodeState state;
  final double size;

  const _JourneyNode({
    required this.state,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case _JourneyNodeState.complete:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _kLime,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(
                color: _kGreen.withValues(alpha: 0.18),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 24,
            color: Colors.white,
          ),
        );
      case _JourneyNodeState.today:
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size + 14,
              height: size + 14,
              decoration: BoxDecoration(
                color: _kYellow.withValues(alpha: 0.25),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFD44F), _kAmber],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: _kAmber.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.star_rounded,
                size: 32,
                color: Colors.white,
              ),
            ),
          ],
        );
      case _JourneyNodeState.locked:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: const Color(0xFFF3FBEA),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFD5E9B7), width: 3),
          ),
          child: const Icon(
            Icons.lock_rounded,
            size: 21,
            color: _kGreenDark,
          ),
        );
    }
  }
}

class _JourneyLabel extends StatelessWidget {
  final _JourneyNodeData node;

  const _JourneyLabel({
    required this.node,
  });

  @override
  Widget build(BuildContext context) {
    final isToday = node.state == _JourneyNodeState.today;
    final label = Column(
      crossAxisAlignment: node.labelAlign == TextAlign.right
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isToday)
          Container(
            margin: const EdgeInsets.only(bottom: 5),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE38A),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Today',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: _kAmber,
              ),
            ),
          ),
        Text(
          'Day ${node.day}',
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: _kGreenDark,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          node.title,
          textAlign: node.labelAlign,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: _kTextBody,
            height: 1.15,
          ),
        ),
      ],
    );

    return Positioned(
      left: node.labelOrigin.dx,
      top: node.labelOrigin.dy,
      width: node.labelWidth,
      child: label,
    );
  }
}

class _JourneyPathPainter extends CustomPainter {
  final List<Offset> points;

  const _JourneyPathPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final basePaint = Paint()
      ..color = const Color(0xFFCFE7A4)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final innerPaint = Paint()
      ..color = const Color(0xFFF1FAD6)
      ..strokeWidth = 5.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final shadowPaint = Paint()
      ..color = const Color(0x12000000)
      ..strokeWidth = 13
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var index = 0; index < points.length - 1; index++) {
      final start = points[index];
      final end = points[index + 1];
      final controlY = (start.dy + end.dy) / 2;
      final startPull = start.dx + (end.dx - start.dx) * 0.18;
      final endPull = end.dx - (end.dx - start.dx) * 0.18;
      path.cubicTo(
        startPull,
        controlY,
        endPull,
        controlY,
        end.dx,
        end.dy,
      );
    }

    canvas.drawPath(path, shadowPaint);
    canvas.drawPath(path, basePaint);
    canvas.drawPath(path, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _JourneyPathPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}

class _MilestoneCaption extends StatelessWidget {
  const _MilestoneCaption();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Great job!',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: _kGreenDark,
              ),
            ),
            SizedBox(width: 4),
            _Sparkle(size: 9, color: _kYellow),
          ],
        ),
        SizedBox(height: 3),
        Text(
          'Keep learning!',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _kTextBody,
          ),
        ),
      ],
    );
  }
}

class _TreasureChestDecoration extends StatelessWidget {
  const _TreasureChestDecoration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            left: 4,
            top: 9,
            child: _Sparkle(size: 7, color: _kYellow),
          ),
          const Positioned(
            right: 3,
            top: 4,
            child: _Sparkle(size: 7, color: _kYellow),
          ),
          Positioned(
            left: 6,
            right: 6,
            bottom: 4,
            child: Container(
              height: 25,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFF7C948), _kAmber],
                ),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0xFFD28C10), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: _kAmber.withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 8,
            right: 8,
            top: 8,
            child: Container(
              height: 17,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFDF79), Color(0xFFF3B71C)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD28C10), width: 2),
              ),
            ),
          ),
          Positioned(
            top: 8,
            bottom: 6,
            child: Container(
              width: 10,
              decoration: BoxDecoration(
                color: _kGreenDark,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Positioned(
            top: 17,
            child: Container(
              width: 18,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE69B),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFD28C10), width: 2),
              ),
              child: const Icon(
                Icons.circle,
                size: 6,
                color: _kGreenDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GrassDecoration extends StatelessWidget {
  const _GrassDecoration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54,
      height: 26,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0xFFE4F7B9),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const Positioned(left: 7, bottom: 4, child: _LeafBlade(height: 18)),
          const Positioned(left: 20, bottom: 5, child: _LeafBlade(height: 22)),
          const Positioned(left: 33, bottom: 3, child: _LeafBlade(height: 16)),
        ],
      ),
    );
  }
}

class _LeafBlade extends StatelessWidget {
  final double height;

  const _LeafBlade({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [_kGreenDark, _kGreenSoft],
        ),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _FlowerDecoration extends StatelessWidget {
  const _FlowerDecoration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: _kGreenDark,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            bottom: 6,
            child: Container(
              width: 16,
              height: 8,
              decoration: BoxDecoration(
                color: _kGreenSoft,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          for (final offset in const [
            Offset(0, -10),
            Offset(-8, -4),
            Offset(8, -4),
            Offset(-5, 4),
            Offset(5, 4),
          ])
            Positioned(
              left: 14 + offset.dx - 5,
              top: 12 + offset.dy - 5,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x16000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            top: 11,
            child: Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                color: _kYellow,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelStatsCard extends StatelessWidget {
  const _LevelStatsCard();

  @override
  Widget build(BuildContext context) {
    const double progress = 420 / 750;
    return _SurfaceCard(
      padding: const EdgeInsets.fromLTRB(13, 18, 13, 18),
      child: SizedBox(
        height: 234,
        child: Column(
          children: [
            const SizedBox(
              width: 78,
              height: 74,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 0,
                    top: 24,
                    child: _Sparkle(size: 9, color: _kGreen),
                  ),
                  Positioned(
                    right: 0,
                    top: 12,
                    child: _Sparkle(size: 9, color: _kGreenSoft),
                  ),
                  _HexBadge(
                    size: 68,
                    outerColor: Color(0xFF96DC78),
                    innerColor: Color(0xFF56B34B),
                    insetColor: Color(0xFF78CB67),
                    child: Text(
                      '3',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Level 3',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: _kGreenDark,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 9,
                child: Stack(
                  children: [
                    Container(color: _kTrack),
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF49C324), _kGreenDark],
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              '420 / 750 XP',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: _kTextBody,
              ),
            ),
            const Spacer(),
            const _LevelStatDivider(),
            const SizedBox(height: 13),
            const _LevelStatRow(
              icon: Icons.bolt_rounded,
              iconColor: _kYellow,
              value: '42 XP',
              subtitle: 'this week',
            ),
            const SizedBox(height: 13),
            const _LevelStatDivider(),
            const SizedBox(height: 13),
            const _LevelStatRow(
              icon: Icons.track_changes_rounded,
              iconColor: _kGreenDark,
              value: '2 lessons',
              subtitle: 'to next badge',
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelStatDivider extends StatelessWidget {
  const _LevelStatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      color: const Color(0xFFF0F0E8),
    );
  }
}

class _LevelStatRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String subtitle;

  const _LevelStatRow({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: iconColor),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: _kGreenDark,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _kTextBody,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HexBadge extends StatelessWidget {
  final double size;
  final Color outerColor;
  final Color innerColor;
  final Color insetColor;
  final Widget child;

  const _HexBadge({
    required this.size,
    required this.outerColor,
    required this.innerColor,
    required this.insetColor,
    required this.child,
  });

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
  final Color outerColor;
  final Color innerColor;
  final Color insetColor;

  const _HexBadgePainter({
    required this.outerColor,
    required this.innerColor,
    required this.insetColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outerPath = _hexagonPath(size, 0.48);
    final innerPath = _hexagonPath(size, 0.40);

    canvas.drawShadow(outerPath, _kCardShadow, 10, false);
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

class _ProgressBottomNavBar extends StatelessWidget {
  final double safeBottom;
  final VoidCallback onPlusTap;
  final ValueChanged<int> onTabSelected;

  const _ProgressBottomNavBar({
    required this.safeBottom,
    required this.onPlusTap,
    required this.onTabSelected,
  });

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
                border: Border.all(color: _kCardBorder),
                boxShadow: const [
                  BoxShadow(
                    color: _kCardShadow,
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

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.active,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = active ? _kGreenDark : _kTextBody;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: active ? 54 : 38,
            height: active ? 34 : 30,
            decoration: BoxDecoration(
              color: active ? const Color(0xFFF4FBEC) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: active ? 24 : 22, color: iconColor),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              color: iconColor,
            ),
          ),
          SizedBox(
            height: 6,
            child: active
                ? Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: _kLime,
                      shape: BoxShape.circle,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;

  const _SurfaceCard({
    required this.child,
    required this.padding,
    this.backgroundColor = _kCardBackground,
    this.borderColor = _kCardBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(_kCardRadius),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: _kCardShadow,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: padding,
      child: child,
    );
  }
}

class _Sparkle extends StatelessWidget {
  final double size;
  final Color color;

  const _Sparkle({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.auto_awesome_rounded,
      size: size,
      color: color,
    );
  }
}
