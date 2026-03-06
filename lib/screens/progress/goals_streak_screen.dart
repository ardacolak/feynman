import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/progress/badges.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';

class GoalsStreakScreen extends StatefulWidget {
  const GoalsStreakScreen({super.key});

  @override
  State<GoalsStreakScreen> createState() => _GoalsStreakScreenState();
}

class _GoalsStreakScreenState extends State<GoalsStreakScreen> {
  ProgressSnapshot? _snapshot;
  bool _loading = true;
  bool _savingGoals = false;
  bool _updatingReminder = false;

  int _dailyGoalDraft = 20;
  int _weeklyGoalDraft = 5;

  @override
  void initState() {
    super.initState();
    _loadProgress();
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
                const Text(
                  'Quick Add Minutes',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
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
    final minutes = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _FocusTimerSheet(),
    );

    if (minutes == null || minutes <= 0) return;
    await _quickAddMinutes(minutes);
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
      backgroundColor: const Color(0xFFF6F6F8),
      appBar: AppBar(
        title: const Text('Goals & Streak'),
        backgroundColor: const Color(0xFFF6F6F8),
        elevation: 0,
      ),
      body: _loading || snapshot == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProgress,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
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
      title: 'Today Progress',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${snapshot.todayMinutes} / ${snapshot.dailyGoalMinutes} min',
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
              backgroundColor: const Color(0xFFE6E8ED),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF5D77F3),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  key: const Key('startStudySessionButton'),
                  onPressed: _openFocusTimerSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF222736),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Start Study Session'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  key: const Key('addMinutesButton'),
                  onPressed: _openQuickAddSheet,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF30364B),
                    side: const BorderSide(color: Color(0xFFD8DCE8)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Add Minutes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weeklyProgressCard(ProgressSnapshot snapshot) {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return _SectionCard(
      title: 'Weekly Progress',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Active days: ${snapshot.activeDaysThisWeek} / ${snapshot.weeklyGoalDays}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF232735),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (int i = 0; i < snapshot.weekDays.length; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i == 6 ? 0 : 6),
                    child: _DayPill(
                      label: labels[i],
                      active: snapshot.weekDays[i].isActive,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _goalSettingsCard(ProgressSnapshot snapshot) {
    final hasChanges = _dailyGoalDraft != snapshot.dailyGoalMinutes ||
        _weeklyGoalDraft != snapshot.weeklyGoalDays;

    return _SectionCard(
      title: 'Goals Settings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daily Goal',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$_dailyGoalDraft min',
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
            activeColor: const Color(0xFF5D77F3),
            onChanged: (value) {
              final snapped = ((value / 5).round() * 5).clamp(5, 120);
              setState(() => _dailyGoalDraft = snapped);
            },
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Weekly Goal',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                onPressed: _weeklyGoalDraft > 1
                    ? () => setState(() => _weeklyGoalDraft--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              Text(
                '$_weeklyGoalDraft days',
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
                backgroundColor: const Color(0xFF2A3041),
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
                  : const Text('Save Goals'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badgesCard(ProgressSnapshot snapshot) {
    return _SectionCard(
      title: 'Badges',
      child: GridView.builder(
        itemCount: snapshot.badges.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.02,
        ),
        itemBuilder: (context, index) {
          final badge = snapshot.badges[index];
          return _BadgeTile(progress: badge);
        },
      ),
    );
  }

  Widget _reminderCard(ProgressSnapshot snapshot) {
    final timeLabel = snapshot.reminderTime.format(context);

    return _SectionCard(
      title: 'Reminder',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Reminder',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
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
                foregroundColor: const Color(0xFF2E3446),
                side: const BorderSide(color: Color(0xFFD8DCE8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.access_time_rounded),
              label: Text('Reminder Time: $timeLabel'),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Complete today\'s goal to keep your streak alive.',
            style: TextStyle(
              color: Color(0xFF6E7486),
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
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF2DF), Color(0xFFFFE9F1)],
        ),
        border: Border.all(color: const Color(0xFFFFDECC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              size: 36,
              color: Color(0xFFFF8742),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: snapshot.currentStreak),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return Text(
                      '$value',
                      style: const TextStyle(
                        fontSize: 48,
                        height: 0.95,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1A1E2B),
                      ),
                    );
                  },
                ),
                const Text(
                  'Day Streak',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2F3445),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Best: ${snapshot.bestStreak}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF5F6678),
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

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EAF0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0C1422),
            blurRadius: 12,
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
              color: Color(0xFF171B28),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  final String label;
  final bool active;

  const _DayPill({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFE6EEFF) : const Color(0xFFF2F3F7),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: active ? const Color(0xFFCADBFF) : const Color(0xFFE6E8ED),
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: active ? const Color(0xFF3D4F8A) : const Color(0xFF7A8090),
        ),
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
    final iconColor =
        unlocked ? progress.definition.color : const Color(0xFF8E95A4);
    final titleColor =
        unlocked ? const Color(0xFF1B1F2D) : const Color(0xFF6E7587);

    final tile = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: unlocked ? const Color(0xFFFFFEFF) : const Color(0xFFF5F6F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unlocked ? const Color(0xFFE8EAF1) : const Color(0xFFE2E5EC),
        ),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: unlocked
                      ? progress.definition.color.withOpacity(0.16)
                      : const Color(0xFFE9ECF2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child:
                    Icon(progress.definition.icon, color: iconColor, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                progress.definition.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const Spacer(),
              Text(
                unlocked ? progress.definition.ruleLabel : progress.unlockHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF747B8B),
                ),
              ),
            ],
          ),
          if (!unlocked)
            const Positioned(
              right: 0,
              top: 0,
              child: Icon(
                Icons.lock_rounded,
                size: 16,
                color: Color(0xFF9AA1B0),
              ),
            ),
        ],
      ),
    );

    if (unlocked) return tile;

    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ]),
      child: tile,
    );
  }
}

class _FocusTimerSheet extends StatefulWidget {
  const _FocusTimerSheet();

  @override
  State<_FocusTimerSheet> createState() => _FocusTimerSheetState();
}

class _FocusTimerSheetState extends State<_FocusTimerSheet> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleRunning() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    setState(() => _running = true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsedSeconds++);
    });
  }

  void _stopAndSave() {
    _timer?.cancel();
    setState(() => _running = false);

    final minutes = (_elapsedSeconds / 60).ceil();
    if (minutes <= 0) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(context).pop(minutes);
  }

  String get _timerLabel {
    final m = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, 10, 18, bottomPadding + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFD4D8DF),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Focus Session',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              _timerLabel,
              style: const TextStyle(
                fontSize: 46,
                height: 1,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E2332),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    key: const Key('focusTimerToggleButton'),
                    onPressed: _toggleRunning,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E3550),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(_running ? 'Pause' : 'Start'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('focusTimerStopButton'),
                    onPressed: _elapsedSeconds > 0 ? _stopAndSave : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2D3347),
                      side: const BorderSide(color: Color(0xFFD8DCE8)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Stop & Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
