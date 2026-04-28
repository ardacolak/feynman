import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_illustrations.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/progress_room_model.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/living_study_room_hotspot.dart';

class LivingStudyRoomScene extends StatefulWidget {
  final ProgressRoomModel model;
  final ValueChanged<ProgressRoomZone> onZoneTap;

  const LivingStudyRoomScene({
    super.key,
    required this.model,
    required this.onZoneTap,
  });

  @override
  State<LivingStudyRoomScene> createState() => _LivingStudyRoomSceneState();
}

class _LivingStudyRoomSceneState extends State<LivingStudyRoomScene>
    with SingleTickerProviderStateMixin {
  bool get _disableLoopingAnimations {
    final bindingName = WidgetsBinding.instance.runtimeType.toString();
    return bindingName.contains('TestWidgetsFlutterBinding');
  }

  late final AnimationController _idleController;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 8400),
      value: 0.18,
    );
    if (!_disableLoopingAnimations) {
      _idleController.repeat();
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  double _wave(
    double turn,
    double amplitude, {
    double speed = 1,
  }) {
    return math.sin((_idleController.value * speed + turn) * math.pi * 2) *
        amplitude;
  }

  Widget _motionLayer({
    required Widget child,
    Offset offset = Offset.zero,
    double rotation = 0,
    double scale = 1,
    Alignment alignment = Alignment.center,
  }) {
    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: rotation,
        alignment: alignment,
        child: Transform.scale(
          scale: scale,
          alignment: alignment,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 1.0,
        child: AnimatedBuilder(
          animation: _idleController,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;
                final model = widget.model;
                final isDueReview =
                    model.taskState == ProgressRoomTaskState.dueReview;
                final isWeakPoints =
                    model.taskState == ProgressRoomTaskState.weakPoints;
                final isInProgress =
                    model.taskState == ProgressRoomTaskState.inProgress;
                final streakActive =
                    model.mood == ProgressRoomMood.streakActive;
                final masteredRecently =
                    model.mood == ProgressRoomMood.masteredRecently;
                final comeback = model.mood == ProgressRoomMood.comeback;
                final idleLamp = model.taskState == ProgressRoomTaskState.idle;

                final leftGlowOffset = Offset(
                  _wave(0.14, width * 0.008, speed: 0.34),
                  _wave(0.42, height * 0.012, speed: 0.46),
                );
                final rightGlowOffset = Offset(
                  _wave(0.62, width * 0.01, speed: 0.29),
                  _wave(0.21, height * 0.015, speed: 0.37),
                );
                final wallOffset = Offset(
                  _wave(0.11, width * 0.003, speed: 0.42),
                  _wave(0.36, height * 0.004, speed: 0.5),
                );
                final shelfOffset = Offset(
                  _wave(0.55, width * 0.003, speed: 0.52),
                  _wave(0.08, height * 0.007, speed: 0.58),
                );
                final boardOffset = Offset(
                  _wave(0.19, width * 0.002, speed: 0.63),
                  _wave(0.47, height * 0.006, speed: 0.54),
                );
                final lampOffset = Offset(
                  _wave(0.73, width * 0.002, speed: 0.56),
                  _wave(0.17, height * 0.008, speed: 0.7),
                );
                final deskOffset = Offset(
                  _wave(0.32, width * 0.004, speed: 0.34),
                  _wave(0.64, height * 0.004, speed: 0.48),
                );
                final trayOffset = Offset(
                  _wave(0.88, width * 0.004, speed: 0.61),
                  _wave(0.27, height * 0.006, speed: 0.57),
                );
                final mascotOffset = Offset(
                  _wave(0.44, width * 0.004, speed: 0.52),
                  _wave(0.91, height * 0.016, speed: 0.74),
                );

                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(34),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFFFFFBF5),
                        masteredRecently
                            ? const Color(0xFFF9F4FF)
                            : const Color(0xFFF8F3EC),
                        const Color(0xFFF3ECE6),
                      ],
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 28,
                        spreadRadius: -6,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(34),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  masteredRecently
                                      ? const Color(0xFFF9F0FF)
                                      : const Color(0xFFF9F1E6),
                                  const Color(0xFFF8F5F0),
                                  const Color(0xFFF3EDE8),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: -width * .08,
                          top: height * .28,
                          child: _motionLayer(
                            offset: leftGlowOffset,
                            scale: 1 + _wave(0.25, 0.04, speed: 0.41),
                            child: _GlowBubble(
                              size: width * .42,
                              color: comeback
                                  ? const Color(0x29F6C66A)
                                  : const Color(0x21F5D39D),
                            ),
                          ),
                        ),
                        Positioned(
                          right: -width * .14,
                          top: -height * .08,
                          child: _motionLayer(
                            offset: rightGlowOffset,
                            scale: 1 + _wave(0.68, 0.05, speed: 0.32),
                            child: _GlowBubble(
                              size: width * .48,
                              color: streakActive
                                  ? const Color(0x30FFD07A)
                                  : const Color(0x18DCCBFF),
                            ),
                          ),
                        ),
                        Positioned(
                          left: width * .09,
                          top: height * .12,
                          right: width * .08,
                          height: height * .36,
                          child: _motionLayer(
                            offset: wallOffset,
                            rotation: _wave(0.22, 0.004, speed: 0.24),
                            child: _BackWall(
                              warm: streakActive || comeback,
                            ),
                          ),
                        ),
                        Positioned(
                          left: width * .08,
                          top: height * .11,
                          width: width * .23,
                          height: height * .17,
                          child: _motionLayer(
                            offset: Offset(
                              _wave(0.13, width * 0.002, speed: 0.48),
                              _wave(0.47, height * 0.005, speed: 0.52),
                            ),
                            rotation: _wave(0.7, 0.007, speed: 0.37),
                            child: _zone(
                              zone: ProgressRoomZone.wall,
                              labelAlignment: Alignment.topLeft,
                              onTap: () =>
                                  widget.onZoneTap(ProgressRoomZone.wall),
                              child: _WallFrames(
                                streakActive: streakActive,
                                masteredRecently: masteredRecently,
                                hasMastery: model.masteredTopicsCount > 0,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: width * .07,
                          top: height * .16,
                          width: width * .22,
                          height: height * .34,
                          child: _motionLayer(
                            offset: shelfOffset,
                            rotation: _wave(0.81, 0.006, speed: 0.44),
                            child: _zone(
                              zone: ProgressRoomZone.bookshelf,
                              labelAlignment: Alignment.topRight,
                              onTap: () =>
                                  widget.onZoneTap(ProgressRoomZone.bookshelf),
                              child: _Bookshelf(
                                masteredCount: model.masteredTopicsCount,
                                highlighted: masteredRecently,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: width * .18,
                          top: height * .14,
                          width: width * .28,
                          height: height * .22,
                          child: _motionLayer(
                            offset: boardOffset,
                            rotation: _wave(0.03, 0.009, speed: 0.61),
                            child: _zone(
                              zone: ProgressRoomZone.whiteboard,
                              labelAlignment: Alignment.topCenter,
                              onTap: () =>
                                  widget.onZoneTap(ProgressRoomZone.whiteboard),
                              child: _Whiteboard(
                                isInProgress: isInProgress,
                                isWeakPoints: isWeakPoints,
                                isDueReview: isDueReview,
                                comeback: comeback,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: width * .53,
                          top: height * .11,
                          width: width * .18,
                          height: height * .22,
                          child: _motionLayer(
                            offset: lampOffset,
                            rotation: _wave(0.58, 0.008, speed: 0.66),
                            scale: 1 + _wave(0.34, 0.03, speed: 0.72),
                            alignment: Alignment.topCenter,
                            child: _zone(
                              zone: ProgressRoomZone.lamp,
                              labelAlignment: Alignment.topCenter,
                              onTap: () =>
                                  widget.onZoneTap(ProgressRoomZone.lamp),
                              child: _Lamp(
                                streakActive: streakActive,
                                dueReview: isDueReview,
                                comeback: comeback,
                                idle: idleLamp,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: width * .15,
                          right: width * .12,
                          bottom: height * .12,
                          height: height * .2,
                          child: _motionLayer(
                            offset: deskOffset,
                            rotation: _wave(0.4, 0.004, speed: 0.29),
                            child: _zone(
                              zone: ProgressRoomZone.desk,
                              labelAlignment: Alignment.bottomCenter,
                              onTap: () =>
                                  widget.onZoneTap(ProgressRoomZone.desk),
                              child: _Desk(
                                inProgress: isInProgress,
                                weakPoints: isWeakPoints,
                                dueReview: isDueReview,
                                idle: idleLamp,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: width * .18,
                          bottom: height * .19,
                          width: width * .16,
                          height: height * .12,
                          child: _motionLayer(
                            offset: trayOffset,
                            rotation: _wave(0.16, 0.01, speed: 0.51),
                            child: _zone(
                              zone: ProgressRoomZone.reviewTray,
                              labelAlignment: Alignment.bottomRight,
                              onTap: () =>
                                  widget.onZoneTap(ProgressRoomZone.reviewTray),
                              child: _ReviewTray(
                                dueReviewCount: model.dueReviewCount,
                                highlighted: isDueReview,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: width * .05,
                          bottom: height * .11,
                          width: width * .38,
                          height: height * .46,
                          child: _motionLayer(
                            offset: mascotOffset,
                            rotation: _wave(0.67, 0.018, speed: 0.57),
                            scale: 1 + _wave(0.24, 0.025, speed: 0.63),
                            alignment: Alignment.bottomCenter,
                            child: _zone(
                              zone: ProgressRoomZone.mascot,
                              labelAlignment: Alignment.bottomLeft,
                              onTap: () =>
                                  widget.onZoneTap(ProgressRoomZone.mascot),
                              child: _Mascot(
                                state: model.taskState,
                                mood: model.mood,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _zone({
    required ProgressRoomZone zone,
    required Alignment labelAlignment,
    required VoidCallback onTap,
    required Widget child,
  }) {
    final hotspot = widget.model.hotspotFor(zone);
    return LivingStudyRoomHotspot(
      highlighted: hotspot != null,
      primary: hotspot?.isPrimary ?? false,
      label: hotspot?.label,
      labelAlignment: labelAlignment,
      onTap: onTap,
      child: child,
    );
  }
}

class _GlowBubble extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowBubble({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withOpacity(0),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackWall extends StatelessWidget {
  final bool warm;

  const _BackWall({
    required this.warm,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: warm ? const Color(0xFFF7EFE2) : const Color(0xFFF7F0EA),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          const Spacer(),
          Container(
            height: 10,
            color: const Color(0xFFE3D7C7),
          ),
        ],
      ),
    );
  }
}

class _WallFrames extends StatelessWidget {
  final bool streakActive;
  final bool masteredRecently;
  final bool hasMastery;

  const _WallFrames({
    required this.streakActive,
    required this.masteredRecently,
    required this.hasMastery,
  });

  @override
  Widget build(BuildContext context) {
    final accent =
        masteredRecently ? const Color(0xFFB994E8) : const Color(0xFFC9A96E);
    return Stack(
      children: [
        Row(
          children: [
            Expanded(
              child: _FrameBlock(
                fill: streakActive
                    ? const Color(0xFFFBE6B5)
                    : const Color(0xFFF2E6D9),
                accent: accent,
                heightFactor: .82,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _FrameBlock(
                fill: masteredRecently
                    ? const Color(0xFFF1E4FF)
                    : const Color(0xFFEEE4D8),
                accent: accent,
                heightFactor: .68,
              ),
            ),
          ],
        ),
        if (streakActive)
          const Positioned(
            left: 8,
            bottom: 0,
            child: Row(
              children: [
                _RoutineMark(),
                SizedBox(width: 6),
                _RoutineMark(),
                SizedBox(width: 6),
                _RoutineMark(),
              ],
            ),
          ),
        if (masteredRecently)
          Positioned(
            right: 6,
            top: 2,
            child: Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                color: Color(0xFFF5EAFE),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x22B994E8),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Icon(
                Icons.push_pin_rounded,
                size: 10,
                color: Color(0xFF9465C9),
              ),
            ),
          ),
        if (hasMastery)
          Positioned(
            right: 10,
            bottom: 6,
            child: Container(
              width: 34,
              height: 24,
              decoration: BoxDecoration(
                color: masteredRecently
                    ? const Color(0xFFF7EEFF)
                    : const Color(0xFFFFFBF1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: masteredRecently
                      ? const Color(0xFFC9ACE8)
                      : const Color(0xFFE0C089),
                  width: 1.4,
                ),
              ),
              child: Icon(
                masteredRecently
                    ? Icons.workspace_premium_rounded
                    : Icons.description_rounded,
                size: 14,
                color: masteredRecently
                    ? const Color(0xFF9465C9)
                    : const Color(0xFFB7892E),
              ),
            ),
          ),
      ],
    );
  }
}

class _RoutineMark extends StatelessWidget {
  const _RoutineMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: Color(0xFFE1B04C),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _FrameBlock extends StatelessWidget {
  final Color fill;
  final Color accent;
  final double heightFactor;

  const _FrameBlock({
    required this.fill,
    required this.accent,
    required this.heightFactor,
  });

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: heightFactor,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withOpacity(0.6), width: 1.4),
        ),
      ),
    );
  }
}

class _Bookshelf extends StatelessWidget {
  final int masteredCount;
  final bool highlighted;

  const _Bookshelf({
    required this.masteredCount,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    final totalBooks = math.min(math.max(masteredCount, 0) + 1, 5);
    final hasMastery = masteredCount > 0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 96 || constraints.maxWidth < 72;
        final shelfCount = compact ? 1 : 2;
        final horizontalPadding = compact ? 8.0 : 10.0;
        final verticalPadding = compact ? 8.0 : 12.0;
        final spacing = compact ? 6.0 : 10.0;
        final shelfThickness = compact ? 5.0 : 6.0;
        final availableHeight = constraints.maxHeight -
            (verticalPadding * 2) -
            ((shelfCount - 1) * spacing);
        final sectionHeight = math.max(availableHeight / shelfCount, 22.0);
        final bookHeight = math.max(sectionHeight - shelfThickness - 7, 16.0);

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFD9B998),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 10,
                offset: Offset(0, 6),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              for (var shelf = 0; shelf < shelfCount; shelf++) ...[
                if (shelf > 0) SizedBox(height: spacing),
                Container(
                  height: shelfThickness,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB58560),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 7),
                SizedBox(
                  height: bookHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0;
                          i < math.max(totalBooks - shelf, 1);
                          i++) ...[
                        Expanded(
                          child: _ShelfBook(
                            color: i == 0 && highlighted
                                ? const Color(0xFFB28AE8)
                                : _bookColors[(i + shelf) % _bookColors.length],
                            highlighted: i == 0 && highlighted,
                            hasBadge: hasMastery && i == 0 && shelf == 0,
                            marginRight:
                                i == math.max(totalBooks - shelf, 1) - 1
                                    ? 0
                                    : 4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static const List<Color> _bookColors = [
    Color(0xFF5E7CE2),
    Color(0xFF9D6AD0),
    Color(0xFFCF8B2E),
    Color(0xFF4E8A72),
    Color(0xFFD77B6A),
  ];
}

class _ShelfBook extends StatelessWidget {
  final Color color;
  final bool highlighted;
  final bool hasBadge;
  final double marginRight;

  const _ShelfBook({
    required this.color,
    required this.highlighted,
    required this.hasBadge,
    required this.marginRight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(right: marginRight),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(8),
        ),
        boxShadow: highlighted
            ? const [
                BoxShadow(
                  color: Color(0x33B28AE8),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          if (hasBadge)
            Positioned(
              right: 3,
              top: 4,
              child: Container(
                width: 4,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8E3A0),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          if (highlighted)
            Positioned(
              left: 3,
              right: 3,
              bottom: 5,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.34),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Whiteboard extends StatelessWidget {
  final bool isInProgress;
  final bool isWeakPoints;
  final bool isDueReview;
  final bool comeback;

  const _Whiteboard({
    required this.isInProgress,
    required this.isWeakPoints,
    required this.isDueReview,
    required this.comeback,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isWeakPoints
        ? const Color(0xFFDD7C67)
        : isInProgress
            ? const Color(0xFF7B86DA)
            : isDueReview
                ? const Color(0xFFB88B29)
                : const Color(0xFFD5C2A6);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxHeight < 84 || constraints.maxWidth < 104;
        final padding = compact ? 8.0 : 12.0;
        final topBarWidth = compact ? 30.0 : 54.0;
        final iconSize = compact ? 14.0 : 18.0;

        return Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: const Color(0xFFFDFBF4),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5D9C4), width: 1.4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: topBarWidth,
                height: compact ? 4 : 6,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              SizedBox(height: compact ? 6 : 10),
              if (compact) ...[
                _boardLine(widthFactor: isWeakPoints ? .86 : .78),
                _boardLine(widthFactor: isInProgress ? .66 : .58),
                if (isWeakPoints || isDueReview)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: compact ? 24 : 36,
                      height: compact ? 14 : 22,
                      decoration: BoxDecoration(
                        color: isWeakPoints
                            ? const Color(0xFFFFE8DE)
                            : const Color(0xFFFFF1D7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ] else if (isWeakPoints) ...[
                _boardLine(widthFactor: .92),
                _boardLine(widthFactor: .76),
                _boardLine(widthFactor: .58),
                const SizedBox(height: 2),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 36,
                    height: 22,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE8DE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.priority_high_rounded,
                        color: Color(0xFFCB7259),
                        size: 14,
                      ),
                    ),
                  ),
                ),
              ] else if (isInProgress) ...[
                _boardLine(widthFactor: .88),
                _boardLine(widthFactor: .72),
                _boardLine(widthFactor: .54),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(child: _chipBox(color: const Color(0xFFE8EEFF))),
                    const SizedBox(width: 6),
                    Expanded(child: _chipBox(color: const Color(0xFFF7EEE0))),
                  ],
                ),
              ] else if (isDueReview) ...[
                _boardLine(widthFactor: .82),
                _boardLine(widthFactor: .82),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 54,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1D7),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.history_edu_rounded,
                        color: Color(0xFFB68323),
                        size: 15,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                _boardLine(widthFactor: .84),
                _boardLine(widthFactor: .62),
                _boardLine(widthFactor: .48),
              ],
              const Spacer(),
              if (isWeakPoints)
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: compact ? 22 : 32,
                    height: compact ? 22 : 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE9E3),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Icon(
                      Icons.priority_high_rounded,
                      color: const Color(0xFFCD6952),
                      size: iconSize,
                    ),
                  ),
                )
              else if (isInProgress || isDueReview || comeback)
                Align(
                  alignment: Alignment.centerRight,
                  child: Icon(
                    comeback ? Icons.wb_sunny_outlined : Icons.timeline_rounded,
                    size: iconSize,
                    color: accent,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _boardLine({required double widthFactor}) {
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        child: Container(
          height: 4,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFE2D8C9),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }

  Widget _chipBox({required Color color}) {
    return Container(
      height: 18,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class _Lamp extends StatelessWidget {
  final bool streakActive;
  final bool dueReview;
  final bool comeback;
  final bool idle;

  const _Lamp({
    required this.streakActive,
    required this.dueReview,
    required this.comeback,
    required this.idle,
  });

  @override
  Widget build(BuildContext context) {
    final glow = comeback
        ? const Color(0x44F2C15C)
        : streakActive
            ? const Color(0x36F4C85F)
            : const Color(0x20B9C6FF);
    final lampHeight = dueReview ? 96.0 : 88.0;
    return FittedBox(
      fit: BoxFit.contain,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 70,
        height: lampHeight,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: 0,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      glow,
                      glow.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              child: Container(
                width: 44,
                height: 18,
                decoration: BoxDecoration(
                  color: const Color(0xFF4E5060),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Positioned(
              top: 24,
              child: Container(
                width: 10,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF65697A),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Positioned(
              top: 64,
              child: Container(
                width: 54,
                height: 12,
                decoration: BoxDecoration(
                  color: dueReview
                      ? const Color(0xFFE7BE74)
                      : const Color(0xFF4E5060),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Positioned(
              top: 70,
              child: Container(
                width: dueReview
                    ? 68
                    : idle
                        ? 44
                        : 54,
                height: dueReview ? 26 : 18,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      (dueReview || comeback || streakActive)
                          ? const Color(0x36F4C86A)
                          : const Color(0x18E6D9B8),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Desk extends StatelessWidget {
  final bool inProgress;
  final bool weakPoints;
  final bool dueReview;
  final bool idle;

  const _Desk({
    required this.inProgress,
    required this.weakPoints,
    required this.dueReview,
    required this.idle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFD8B18E),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 12,
            child: Container(
              width: inProgress
                  ? 72
                  : weakPoints
                      ? 54
                      : idle
                          ? 36
                          : 42,
              height: inProgress ? 44 : 40,
              decoration: BoxDecoration(
                color: inProgress
                    ? const Color(0xFFFFF5E7)
                    : weakPoints
                        ? const Color(0xFFF8E7DD)
                        : const Color(0xFFF5E5D4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2D1BE)),
              ),
              child: inProgress
                  ? const Column(
                      children: [
                        SizedBox(height: 10),
                        _NotebookLine(widthFactor: .7),
                        SizedBox(height: 6),
                        _NotebookLine(widthFactor: .52),
                      ],
                    )
                  : weakPoints
                      ? const Column(
                          children: [
                            SizedBox(height: 10),
                            _NotebookLine(widthFactor: .62),
                            SizedBox(height: 6),
                            _NotebookLine(widthFactor: .4),
                          ],
                        )
                      : null,
            ),
          ),
          if (weakPoints) ...[
            Positioned(
              left: 44,
              top: 10,
              child: Transform.rotate(
                angle: -.14,
                child: Container(
                  width: 34,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE7DE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.edit_rounded,
                      color: Color(0xFFCE765A),
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              top: 32,
              child: Transform.rotate(
                angle: .08,
                child: Container(
                  width: 28,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEFE7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
          if (inProgress)
            Positioned(
              left: 92,
              top: 16,
              child: Container(
                width: 34,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EEFF),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          if (dueReview)
            Positioned(
              left: 96,
              top: 16,
              child: Container(
                width: 30,
                height: 18,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0D7),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          if (idle)
            Positioned(
              left: 12,
              top: 14,
              child: Container(
                width: 28,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4EADF),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              width: idle ? 28 : 34,
              height: idle ? 28 : 34,
              decoration: const BoxDecoration(
                color: Color(0xFFF9E7AB),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x22F0D37D),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotebookLine extends StatelessWidget {
  final double widthFactor;

  const _NotebookLine({
    required this.widthFactor,
  });

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFFDCC8AE),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _ReviewTray extends StatelessWidget {
  final int dueReviewCount;
  final bool highlighted;

  const _ReviewTray({
    required this.dueReviewCount,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFE8D4BF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              highlighted ? const Color(0xFFE7B16A) : const Color(0xFFD2B699),
          width: highlighted ? 1.8 : 1.0,
        ),
        boxShadow: highlighted
            ? const [
                BoxShadow(
                  color: Color(0x20E7B16A),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (highlighted)
            Positioned(
              left: 6,
              top: -6,
              child: Transform.rotate(
                angle: -.08,
                child: Container(
                  width: 34,
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E4),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: const Color(0xFFE8D3B4)),
                  ),
                ),
              ),
            ),
          for (var i = 0; i < math.min(dueReviewCount, 4); i++)
            Positioned(
              left: i * 6,
              top: i * 2,
              child: Container(
                width: highlighted ? 42 : 40,
                height: highlighted ? 26 : 24,
                decoration: BoxDecoration(
                  color: highlighted && i == 0
                      ? const Color(0xFFFFF6E7)
                      : const Color(0xFFF6EBDD),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE3D2BE)),
                ),
              ),
            ),
          if (dueReviewCount > 0)
            Positioned(
              right: -2,
              top: -8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: highlighted
                      ? const Color(0xFFF4A856)
                      : const Color(0xFFE0C8AA),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$dueReviewCount',
                  style: TextStyle(
                    color: highlighted
                        ? const Color(0xFF4C2C07)
                        : const Color(0xFF6B5841),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          if (dueReviewCount <= 0)
            Center(
              child: Icon(
                Icons.done_all_rounded,
                size: 18,
                color: const Color(0xFF8F8D86).withOpacity(0.8),
              ),
            ),
        ],
      ),
    );
  }
}

class _Mascot extends StatelessWidget {
  final ProgressRoomTaskState state;
  final ProgressRoomMood mood;

  const _Mascot({
    required this.state,
    required this.mood,
  });

  @override
  Widget build(BuildContext context) {
    final glowColor = mood == ProgressRoomMood.masteredRecently
        ? const Color(0x28B595EA)
        : mood == ProgressRoomMood.comeback
            ? const Color(0x26F4C46A)
            : state == ProgressRoomTaskState.idle
                ? const Color(0x16F0C575)
                : const Color(0x1EC1B7FF);
    final rotation = state == ProgressRoomTaskState.dueReview
        ? .06
        : state == ProgressRoomTaskState.weakPoints
            ? -.05
            : state == ProgressRoomTaskState.inProgress
                ? -.02
                : mood == ProgressRoomMood.comeback
                    ? -.01
                    : state == ProgressRoomTaskState.idle
                        ? .02
                        : 0.0;
    final offset = state == ProgressRoomTaskState.dueReview
        ? const Offset(10, 6)
        : state == ProgressRoomTaskState.weakPoints
            ? const Offset(-6, 4)
            : state == ProgressRoomTaskState.inProgress
                ? const Offset(6, 10)
                : mood == ProgressRoomMood.comeback
                    ? const Offset(0, -4)
                    : state == ProgressRoomTaskState.idle
                        ? const Offset(-2, -2)
                        : Offset.zero;
    final scale = mood == ProgressRoomMood.masteredRecently
        ? 1.02
        : mood == ProgressRoomMood.comeback
            ? 1.01
            : 1.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: glowColor,
            blurRadius: 26,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Transform.translate(
        offset: offset,
        child: Transform.scale(
          scale: scale,
          child: Transform.rotate(
            angle: rotation,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Image.asset(
                ProgressIllustrations.roomCompanionMascot,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
