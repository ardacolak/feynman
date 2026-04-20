import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/profile_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/application/focus_session_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/focus_session_widgets.dart';
import 'package:ogrenme_ui_clone/features/feynman/presentation/screens/feynman_topic_prompt_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/review_session_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/study_room_progress_models.dart';
import 'package:ogrenme_ui_clone/features/progress/data/study_room_progress_store.dart';
import 'package:ogrenme_ui_clone/features/progress/application/study_room_resolver.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/study_room_scene.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/study_room_unlock_panel.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/sheets/create_sheet.dart';

class LivingStudyRoomProgressScreen extends StatefulWidget {
  final AnalyticsController? controller;
  final StudyRoomDemoExample? debugExample;

  const LivingStudyRoomProgressScreen({
    super.key,
    this.controller,
    this.debugExample,
  });

  @override
  State<LivingStudyRoomProgressScreen> createState() =>
      _LivingStudyRoomProgressScreenState();
}

class _LivingStudyRoomProgressScreenState
    extends State<LivingStudyRoomProgressScreen> {
  static const String _livePreviewId = 'live';
  static const bool _enableDeveloperPreviewControls = false;

  late final AnalyticsController _controller;
  late final bool _ownsController;
  final FocusSessionController _focusSessionController =
      FocusSessionController.instance;

  StudyRoomProgressSnapshot _roomSnapshot = StudyRoomProgressSnapshot.empty();
  bool _roomReady = false;
  late String _selectedPreviewId;

  @override
  void initState() {
    super.initState();
    _selectedPreviewId = widget.debugExample?.id ?? _livePreviewId;
    _controller = widget.controller ?? AnalyticsController();
    _ownsController = widget.controller == null;
    _controller.addListener(_refresh);
    _focusSessionController.addListener(_refresh);
    unawaited(_initialize());
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _focusSessionController.removeListener(_refresh);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _initialize() async {
    await _focusSessionController.ensureInitialized();
    if (!_controller.isLoaded && !_controller.isLoading) {
      await _controller.load();
    }
    final snapshot = await StudyRoomProgressStore.load();
    if (!mounted) return;
    setState(() {
      _roomSnapshot = snapshot;
      _roomReady = true;
    });
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _reloadRoomSnapshot() async {
    final snapshot = await StudyRoomProgressStore.load();
    if (!mounted) return;
    setState(() => _roomSnapshot = snapshot);
  }

  List<StudyRoomDemoExample> get _previewExamples => <StudyRoomDemoExample>[
        ...StudyRoomDemoExamples.all().where(
          (example) =>
              example.id == 'day0' ||
              example.id == 'day3' ||
              example.id == 'day5' ||
              example.id == 'day14',
        ),
        if (widget.debugExample != null &&
            !StudyRoomDemoExamples.all()
                .any((example) => example.id == widget.debugExample!.id))
          widget.debugExample!,
      ];

  StudyRoomDemoExample? get _activePreviewExample {
    if (_selectedPreviewId == _livePreviewId) return null;
    for (final example in _previewExamples) {
      if (example.id == _selectedPreviewId) return example;
    }
    return widget.debugExample;
  }

  bool get _isPreviewMode => _activePreviewExample != null;
  bool get _showPreviewStrip =>
      _enableDeveloperPreviewControls &&
      kDebugMode &&
      (widget.debugExample != null || _previewExamples.isNotEmpty);

  void _selectPreview(String previewId) {
    if (!mounted || _selectedPreviewId == previewId) return;
    setState(() => _selectedPreviewId = previewId);
  }

  VoidCallback _buildPreviewAwareAction(VoidCallback liveAction) {
    if (_isPreviewMode) {
      return () => _selectPreview(_livePreviewId);
    }
    return liveAction;
  }

  String _buildPreviewAwareActionLabel(String liveLabel) {
    return _isPreviewMode ? 'Switch to Live' : liveLabel;
  }

  Route<dynamic> _buildFadeRoute(Widget page) {
    return PageRouteBuilder(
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

  Future<void> _openLibrary() async {
    await Navigator.of(context).pushReplacement(
      _buildFadeRoute(const LibraryScreen()),
    );
  }

  Future<void> _openProfile() async {
    await Navigator.of(context).pushReplacement(
      _buildFadeRoute(const ProfileScreen()),
    );
  }

  Future<void> _openExplainFlow() async {
    if (_isPreviewMode) {
      _showSnack(
        'Preview mode is read-only. Switch to Live to use real progress.',
      );
      return;
    }
    await Navigator.of(context).push(
      _buildFadeRoute(const FeynmanTopicPromptScreen()),
    );
    await _reloadRoomSnapshot();
  }

  Future<void> _openReviewSession(StudyRoomResolvedState room) async {
    if (_isPreviewMode) {
      _showSnack(
          'Preview mode is read-only. Switch to Live to save review progress.');
      return;
    }

    final item = room.firstReviewItem;
    if (item == null) {
      _showSnack('No review is waiting right now.');
      return;
    }

    final outcome = await Navigator.of(context).push<ReviewSessionOutcome>(
      MaterialPageRoute<ReviewSessionOutcome>(
        builder: (_) => ReviewSessionScreen(item: item),
      ),
    );
    if (outcome == null) return;

    await _controller.completeReview(
      item.id,
      outcome.rating,
      durationSeconds: outcome.durationSeconds,
    );
    await StudyRoomProgressStore.recordMeaningfulAction(
      MeaningfulLearningAction.dueReviewCompleted,
    );
    await _reloadRoomSnapshot();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _liveStateLabel(StudyRoomLiveState state) {
    switch (state) {
      case StudyRoomLiveState.idle:
        return 'Idle';
      case StudyRoomLiveState.inProgress:
        return 'In progress';
      case StudyRoomLiveState.dueReview:
        return 'Due review';
      case StudyRoomLiveState.weakPoints:
        return 'Weak points';
      case StudyRoomLiveState.masteredRecently:
        return 'Mastered recently';
      case StudyRoomLiveState.comeback:
        return 'Comeback';
    }
  }

  String _contextHelperText(StudyRoomResolvedState room) {
    switch (room.liveState) {
      case StudyRoomLiveState.dueReview:
        return 'The tray is active right now. Completing one due review counts as meaningful room progress.';
      case StudyRoomLiveState.weakPoints:
        return 'The whiteboard is holding clarification markers until you fix at least one weak point.';
      case StudyRoomLiveState.inProgress:
        return 'The desk is carrying your current learning momentum. Finishing the session is what moves the room.';
      case StudyRoomLiveState.masteredRecently:
        return 'A permanent reward just lit up. Open the shelf or wall area to acknowledge what was earned.';
      case StudyRoomLiveState.comeback:
        return 'The room is gently ready again. One meaningful action is enough to restart the streak.';
      case StudyRoomLiveState.idle:
        return 'The room only changes after meaningful learning actions, not from opening the app alone.';
    }
  }

  String _previewLabel(StudyRoomDemoExample? preview) {
    if (preview == null) return 'Live room';
    return '${preview.label} preview';
  }

  StudyRoomUnlockItem? _latestUnlockedItem(StudyRoomResolvedState room) {
    for (final item in room.unlockItems.reversed) {
      if (item.isUnlocked) return item;
    }
    return null;
  }

  String _unlockedNowLine(StudyRoomResolvedState room) {
    final latest = _latestUnlockedItem(room);
    if (latest == null) {
      return 'Base room only';
    }
    return '${latest.title} visible now';
  }

  String _nextUnlockLine(StudyRoomResolvedState room) {
    final next = room.nextLockedItem;
    if (next == null) {
      return 'All V1 rewards collected';
    }
    return '${next.title} at Day ${next.dayRequired}';
  }

  String _unlockChangeDescription(StudyRoomUnlockItem item) {
    switch (item.primaryType) {
      case StudyRoomUnlockType.desk:
        return 'Adds the first study desk to the lower-left side of the room.';
      case StudyRoomUnlockType.reviewTray:
        return 'Adds the review tray and a small plant, making the room feel more lived in.';
      case StudyRoomUnlockType.bookshelfContent:
        return 'Fills the right-side cabinet with books and adds the first framed certificate.';
      case StudyRoomUnlockType.wallShelf:
        return 'Installs a wall shelf so later rewards can be displayed above the floor line.';
      case StudyRoomUnlockType.lampUpgrade:
        return 'Upgrades the standing lamp and makes the room lighting warmer.';
      case StudyRoomUnlockType.trophy:
        return 'Adds the trophy and mini mascot collectible to the wall display.';
      case StudyRoomUnlockType.roomShell:
      case StudyRoomUnlockType.mascot:
      case StudyRoomUnlockType.window:
      case StudyRoomUnlockType.blankWhiteboard:
      case StudyRoomUnlockType.basicLamp:
      case StudyRoomUnlockType.basicCabinetFrame:
      case StudyRoomUnlockType.smallPlant:
      case StudyRoomUnlockType.framedCertificate:
      case StudyRoomUnlockType.warmerLighting:
      case StudyRoomUnlockType.miniMascotCollectible:
        return 'This changes a permanent part of the room.';
    }
  }

  String _unlockPreviewBody(
      StudyRoomUnlockItem item, StudyRoomResolvedState room) {
    final next = room.nextLockedItem;
    final nextLine = next == null
        ? 'This completes the current V1 reward set.'
        : 'The next permanent unlock is ${next.title} at Day ${next.dayRequired}.';
    return '${_unlockChangeDescription(item)} $nextLine';
  }

  Future<void> _openPreviewSheet(StudyRoomDemoExample? preview) async {
    await _showActionSheet(
      title: _previewLabel(preview),
      body: preview == null
          ? 'This uses the real stored snapshot, real reviews, and the current learning session state.'
          : 'This is a read-only demo state so you can inspect how the room behaves at ${preview.label.toLowerCase()}.',
    );
  }

  Future<void> _showActionSheet({
    required String title,
    required String body,
    String? actionLabel,
    VoidCallback? onAction,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 54,
                    height: 6,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9DBE2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2A2E40),
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF677083),
                    height: 1.35,
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onAction();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF24365B),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        actionLabel,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _mascotMessage(StudyRoomResolvedState room) {
    switch (room.liveState) {
      case StudyRoomLiveState.dueReview:
        return 'The room is pointing you back to your review tray. Completing a due review counts as meaningful progress and keeps the streak real.';
      case StudyRoomLiveState.weakPoints:
        final topic = room.primaryWeakTopic?.topic;
        if (topic == null) {
          return 'The whiteboard is carrying unresolved notes. Fixing even one weak point is enough to create a meaningful room update.';
        }
        return '$topic still needs clarification. Fixing one weak point is a meaningful learning action and will count toward room progression.';
      case StudyRoomLiveState.inProgress:
        return 'Your desk is active because there is a live session in progress. Finishing that session is what counts, not just opening the app.';
      case StudyRoomLiveState.masteredRecently:
        final topic = room.primaryMasteredTopic?.topic;
        if (topic == null) {
          return 'A recent mastery left a subtle marker in the room. Check the shelf to see what just became permanent.';
        }
        return '$topic was mastered recently. The shelf is carrying a fresh reward marker until you acknowledge it.';
      case StudyRoomLiveState.comeback:
        return 'The room is welcoming you back. A new meaningful action is enough to restart momentum without fake progress from just opening the app.';
      case StudyRoomLiveState.idle:
        return 'The room is calm and ready. A teach-back explanation, completed review, fixed weak point, or finished session will move it forward.';
    }
  }

  Future<void> _handleZoneTap(
    StudyRoomZone zone,
    StudyRoomResolvedState room,
  ) async {
    switch (zone) {
      case StudyRoomZone.mascot:
        await _showActionSheet(
          title: 'Room guide',
          body: _mascotMessage(room),
          actionLabel: _buildPreviewAwareActionLabel(
            room.hasActiveLearningSession
                ? 'Open focus session'
                : 'Start learning',
          ),
          onAction: _buildPreviewAwareAction(() {
            if (room.hasActiveLearningSession) {
              showFocusSessionSheet(context, initialMinutes: 15);
            } else {
              unawaited(_openExplainFlow());
            }
          }),
        );
        return;
      case StudyRoomZone.desk:
        if (!room.showDesk) return;
        if (room.hasActiveLearningSession) {
          if (_isPreviewMode) {
            _showSnack(
                'Preview mode is read-only. Switch to Live to use the focus session.');
            return;
          }
          await showFocusSessionSheet(context, initialMinutes: 15);
          return;
        }
        await _showActionSheet(
          title: 'Desk',
          body: room.showDeskNotebook
              ? 'The desk is carrying an active notebook state because a learning session is already underway.'
              : 'This desk unlocks permanent room growth, but only after meaningful work. Starting a teach-back flow is the next logical step.',
          actionLabel: _buildPreviewAwareActionLabel(
            room.showDeskNotebook ? 'Open session' : 'Start explain flow',
          ),
          onAction: _buildPreviewAwareAction(() {
            if (room.showDeskNotebook) {
              showFocusSessionSheet(context, initialMinutes: 15);
            } else {
              unawaited(_openExplainFlow());
            }
          }),
        );
        return;
      case StudyRoomZone.reviewTray:
        if (!room.showReviewTray) return;
        if (room.dueReviewCount <= 0) {
          await _showActionSheet(
            title: 'Review tray',
            body:
                'The tray is unlocked, but there are no due reviews waiting right now.',
          );
          return;
        }
        await _showActionSheet(
          title: 'Review tray',
          body:
              '${room.dueReviewCount} due review${room.dueReviewCount == 1 ? '' : 's'} are sitting in the tray. Completing one counts as meaningful progress.',
          actionLabel: _buildPreviewAwareActionLabel('Start review'),
          onAction: _buildPreviewAwareAction(
            () => unawaited(_openReviewSession(room)),
          ),
        );
        return;
      case StudyRoomZone.whiteboard:
        if (room.showWhiteboardMarkers) {
          final topic = room.primaryWeakTopic?.topic;
          await _showActionSheet(
            title: 'Whiteboard',
            body: topic == null
                ? 'The board is holding unresolved notes. Fixing one weak point is enough to change the room state.'
                : 'The board is highlighting unresolved notes for $topic. Fixing one weak point counts as meaningful progress.',
            actionLabel: _buildPreviewAwareActionLabel('Open explain flow'),
            onAction: _buildPreviewAwareAction(
              () => unawaited(_openExplainFlow()),
            ),
          );
          return;
        }
        await _showActionSheet(
          title: 'Whiteboard',
          body:
              'The board is blank for now. It only becomes noisy when unresolved learning points are active.',
          actionLabel: _buildPreviewAwareActionLabel('Start explain flow'),
          onAction: _buildPreviewAwareAction(
            () => unawaited(_openExplainFlow()),
          ),
        );
        return;
      case StudyRoomZone.bookshelf:
        if (!_isPreviewMode && room.recentMasteredTopics.isNotEmpty) {
          await StudyRoomProgressStore.acknowledgeMasteredTopics(
            room.recentMasteredTopics.map((topic) => topic.topic),
          );
          await _reloadRoomSnapshot();
        }
        await _showActionSheet(
          title: 'Bookshelf',
          body: room.showBookshelfContent
              ? room.recentMasteredTopics.isNotEmpty
                  ? 'The cabinet is now preserving mastered topics and reward markers. Viewing it acknowledges the latest mastery.'
                  : 'This side cabinet is already holding permanent room unlocks from your earlier streak milestones.'
              : 'The basic cabinet frame is present from Day 0, but its content does not unlock until Day 5.',
        );
        return;
      case StudyRoomZone.wallTrophyArea:
        final body = StringBuffer()
          ..write(room.showWallShelf
              ? 'The wall shelf is unlocked. '
              : 'The wall area is still waiting for its Day 7 shelf. ')
          ..write(room.showTrophy
              ? 'Your Day 14 trophy display is visible.'
              : 'The trophy display arrives at Day 14.')
          ..write(room.showLampUpgrade
              ? ' The lamp upgrade is already warming the room.'
              : ' The lamp upgrade arrives at Day 10.');
        await _showActionSheet(
          title: 'Wall milestones',
          body: body.toString(),
        );
        return;
    }
  }

  Future<void> _handleUnlockCardTap(
    StudyRoomUnlockItem item,
    StudyRoomResolvedState room,
  ) async {
    if (!item.isUnlocked) {
      final remaining = item.dayRequired - room.bestStreakDays;
      await _showActionSheet(
        title: 'Unlocks at Day ${item.dayRequired}',
        body:
            '${item.title} is still locked. You are at permanent milestone Day ${room.bestStreakDays}. Only meaningful actions advance this system, not app opens. ${remaining > 0 ? 'You need $remaining more meaningful day${remaining == 1 ? '' : 's'}.' : ''}',
      );
      return;
    }
    await _showActionSheet(
      title: item.title,
      body: _unlockPreviewBody(item, room),
    );
  }

  Widget _buildPreviewStrip() {
    final options = <MapEntry<String, StudyRoomDemoExample?>>[
      const MapEntry<String, StudyRoomDemoExample?>(_livePreviewId, null),
      ..._previewExamples.map(
        (example) =>
            MapEntry<String, StudyRoomDemoExample?>(example.id, example),
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF6),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1E5D8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.visibility_outlined,
                size: 16,
                color: Color(0xFF8F6B42),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Preview room states',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF6F573C),
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    unawaited(_openPreviewSheet(_activePreviewExample)),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF8B5A23),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Info',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                ChoiceChip(
                  label: Text(option.value?.label ?? 'Live'),
                  selected: _selectedPreviewId == option.key,
                  showCheckmark: false,
                  side: const BorderSide(color: Color(0xFFF0DEC7)),
                  selectedColor: const Color(0xFFFFEED8),
                  backgroundColor: const Color(0xFFFFF8EE),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _selectedPreviewId == option.key
                        ? const Color(0xFF8B5A23)
                        : const Color(0xFF8A7A67),
                  ),
                  onSelected: (_) => _selectPreview(option.key),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final demo = _activePreviewExample;
    final room = StudyRoomResolver.resolve(
      snapshot: demo?.snapshot ?? _roomSnapshot,
      topics: demo?.topics ?? _controller.topics,
      reviewItems: demo?.reviewItems ?? _controller.reviewItems,
      hasActiveLearningSession:
          demo?.hasActiveLearningSession ?? _focusSessionController.hasSession,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFBF6EE),
      body: Stack(
        children: [
          const Positioned.fill(child: _WarmProgressBackdrop()),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 12, 16, 18 + mq.padding.bottom),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StudyRoomScene(
                        room: room,
                        onZoneTap: (zone) => _handleZoneTap(zone, room),
                      ),
                      const SizedBox(height: 22),
                      StudyRoomUnlockPanel(
                        items: room.unlockItems,
                        helperText: '',
                        chips: const <String>[],
                        onCardTap: (item) => _handleUnlockCardTap(item, room),
                      ),
                      const SizedBox(height: 10),
                      _RoomProgressContext(
                        unlockedNow: _unlockedNowLine(room),
                        nextUnlock: _nextUnlockLine(room),
                        stateLabel: _liveStateLabel(room.liveState),
                        helperText: _contextHelperText(room),
                      ),
                      const SizedBox(height: 12),
                      if (_showPreviewStrip) ...[
                        const SizedBox(height: 12),
                        _buildPreviewStrip(),
                      ],
                      if (!_roomReady && !_isPreviewMode) ...[
                        const SizedBox(height: 12),
                        const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ThemedBottomDockNav(
        safeBottom: mq.padding.bottom,
        introT: 1,
        initialIndex: 3,
        onPlusTap: () => showCreateSheet(context),
        onTabSelected: (index) {
          if (index == 0) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else if (index == 1) {
            unawaited(_openLibrary());
          } else if (index == 4) {
            unawaited(_openProfile());
          }
        },
      ),
    );
  }
}

class _ContextLine extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ContextLine({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0x0EFFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x15B78A54)),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 15,
            color: const Color(0xFF8F6B42),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.8,
                fontWeight: FontWeight.w700,
                color: Color(0xFF6E655A),
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomProgressContext extends StatelessWidget {
  final String unlockedNow;
  final String nextUnlock;
  final String stateLabel;
  final String helperText;

  const _RoomProgressContext({
    required this.unlockedNow,
    required this.nextUnlock,
    required this.stateLabel,
    required this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _ContextLine(
                  icon: Icons.check_circle_outline_rounded,
                  label: unlockedNow,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ContextLine(
                  icon: Icons.lock_clock_outlined,
                  label: nextUnlock,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ContextLine(
                  icon: Icons.bolt_outlined,
                  label: stateLabel,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              helperText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6C7385),
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WarmProgressBackdrop extends StatelessWidget {
  const _WarmProgressBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFBF5),
            Color(0xFFFBF6EE),
            Color(0xFFF7F0E7),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -20,
            child: _BackdropGlow(
              size: 190,
              color: Color(0x1AF8D8A4),
            ),
          ),
          Positioned(
            top: 220,
            left: -30,
            child: _BackdropGlow(
              size: 170,
              color: Color(0x12F0C794),
            ),
          ),
          Positioned(
            bottom: 180,
            right: -40,
            child: _BackdropGlow(
              size: 220,
              color: Color(0x15EBCFAD),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackdropGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _BackdropGlow({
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
