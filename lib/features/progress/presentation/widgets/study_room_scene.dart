import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app_illustrations.dart';
import 'package:ogrenme_ui_clone/app/widgets/animated_fire_icon.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/study_room_progress_models.dart';

class StudyRoomScene extends StatelessWidget {
  final StudyRoomResolvedState room;
  final ValueChanged<StudyRoomZone> onZoneTap;

  const StudyRoomScene({
    super.key,
    required this.room,
    required this.onZoneTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('studyRoomScene'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(38),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            spreadRadius: -4,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(38),
        child: AspectRatio(
          aspectRatio: 1024 / 1036,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final showBookshelfObject =
                  room.showBookshelfContent || room.showCertificate;
              final showLampObject = room.showLampUpgrade;
              final showDay1Cue = room.showDesk;
              final showDay3Cue = room.showReviewTray || room.showPlant;
              final showDay5Cue = showBookshelfObject;
              final showFirstDeskMoment =
                  room.showDesk && !showDay3Cue && !showDay5Cue;
              final mascotOverlayRect = Rect.fromLTWH(
                width * 0.338,
                height * 0.43,
                width * 0.324,
                height * 0.31,
              );

              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    ProgressIllustrations.studyRoomScene,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                  ),
                  if (showDay1Cue || showDay3Cue || showDay5Cue)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: _RoomEvolutionAtmosphere(
                          showDay1Cue: showDay1Cue,
                          showDay3Cue: showDay3Cue,
                          showDay5Cue: showDay5Cue,
                        ),
                      ),
                    ),
                  if (room.showWarmLighting)
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: Alignment(0.45, -0.08),
                              radius: 1.08,
                              colors: [
                                Color(0x33FFD589),
                                Color(0x10F2B866),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 14,
                    left: 18,
                    child: StudyRoomStreakPill(
                      streakDays: room.currentStreakDays,
                    ),
                  ),
                  if (room.showDesk)
                    Positioned(
                      left: width * 0.11,
                      bottom: height * 0.142,
                      width: width * 0.29,
                      height: height * 0.056,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                color: showFirstDeskMoment
                                    ? const Color(0x20000000)
                                    : const Color(0x16000000),
                                blurRadius: showFirstDeskMoment ? 22 : 18,
                                spreadRadius: showFirstDeskMoment ? 3 : 1,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  // Reference-led anchor positions keep the mascot centered and
                  // the upgrade objects quiet near the room edges.
                  if (showBookshelfObject)
                    Positioned(
                      right: width * 0.056,
                      bottom: height * 0.19,
                      width: width * 0.17,
                      height: height * 0.245,
                      child: _TapRegion(
                        onTap: () => onZoneTap(StudyRoomZone.bookshelf),
                        borderRadius: BorderRadius.circular(18),
                        child: _BookshelfFrame(
                          key: const Key('roomBookshelfObject'),
                          room: room,
                        ),
                      ),
                    ),
                  if (showLampObject)
                    Positioned(
                      right: width * 0.026,
                      bottom: height * 0.192,
                      width: width * 0.09,
                      height: height * 0.255,
                      child: IgnorePointer(
                        child: _StandingLamp(
                          key: const Key('roomLampObject'),
                          upgraded: room.showLampUpgrade,
                          welcoming: room.showComebackGlow,
                        ),
                      ),
                    ),
                  if (room.showWallShelf)
                    Positioned(
                      right: width * 0.078,
                      top: height * 0.327,
                      width: width * 0.175,
                      height: height * 0.11,
                      child: _TapRegion(
                        onTap: () => onZoneTap(StudyRoomZone.wallTrophyArea),
                        borderRadius: BorderRadius.circular(18),
                        child: _WallShelf(room: room),
                      ),
                    )
                  else
                    Positioned(
                      right: width * 0.078,
                      top: height * 0.302,
                      width: width * 0.18,
                      height: height * 0.16,
                      child: _TapRegion(
                        onTap: () => onZoneTap(StudyRoomZone.wallTrophyArea),
                        borderRadius: BorderRadius.circular(18),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  Positioned(
                    left: width * 0.438,
                    top: height * 0.166,
                    width: width * 0.326,
                    height: height * 0.163,
                    child: _TapRegion(
                      onTap: () => onZoneTap(StudyRoomZone.whiteboard),
                      borderRadius: BorderRadius.circular(18),
                      child: _WhiteboardOverlay(room: room),
                    ),
                  ),
                  if (room.showDesk)
                    Positioned(
                      left: width * 0.118,
                      bottom: height * 0.152,
                      width: width * 0.245,
                      height: height * 0.145,
                      child: _TapRegion(
                        onTap: () => onZoneTap(StudyRoomZone.desk),
                        borderRadius: BorderRadius.circular(18),
                        child: _DeskObject(
                          room: room,
                          emphasized: showFirstDeskMoment,
                        ),
                      ),
                    ),
                  if (room.showPlant)
                    Positioned(
                      left: width * 0.102,
                      bottom: height * 0.188,
                      width: width * 0.062,
                      height: height * 0.086,
                      child: IgnorePointer(
                        child: _PlantObject(
                          accent: room.liveState == StudyRoomLiveState.comeback,
                        ),
                      ),
                    ),
                  if (room.showReviewTray)
                    Positioned(
                      left: width * 0.24,
                      bottom: height * 0.226,
                      width: width * 0.078,
                      height: height * 0.048,
                      child: _TapRegion(
                        onTap: () => onZoneTap(StudyRoomZone.reviewTray),
                        borderRadius: BorderRadius.circular(18),
                        child: _ReviewTrayObject(room: room),
                      ),
                    ),
                  Positioned(
                    left: width * 0.39,
                    bottom: height * 0.188,
                    width: width * 0.23,
                    height: height * 0.045,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x28000000),
                              blurRadius: 24,
                              spreadRadius: 3,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fromRect(
                    rect: mascotOverlayRect,
                    child: IgnorePointer(
                      child: _MascotPresenceOverlay(
                        sceneWidth: width,
                        sceneHeight: height,
                        cropRect: mascotOverlayRect,
                      ),
                    ),
                  ),
                  Positioned(
                    left: width * 0.37,
                    bottom: height * 0.2,
                    width: width * 0.22,
                    height: height * 0.2,
                    child: _TapRegion(
                      onTap: () => onZoneTap(StudyRoomZone.mascot),
                      borderRadius: BorderRadius.circular(36),
                      child: room.showComebackGlow
                          ? const IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0x33FFD47A),
                                      blurRadius: 28,
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.expand(),
                    ),
                  ),
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0x28FFFFFF),
                          width: 1.2,
                        ),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x06FFFFFF),
                            Color(0x00000000),
                            Color(0x140F0500),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class StudyRoomStreakPill extends StatelessWidget {
  final int streakDays;

  const StudyRoomStreakPill({
    super.key,
    required this.streakDays,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('progressStreakPill'),
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5E9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: const Color(0xFFF5DFC2),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1E8D6132),
            blurRadius: 18,
            spreadRadius: -6,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 25,
            height: 25,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFC85B),
                  Color(0xFFFF8A2E),
                ],
              ),
            ),
            child: Center(
              child: AnimatedFireIcon(
                size: 18,
                fallback: const Icon(
                  Icons.local_fire_department_rounded,
                  size: 17,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Streak: Day $streakDays',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF183E71),
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _TapRegion extends StatelessWidget {
  final VoidCallback onTap;
  final BorderRadius borderRadius;
  final Widget child;

  const _TapRegion({
    required this.onTap,
    required this.borderRadius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        splashColor: const Color(0x12D28F46),
        highlightColor: Colors.transparent,
        child: child,
      ),
    );
  }
}

class _StandingLamp extends StatelessWidget {
  final bool upgraded;
  final bool welcoming;

  const _StandingLamp({
    super.key,
    required this.upgraded,
    required this.welcoming,
  });

  @override
  Widget build(BuildContext context) {
    final glowColor = welcoming
        ? const Color(0x38FFD37C)
        : upgraded
            ? const Color(0x26FFD188)
            : const Color(0x12E9CDA8);
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(
          top: upgraded ? 4 : 8,
          child: Container(
            width: upgraded ? 48 : 40,
            height: upgraded ? 62 : 52,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  glowColor,
                  glowColor.withOpacity(0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 4,
          child: Container(
            width: upgraded ? 24 : 20,
            height: upgraded ? 15 : 13,
            decoration: BoxDecoration(
              color:
                  upgraded ? const Color(0xFF8A6644) : const Color(0xFF7B746F),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        Positioned(
          top: 16,
          child: Container(
            width: 4,
            height: upgraded ? 72 : 64,
            decoration: BoxDecoration(
              color: const Color(0xFF897A71),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Positioned(
          bottom: 8,
          child: Container(
            width: upgraded ? 28 : 24,
            height: upgraded ? 8 : 7,
            decoration: BoxDecoration(
              color:
                  upgraded ? const Color(0xFFB18957) : const Color(0xFF867A71),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ],
    );
  }
}

class _RoomEvolutionAtmosphere extends StatelessWidget {
  final bool showDay1Cue;
  final bool showDay3Cue;
  final bool showDay5Cue;

  const _RoomEvolutionAtmosphere({
    required this.showDay1Cue,
    required this.showDay3Cue,
    required this.showDay5Cue,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (showDay1Cue)
          const DecoratedBox(
            key: Key('roomDay1Atmosphere'),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.34, 0.46),
                radius: 0.62,
                colors: [
                  Color(0x12D7B382),
                  Color(0x06C89C68),
                  Colors.transparent,
                ],
                stops: [0, 0.52, 1],
              ),
            ),
          ),
        if (showDay3Cue)
          const DecoratedBox(
            key: Key('roomDay3Atmosphere'),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.28, 0.38),
                radius: 0.7,
                colors: [
                  Color(0x18F0D6AE),
                  Color(0x09E2C38F),
                  Colors.transparent,
                ],
                stops: [0, 0.54, 1],
              ),
            ),
          ),
        if (showDay5Cue)
          const DecoratedBox(
            key: Key('roomDay5Atmosphere'),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [
                  Color(0x14EFD0A3),
                  Color(0x07E2BD8A),
                  Colors.transparent,
                ],
                stops: [0, 0.24, 1],
              ),
            ),
          ),
      ],
    );
  }
}

class _BookshelfFrame extends StatelessWidget {
  final StudyRoomResolvedState room;

  const _BookshelfFrame({
    super.key,
    required this.room,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFB78657),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          const BoxShadow(
            color: Color(0x0E000000),
            blurRadius: 8,
            offset: Offset(0, 5),
          ),
          if (room.showCertificate)
            const BoxShadow(
              color: Color(0x10E4BF84),
              blurRadius: 14,
              spreadRadius: -2,
              offset: Offset(-2, 2),
            ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(7, 9, 7, 9),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5E8D8),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          if (room.showBookshelfContent)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x0EFFF8ED),
                      Color(0x00000000),
                    ],
                  ),
                ),
              ),
            ),
          const Positioned(
            left: 6,
            right: 6,
            bottom: 8,
            child: _ShelfBaseLine(),
          ),
          if (room.showBookshelfContent) ...[
            const Positioned(
              left: 8,
              bottom: 12,
              child: _BookBlock(
                height: 34,
                width: 8,
                color: Color(0xFF6D7CAB),
              ),
            ),
            const Positioned(
              left: 18,
              bottom: 12,
              child: _BookBlock(
                height: 27,
                width: 8,
                color: Color(0xFFB28D68),
              ),
            ),
            const Positioned(
              left: 28,
              bottom: 12,
              child: _BookBlock(
                height: 30,
                width: 8,
                color: Color(0xFFD6C2A7),
              ),
            ),
            const Positioned(
              left: 39,
              bottom: 12,
              child: _LeaningBook(
                height: 31,
                width: 8,
                color: Color(0xFF8F86A8),
                angle: -0.14,
              ),
            ),
            const Positioned(
              left: 51,
              bottom: 13,
              child: _NotebookStack(),
            ),
          ],
          if (room.showCertificate)
            Positioned(
              right: 8,
              bottom: 12,
              child: Container(
                width: 30,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFAEE),
                  borderRadius: BorderRadius.circular(6),
                  border:
                      Border.all(color: const Color(0xFFE2C68F), width: 1.5),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: const Color(0xFFF1DFC3),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 7,
                      right: 7,
                      bottom: 8,
                      child: _CertificateLines(),
                    ),
                    const Center(
                      child: Icon(
                        Icons.workspace_premium_rounded,
                        size: 13,
                        color: Color(0xFFE1A93B),
                      ),
                    ),
                    if (room.showRewardMarker)
                      const Positioned(
                        right: -2,
                        top: -4,
                        child: _SparkleBadge(),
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

class _MascotPresenceOverlay extends StatelessWidget {
  final double sceneWidth;
  final double sceneHeight;
  final Rect cropRect;

  const _MascotPresenceOverlay({
    required this.sceneWidth,
    required this.sceneHeight,
    required this.cropRect,
  });

  @override
  Widget build(BuildContext context) {
    final alignment = Alignment(
      ((cropRect.left + (cropRect.width / 2)) / sceneWidth) * 2 - 1,
      ((cropRect.top + (cropRect.height / 2)) / sceneHeight) * 2 - 1,
    );

    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) {
        return const RadialGradient(
          center: Alignment(0, -0.04),
          radius: 0.9,
          colors: [
            Colors.white,
            Colors.white,
            Color(0xD9FFFFFF),
            Colors.transparent,
          ],
          stops: [0, 0.56, 0.82, 1],
        ).createShader(rect);
      },
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              left: -cropRect.left,
              top: -cropRect.top,
              width: sceneWidth,
              height: sceneHeight,
              child: Transform.scale(
                scale: 1.1,
                alignment: alignment,
                child: Image.asset(
                  ProgressIllustrations.studyRoomScene,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WallShelf extends StatelessWidget {
  final StudyRoomResolvedState room;

  const _WallShelf({
    required this.room,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 6,
          right: 6,
          bottom: 18,
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: const Color(0xFFB88656),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        if (room.showTrophy)
          const Positioned(
            left: 10,
            bottom: 22,
            child: Icon(
              Icons.emoji_events_rounded,
              size: 24,
              color: Color(0xFFC9902A),
            ),
          ),
        if (room.showMiniMascot)
          Positioned(
            right: 12,
            bottom: 22,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: const Color(0xFFF7E5CE),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFE5C8A6)),
              ),
              child: const Center(
                child: Icon(
                  Icons.pets_rounded,
                  size: 11,
                  color: Color(0xFFB97E4E),
                ),
              ),
            ),
          ),
        if (room.showRewardMarker)
          const Positioned(
            top: 6,
            right: 6,
            child: _SparkleBadge(),
          ),
      ],
    );
  }
}

class _DeskObject extends StatelessWidget {
  final StudyRoomResolvedState room;
  final bool emphasized;

  const _DeskObject({
    required this.room,
    required this.emphasized,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 10,
          right: 8,
          bottom: -1,
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              color: emphasized
                  ? const Color(0x1D000000)
                  : const Color(0x18000000),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Positioned(
          left: 4,
          right: 4,
          top: 12,
          child: Container(
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFFD4A16E),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: emphasized
                      ? const Color(0x18000000)
                      : const Color(0x12000000),
                  blurRadius: emphasized ? 6 : 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 8,
          right: 12,
          top: 14,
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              color: emphasized
                  ? const Color(0x66F6D3A8)
                  : const Color(0x4DF0C694),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Positioned(
          left: 12,
          top: 26,
          child: Container(
            width: 6,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFB88557),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Positioned(
          left: 48,
          top: 26,
          child: Container(
            width: 6,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFB17C4E),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Positioned(
          right: 10,
          top: 26,
          child: Container(
            width: 28,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFC8945E),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                  width: 13,
                  height: 3,
                  decoration: BoxDecoration(
                    color: const Color(0xFF9F6E40),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Container(
                  width: 13,
                  height: 3,
                  decoration: BoxDecoration(
                    color: const Color(0xFF9F6E40),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (room.showDeskNotebook)
          Positioned(
            left: 18,
            top: 4,
            child: Transform.rotate(
              angle: -0.08,
              child: Container(
                width: 40,
                height: 22,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7EB),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE5D4BF)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _notebookLine(0.62),
                    const SizedBox(height: 3),
                    _notebookLine(0.45),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _notebookLine(double widthFactor) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 2,
        decoration: BoxDecoration(
          color: const Color(0xFFD8C1A3),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _ReviewTrayObject extends StatelessWidget {
  final StudyRoomResolvedState room;

  const _ReviewTrayObject({
    required this.room,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 4,
          right: 4,
          bottom: -1,
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0x13000000),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: room.showReviewBadge
                  ? const Color(0xFFE6C19A)
                  : const Color(0xFFE9DACC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD4B89B)),
              boxShadow: room.showReviewBadge
                  ? const [
                      BoxShadow(
                        color: Color(0x1FE9A65F),
                        blurRadius: 10,
                      ),
                    ]
                  : const [
                      BoxShadow(
                        color: Color(0x0C000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
            ),
          ),
        ),
        Positioned(
          left: 3,
          top: 3,
          child: Transform.rotate(
            angle: -0.12,
            child: Container(
              width: 16,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E7),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFE3D2BF)),
              ),
            ),
          ),
        ),
        Positioned(
          left: 11,
          top: 5,
          child: Transform.rotate(
            angle: 0.06,
            child: Container(
              width: 15,
              height: 9,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBF3),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: const Color(0xFFE7D8C5)),
              ),
            ),
          ),
        ),
        if (room.showReviewBadge)
          Positioned(
            right: -4,
            top: -10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF39F51),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${room.dueReviewCount}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PlantObject extends StatelessWidget {
  final bool accent;

  const _PlantObject({
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(
          bottom: 0,
          child: Container(
            width: 20,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0x12000000),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Positioned(
          bottom: 2,
          child: Container(
            width: 20,
            height: 13,
            decoration: BoxDecoration(
              color: const Color(0xFFB97C46),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        for (final leaf in <Alignment>[
          Alignment.topCenter,
          const Alignment(-0.6, 0.1),
          const Alignment(0.6, 0.1),
        ])
          Align(
            alignment: leaf,
            child: Transform.rotate(
              angle: leaf.x * 0.3,
              child: Container(
                width: 7,
                height: accent ? 19 : 16,
                decoration: BoxDecoration(
                  color: accent
                      ? const Color(0xFF5E9556)
                      : const Color(0xFF6E9C58),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _WhiteboardOverlay extends StatelessWidget {
  final StudyRoomResolvedState room;

  const _WhiteboardOverlay({
    required this.room,
  });

  @override
  Widget build(BuildContext context) {
    if (!room.showWhiteboardMarkers) {
      return const SizedBox.expand();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 20, 26, 24),
      child: Stack(
        children: [
          Positioned(
            left: 8,
            top: 4,
            child: Transform.rotate(
              angle: -0.08,
              child: const _StickyNote(
                color: Color(0xFFFFF0C7),
                child: Icon(
                  Icons.push_pin_rounded,
                  color: Color(0xFFB5842C),
                  size: 12,
                ),
              ),
            ),
          ),
          Positioned(
            left: 36,
            top: 19,
            child: Transform.rotate(
              angle: 0.06,
              child: const _StickyNote(
                color: Color(0xFFFFE0D6),
                child: Icon(
                  Icons.priority_high_rounded,
                  color: Color(0xFFD06B54),
                  size: 12,
                ),
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 8,
            child: Container(
              width: 28,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0x22D06B54),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyNote extends StatelessWidget {
  final Color color;
  final Widget child;

  const _StickyNote({
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
}

class _BookBlock extends StatelessWidget {
  final double height;
  final double width;
  final Color color;

  const _BookBlock({
    required this.height,
    required this.width,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
  }
}

class _LeaningBook extends StatelessWidget {
  final double height;
  final double width;
  final Color color;
  final double angle;

  const _LeaningBook({
    required this.height,
    required this.width,
    required this.color,
    required this.angle,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      alignment: Alignment.bottomCenter,
      child: _BookBlock(
        height: height,
        width: width,
        color: color,
      ),
    );
  }
}

class _NotebookStack extends StatelessWidget {
  const _NotebookStack();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 12,
          height: 9,
          decoration: BoxDecoration(
            color: const Color(0xFFEBDCCB),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Positioned(
          left: 2,
          top: 2,
          child: Container(
            width: 12,
            height: 9,
            decoration: BoxDecoration(
              color: const Color(0xFFD1B895),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ],
    );
  }
}

class _ShelfBaseLine extends StatelessWidget {
  const _ShelfBaseLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      decoration: BoxDecoration(
        color: const Color(0x8C8E643F),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _CertificateLines extends StatelessWidget {
  const _CertificateLines();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 2,
          decoration: BoxDecoration(
            color: const Color(0xFFE6D3B1),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(height: 3),
        Container(
          height: 2,
          width: 9,
          decoration: BoxDecoration(
            color: const Color(0xFFEDDCC0),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ],
    );
  }
}

class _SparkleBadge extends StatelessWidget {
  const _SparkleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 13,
      height: 13,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1C7),
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24F4C75E),
            blurRadius: 8,
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.auto_awesome_rounded,
          size: 8,
          color: Color(0xFFE1A33E),
        ),
      ),
    );
  }
}
