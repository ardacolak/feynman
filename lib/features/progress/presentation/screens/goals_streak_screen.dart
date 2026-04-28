import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/widgets/animated_fire_icon.dart';
import 'package:ogrenme_ui_clone/features/progress/application/focus_session_controller.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/badges.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/focus_session_widgets.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/streak_visuals.dart';

class GoalsStreakScreen extends StatefulWidget {
  const GoalsStreakScreen({super.key});

  @override
  State<GoalsStreakScreen> createState() => _GoalsStreakScreenState();
}

class _GoalsStreakScreenState extends State<GoalsStreakScreen> {
  final FocusSessionController _focusSessionController =
      FocusSessionController.instance;
  ProgressSnapshot? _snapshot;
  bool _loading = true;
  bool _savingGoals = false;
  bool _updatingReminder = false;
  bool _hadFocusSession = false;

  int _dailyGoalDraft = 20;
  int _weeklyGoalDraft = 5;

  @override
  void initState() {
    super.initState();
    _hadFocusSession = _focusSessionController.hasSession;
    _focusSessionController.addListener(_handleFocusSessionChanged);
    _loadProgress();
  }

  @override
  void dispose() {
    _focusSessionController.removeListener(_handleFocusSessionChanged);
    super.dispose();
  }

  void _handleFocusSessionChanged() {
    final hasSession = _focusSessionController.hasSession;
    if (_hadFocusSession && !hasSession) {
      unawaited(_loadProgress());
    }
    _hadFocusSession = hasSession;
  }

  Future<void> _loadProgress() async {
    final snapshot = await ProgressTracker.load();
    if (!mounted) return;

    setState(() {
      _snapshot = snapshot;
      _dailyGoalDraft = snapshot.dailyGoalMinutes;
      _weeklyGoalDraft = snapshot.weeklyGoalDays;
      _loading = false;
    });
  }

  Future<void> _saveGoals() async {
    if (_savingGoals) return;

    setState(() => _savingGoals = true);
    final snapshot = await ProgressTracker.updateGoals(
      dailyGoalMinutes: _dailyGoalDraft,
      weeklyGoalDays: _weeklyGoalDraft,
    );

    if (!mounted) return;
    setState(() {
      _snapshot = snapshot;
      _savingGoals = false;
    });
  }

  Future<void> _quickAddMinutes(int minutes) async {
    final snapshot = await ProgressTracker.addStudyMinutes(
      minutes,
      source: 'quick_add',
    );

    if (!mounted) return;
    setState(() => _snapshot = snapshot);
  }

  Future<void> _openQuickAddSheet() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        const options = [5, 10, 15];
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 54,
                    height: 6,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4D8DF),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.l10n.quickAddMinutes,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final value in options)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(value),
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: const Color(0xFFF6F1FF),
                              foregroundColor: const Color(0xFF2A2C36),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              '+$value',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null) return;
    await _quickAddMinutes(selected);
  }

  Future<void> _openFocusTimerSheet() async {
    final snapshot = _snapshot;
    if (snapshot == null) return;

    final initialMinutes = math.max(
      1,
      snapshot.remainingMinutesToday > 0
          ? snapshot.remainingMinutesToday
          : snapshot.dailyGoalMinutes,
    );

    await showFocusSessionSheet(
      context,
      initialMinutes: initialMinutes,
    );
    if (!mounted) return;
    await _loadProgress();
  }

  Future<void> _toggleReminder(bool enabled) async {
    final snapshot = _snapshot;
    if (snapshot == null || _updatingReminder) return;

    setState(() => _updatingReminder = true);

    final updated = await ProgressTracker.updateReminder(
      enabled: enabled,
      time: snapshot.reminderTime,
    );

    if (!mounted) return;
    setState(() {
      _snapshot = updated;
      _updatingReminder = false;
    });
  }

  Future<void> _pickReminderTime() async {
    final snapshot = _snapshot;
    if (snapshot == null || !snapshot.reminderEnabled || _updatingReminder) {
      return;
    }

    final selected = await showTimePicker(
      context: context,
      initialTime: snapshot.reminderTime,
    );

    if (selected == null) return;

    setState(() => _updatingReminder = true);
    final updated = await ProgressTracker.updateReminder(
      enabled: true,
      time: selected,
    );

    if (!mounted) return;
    setState(() {
      _snapshot = updated;
      _updatingReminder = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;

    return Scaffold(
      key: const Key('goalsStreakScreen'),
      backgroundColor: const Color(0xFFF4F2EC),
      appBar: AppBar(
        title: Text(context.l10n.goalsAndStreak),
        backgroundColor: const Color(0xFFF4F2EC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: _loading || snapshot == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProgress,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
                children: [
                  _StreakHeroCard(snapshot: snapshot),
                  const SizedBox(height: 12),
                  _todayProgressCard(snapshot),
                  const SizedBox(height: 12),
                  _weeklyProgressCard(snapshot),
                  const SizedBox(height: 12),
                  _goalSettingsCard(snapshot),
                  const SizedBox(height: 12),
                  _badgesCard(snapshot),
                  const SizedBox(height: 12),
                  _reminderCard(snapshot),
                ],
              ),
            ),
    );
  }

  Widget _todayProgressCard(ProgressSnapshot snapshot) {
    return _SectionCard(
      title: context.l10n.todaySection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.todayMinutesGoal(
              snapshot.todayMinutes,
              snapshot.dailyGoalMinutes,
            ),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF232735),
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: snapshot.todayProgressValue,
              minHeight: 12,
              backgroundColor: const Color(0xFFF2E5CB),
              valueColor: const AlwaysStoppedAnimation<Color>(
                StreakPalette.orange,
              ),
            ),
          ),
          const SizedBox(height: 10),
          StreakMessageText(snapshot: snapshot),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  key: const Key('startStudySessionButton'),
                  onPressed: _openFocusTimerSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF26231D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(context.l10n.startStudySession),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  key: const Key('addMinutesButton'),
                  onPressed: _openQuickAddSheet,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF5F503C),
                    side: const BorderSide(color: Color(0xFFE2CC9B)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(context.l10n.addMinutes),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weeklyProgressCard(ProgressSnapshot snapshot) {
    final weeklyProgress = snapshot.weeklyGoalDays <= 0
        ? 0.0
        : (snapshot.activeDaysThisWeek / snapshot.weeklyGoalDays)
            .clamp(0, 1)
            .toDouble();
    final remainingDays =
        (snapshot.weeklyGoalDays - snapshot.activeDaysThisWeek).clamp(0, 7);

    return _SectionCard(
      title: context.l10n.weeklyGoal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _GoalStatChip(
                  label: context.l10n.activeDays,
                  value: '${snapshot.activeDaysThisWeek}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GoalStatChip(
                  label: context.l10n.weeklyTarget,
                  value: '${snapshot.weeklyGoalDays} gün',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: weeklyProgress,
              minHeight: 12,
              backgroundColor: const Color(0xFFF2E5CB),
              valueColor: const AlwaysStoppedAnimation<Color>(
                StreakPalette.orange,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            remainingDays == 0
                ? context.l10n.weeklyGoalCompletedMessage
                : context.l10n.weeklyGoalRemainingDaysMessage(remainingDays),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6F6656),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalSettingsCard(ProgressSnapshot snapshot) {
    final hasChanges = _dailyGoalDraft != snapshot.dailyGoalMinutes ||
        _weeklyGoalDraft != snapshot.weeklyGoalDays;

    return _SectionCard(
      title: context.l10n.goalSettings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.dailyGoal,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$_dailyGoalDraft dk',
                style: const TextStyle(
                  color: Color(0xFF5B6171),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Slider(
            key: const Key('dailyGoalSlider'),
            value: _dailyGoalDraft.toDouble(),
            min: 5,
            max: 120,
            divisions: 23,
            activeColor: StreakPalette.orange,
            onChanged: (value) {
              final snapped = ((value / 5).round() * 5).clamp(5, 120);
              setState(() => _dailyGoalDraft = snapped);
            },
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.weeklyGoalSetting,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                onPressed: _weeklyGoalDraft > 1
                    ? () => setState(() => _weeklyGoalDraft--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              Text(
                '$_weeklyGoalDraft gün',
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              IconButton(
                onPressed: _weeklyGoalDraft < 7
                    ? () => setState(() => _weeklyGoalDraft++)
                    : null,
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const Key('saveGoalsButton'),
              onPressed: _savingGoals || !hasChanges ? null : _saveGoals,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26231D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _savingGoals
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(context.l10n.saveGoals),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badgesCard(ProgressSnapshot snapshot) {
    final unlockedCount =
        snapshot.badges.where((badge) => badge.unlocked).length;
    final nextBadge = _nextBadgeToUnlock(snapshot.badges);

    return _SectionCard(
      title: context.l10n.badges,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _BadgeCollectionPill(
                  icon: Icons.auto_awesome_rounded,
                  accentColor: const Color(0xFFFFB648),
                  label: '$unlockedCount/${snapshot.badges.length}',
                  caption: context.l10n.badgeUnlocked,
                ),
              ),
              if (nextBadge != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _BadgeCollectionPill(
                    icon: nextBadge.definition.icon,
                    accentColor: nextBadge.definition.color,
                    label:
                        '${nextBadge.currentValue}/${nextBadge.definition.target}',
                    caption: _badgeTitle(context, nextBadge.definition.id),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 520 ? 3 : 2;
              const spacing = 10.0;
              final tileWidth =
                  (constraints.maxWidth - (spacing * (columns - 1))) / columns;
              final tileHeight = columns == 3 ? 152.0 : 168.0;

              return GridView.builder(
                key: const Key('badgesGrid'),
                itemCount: snapshot.badges.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                  childAspectRatio: tileWidth / tileHeight,
                ),
                itemBuilder: (context, index) {
                  final badge = snapshot.badges[index];
                  return _BadgeTile(progress: badge);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _reminderCard(ProgressSnapshot snapshot) {
    final timeLabel = snapshot.reminderTime.format(context);

    return _SectionCard(
      title: context.l10n.reminder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.reminder,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              Switch(
                key: const Key('streakReminderSwitch'),
                value: snapshot.reminderEnabled,
                onChanged: _updatingReminder ? null : _toggleReminder,
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('streakReminderTimeButton'),
              onPressed: snapshot.reminderEnabled ? _pickReminderTime : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF5F503C),
                side: const BorderSide(color: Color(0xFFE2CC9B)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.access_time_rounded),
              label: Text(context.l10n.reminderTime(timeLabel)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.keepYourStreakAlive,
            style: const TextStyle(
              color: Color(0xFF6F6656),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakHeroCard extends StatelessWidget {
  final ProgressSnapshot snapshot;

  const _StreakHeroCard({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('streakHeroCard'),
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFCF5), Color(0xFFFFF0D6)],
        ),
        border: Border.all(color: const Color(0xFFF4D7A9)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -16,
            top: -10,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.28),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -24,
            bottom: 38,
            child: Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0x22FFD77A),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            children: [
              const StreakFlameArt(size: 136),
              const SizedBox(height: 2),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: snapshot.currentStreak),
                duration: const Duration(milliseconds: 520),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return Text(
                    '$value',
                    style: const TextStyle(
                      fontSize: 86,
                      height: 0.9,
                      fontWeight: FontWeight.w900,
                      color: StreakPalette.orange,
                    ),
                  );
                },
              ),
              Text(
                context.l10n.dayStreak,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: StreakPalette.orangeDark,
                ),
              ),
              const SizedBox(height: 20),
              StreakWeekRow(snapshot: snapshot),
              const SizedBox(height: 18),
              StreakMessageText(
                snapshot: snapshot,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _GoalStatChip(
                      label: context.l10n.bestStreak,
                      value: '${snapshot.bestStreak} gün',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GoalStatChip(
                      label: context.l10n.todaySection,
                      value: context.l10n.todayMinutesGoal(
                        snapshot.todayMinutes,
                        snapshot.dailyGoalMinutes,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEEE2C8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x110C1422),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2D281F),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _GoalStatChip extends StatelessWidget {
  final String label;
  final String value;

  const _GoalStatChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0D9AC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF8A7A60),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D281F),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeCollectionPill extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String label;
  final String caption;

  const _BadgeCollectionPill({
    required this.icon,
    required this.accentColor,
    required this.label,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.16)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _shiftColor(accentColor, lightnessDelta: 0.18),
                  accentColor,
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: _buildFireAwareBadgeIcon(
                icon: icon,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF241B11),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7C6855),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final BadgeProgress progress;

  const _BadgeTile({required this.progress});

  @override
  Widget build(BuildContext context) {
    final unlocked = progress.unlocked;
    final baseColor = progress.definition.color;
    final progressValue = (progress.currentValue / progress.definition.target)
        .clamp(0, 1)
        .toDouble();
    final statusText = unlocked
        ? _badgeRule(context, progress.definition.id)
        : _badgeUnlockHint(context, progress);

    return Container(
      key: Key('badgeTile_${progress.definition.id}'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: unlocked
              ? [
                  _shiftColor(baseColor, lightnessDelta: 0.31),
                  Colors.white,
                ]
              : [
                  const Color(0xFFF9FAFD),
                  _shiftColor(
                    baseColor,
                    lightnessDelta: 0.42,
                    saturationDelta: -0.16,
                  ).withOpacity(0.28),
                ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: unlocked
              ? baseColor.withOpacity(0.22)
              : baseColor.withOpacity(0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: unlocked
                ? baseColor.withOpacity(0.14)
                : const Color(0x120C1422),
            blurRadius: unlocked ? 18 : 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -16,
            right: -8,
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: baseColor.withOpacity(unlocked ? 0.12 : 0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -24,
            left: -14,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: baseColor.withOpacity(unlocked ? 0.08 : 0.04),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: unlocked
                            ? [
                                _shiftColor(baseColor, lightnessDelta: 0.14),
                                baseColor,
                              ]
                            : [
                                Colors.white,
                                _shiftColor(
                                  baseColor,
                                  lightnessDelta: 0.36,
                                  saturationDelta: -0.12,
                                ),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: baseColor.withOpacity(unlocked ? 0.22 : 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: _buildFireAwareBadgeIcon(
                        icon: progress.definition.icon,
                        color: unlocked
                            ? Colors.white
                            : baseColor.withOpacity(0.72),
                        size: 18,
                        opacity: unlocked ? 1 : 0.72,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topRight,
                        child: _BadgeStateChip(
                          unlocked: unlocked,
                          accentColor: baseColor,
                          label: unlocked
                              ? context.l10n.badgeUnlocked
                              : '${progress.currentValue}/${progress.definition.target}',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _badgeTitle(context, progress.definition.id),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                  color: unlocked
                      ? const Color(0xFF231A11)
                      : const Color(0xFF505A6E),
                ),
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.72),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: baseColor.withOpacity(0.12)),
                ),
                child: Text(
                  _badgeMetricLabel(context, progress.definition.metric),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: baseColor.withOpacity(unlocked ? 0.92 : 0.70),
                  ),
                ),
              ),
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progressValue),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      backgroundColor: baseColor.withOpacity(0.10),
                      valueColor: AlwaysStoppedAnimation<Color>(baseColor),
                    ),
                  );
                },
              ),
              const SizedBox(height: 7),
              Text(
                statusText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: unlocked
                      ? const Color(0xFF75563A)
                      : const Color(0xFF788192),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BadgeStateChip extends StatelessWidget {
  final bool unlocked;
  final Color accentColor;
  final String label;

  const _BadgeStateChip({
    required this.unlocked,
    required this.accentColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: unlocked
            ? accentColor.withOpacity(0.12)
            : Colors.white.withOpacity(0.84),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: accentColor.withOpacity(unlocked ? 0.16 : 0.10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            unlocked ? Icons.check_circle_rounded : Icons.lock_rounded,
            size: 12,
            color: unlocked ? accentColor : const Color(0xFF7C8596),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: unlocked ? accentColor : const Color(0xFF667082),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildFireAwareBadgeIcon({
  required IconData icon,
  required Color color,
  required double size,
  double opacity = 1,
}) {
  if (icon == Icons.local_fire_department_rounded) {
    return Opacity(
      opacity: opacity,
      child: AnimatedFireIcon(
        size: size,
        fallback: Icon(
          Icons.local_fire_department_rounded,
          size: size,
          color: color,
        ),
      ),
    );
  }

  return Opacity(
    opacity: opacity,
    child: Icon(icon, color: color, size: size),
  );
}

String _badgeTitle(BuildContext context, String id) {
  switch (id) {
    case 'streak_3':
      return context.l10n.badgeTitleStreak3;
    case 'streak_7':
      return context.l10n.badgeTitleStreak7;
    case 'streak_14':
      return context.l10n.badgeTitleStreak14;
    case 'streak_30':
      return context.l10n.badgeTitleStreak30;
    case 'streak_60':
      return context.l10n.badgeTitleStreak60;
    case 'streak_100':
      return context.l10n.badgeTitleStreak100;
    case 'weekly_1':
      return context.l10n.badgeTitleWeekly1;
    case 'weekly_4':
      return context.l10n.badgeTitleWeekly4;
    case 'daily_7':
      return context.l10n.badgeTitleDaily7;
    case 'daily_30':
      return context.l10n.badgeTitleDaily30;
    default:
      return id;
  }
}

String _badgeRule(BuildContext context, String id) {
  switch (id) {
    case 'streak_3':
      return context.l10n.badgeRuleStreak3;
    case 'streak_7':
      return context.l10n.badgeRuleStreak7;
    case 'streak_14':
      return context.l10n.badgeRuleStreak14;
    case 'streak_30':
      return context.l10n.badgeRuleStreak30;
    case 'streak_60':
      return context.l10n.badgeRuleStreak60;
    case 'streak_100':
      return context.l10n.badgeRuleStreak100;
    case 'weekly_1':
      return context.l10n.badgeRuleWeekly1;
    case 'weekly_4':
      return context.l10n.badgeRuleWeekly4;
    case 'daily_7':
      return context.l10n.badgeRuleDaily7;
    case 'daily_30':
      return context.l10n.badgeRuleDaily30;
    default:
      return id;
  }
}

String _badgeUnlockHint(BuildContext context, BadgeProgress progress) {
  if (progress.unlocked) return context.l10n.badgeUnlocked;
  switch (progress.definition.metric) {
    case BadgeMetric.bestStreak:
    case BadgeMetric.dailyGoalHit:
      return context.l10n.badgeDaysToUnlock(progress.remaining);
    case BadgeMetric.weeklyGoalHit:
      return context.l10n.badgeWeeksToUnlock(progress.remaining);
  }
}

String _badgeMetricLabel(BuildContext context, BadgeMetric metric) {
  switch (metric) {
    case BadgeMetric.bestStreak:
      return context.l10n.streakLabel;
    case BadgeMetric.weeklyGoalHit:
      return context.l10n.weeklyGoal;
    case BadgeMetric.dailyGoalHit:
      return context.l10n.dailyGoal;
  }
}

BadgeProgress? _nextBadgeToUnlock(List<BadgeProgress> badges) {
  final lockedBadges = badges.where((badge) => !badge.unlocked).toList();
  if (lockedBadges.isEmpty) return null;

  lockedBadges.sort((a, b) {
    final ratioA = a.currentValue / a.definition.target;
    final ratioB = b.currentValue / b.definition.target;
    final ratioCompare = ratioB.compareTo(ratioA);
    if (ratioCompare != 0) return ratioCompare;
    return a.remaining.compareTo(b.remaining);
  });

  return lockedBadges.first;
}

Color _shiftColor(
  Color color, {
  double lightnessDelta = 0,
  double saturationDelta = 0,
}) {
  final hsl = HSLColor.fromColor(color);
  return hsl
      .withLightness((hsl.lightness + lightnessDelta).clamp(0.0, 1.0))
      .withSaturation((hsl.saturation + saturationDelta).clamp(0.0, 1.0))
      .toColor();
}
