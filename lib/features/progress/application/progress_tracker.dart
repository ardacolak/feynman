import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/badges.dart';
import 'package:ogrenme_ui_clone/features/progress/application/reminder_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

class WeekDayProgress {
  final DateTime date;
  final int minutes;
  final bool isActive;
  final bool hitDailyGoal;

  const WeekDayProgress({
    required this.date,
    required this.minutes,
    required this.isActive,
    required this.hitDailyGoal,
  });
}

class ProgressSnapshot {
  final int dailyGoalMinutes;
  final int weeklyGoalDays;
  final int todayMinutes;
  final int activeDaysThisWeek;
  final int currentStreak;
  final int bestStreak;
  final int dailyGoalHitCount;
  final int weeklyGoalHitCount;
  final bool reminderEnabled;
  final TimeOfDay reminderTime;
  final Map<String, int> studyLog;
  final Set<String> unlockedBadgeIds;
  final List<WeekDayProgress> weekDays;
  final List<BadgeProgress> badges;

  const ProgressSnapshot({
    required this.dailyGoalMinutes,
    required this.weeklyGoalDays,
    required this.todayMinutes,
    required this.activeDaysThisWeek,
    required this.currentStreak,
    required this.bestStreak,
    required this.dailyGoalHitCount,
    required this.weeklyGoalHitCount,
    required this.reminderEnabled,
    required this.reminderTime,
    required this.studyLog,
    required this.unlockedBadgeIds,
    required this.weekDays,
    required this.badges,
  });

  double get todayProgressValue {
    if (dailyGoalMinutes <= 0) return 0;
    final ratio = todayMinutes / dailyGoalMinutes;
    return ratio.clamp(0, 1).toDouble();
  }

  bool get todayGoalCompleted => todayMinutes >= dailyGoalMinutes;

  bool get hasTodayActivity => todayMinutes > 0;

  int get remainingMinutesToday => math.max(dailyGoalMinutes - todayMinutes, 0);

  int get completedDaysThisWeek =>
      weekDays.where((day) => day.hitDailyGoal).length.clamp(0, 7);

  int get hoursLeftToday {
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final minutesLeft = nextMidnight.difference(now).inMinutes;
    return math.max(1, (minutesLeft / 60).ceil());
  }

  List<WeekDayProgress> get streakWeekDays {
    final now = DateTime.now();
    final weekStart = _startOfSundayWeek(now);
    return List<WeekDayProgress>.generate(7, (index) {
      final date = weekStart.add(Duration(days: index));
      final minutes = studyLog[_dateKey(date)] ?? 0;
      return WeekDayProgress(
        date: date,
        minutes: minutes,
        isActive: minutes > 0,
        hitDailyGoal: minutes >= dailyGoalMinutes,
      );
    });
  }

  String _dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DateTime _startOfSundayWeek(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final delta = day.weekday % 7;
    return day.subtract(Duration(days: delta));
  }
}

class ProgressTracker {
  ProgressTracker._();

  static final ProgressTracker instance = ProgressTracker._();

  static const String _dailyGoalKey = 'progress.dailyGoalMinutes';
  static const String _weeklyGoalKey = 'progress.weeklyGoalDays';
  static const String _bestStreakKey = 'progress.bestStreak';
  static const String _currentStreakKey = 'progress.currentStreak';
  static const String _reminderEnabledKey = 'progress.reminderEnabled';
  static const String _reminderTimeKey = 'progress.reminderTime';
  static const String _studyLogKey = 'progress.studyLog';
  static const String _badgeUnlockedKey = 'progress.badgeUnlockedIds';

  static const int _defaultDailyGoal = 20;
  static const int _defaultWeeklyGoal = 5;
  static const TimeOfDay _defaultReminderTime = TimeOfDay(hour: 20, minute: 0);

  SharedPreferences? _prefs;
  UserScopedPreferences? _scopedPrefs;

  void resetScopedSession() {
    _prefs = null;
    _scopedPrefs = null;
  }

  static Future<ProgressSnapshot> load() => instance._load();

  static Future<ProgressSnapshot> addStudyMinutes(
    int minutes, {
    String source = 'manual',
  }) {
    return instance._addStudyMinutes(minutes, source: source);
  }

  static Future<ProgressSnapshot> updateGoals({
    required int dailyGoalMinutes,
    required int weeklyGoalDays,
  }) {
    return instance._updateGoals(
      dailyGoalMinutes: dailyGoalMinutes,
      weeklyGoalDays: weeklyGoalDays,
    );
  }

  static Future<ProgressSnapshot> updateReminder({
    required bool enabled,
    required TimeOfDay time,
  }) {
    return instance._updateReminder(enabled: enabled, time: time);
  }

  Future<SharedPreferences> _storage() async {
    _prefs ??= await SharedPreferences.getInstance();
    _scopedPrefs = await UserScopedPreferences.forCurrentUser(
      preferences: _prefs,
    );
    return _prefs!;
  }

  Future<ProgressSnapshot> _load() async {
    final prefs = await _storage();
    return _buildAndPersistSnapshot(
      prefs,
      dailyGoalMinutes: _readDailyGoal(prefs),
      weeklyGoalDays: _readWeeklyGoal(prefs),
      reminderEnabled: _readScopedBool(prefs, _reminderEnabledKey) ?? false,
      reminderTime: _readReminderTime(prefs),
      studyLog: _readStudyLog(prefs),
      unlockedBadgeIds:
          _readScopedStringList(prefs, _badgeUnlockedKey)?.toSet() ??
              <String>{},
      storedBestStreak: _readScopedInt(prefs, _bestStreakKey) ?? 0,
    );
  }

  Future<ProgressSnapshot> _addStudyMinutes(
    int minutes, {
    required String source,
  }) async {
    if (minutes <= 0) {
      return _load();
    }

    final prefs = await _storage();
    final studyLog = _readStudyLog(prefs);
    final todayKey = _dateKey(DateTime.now());

    final added = math.max(1, minutes);
    studyLog[todayKey] = (studyLog[todayKey] ?? 0) + added;

    return _buildAndPersistSnapshot(
      prefs,
      dailyGoalMinutes: _readDailyGoal(prefs),
      weeklyGoalDays: _readWeeklyGoal(prefs),
      reminderEnabled: _readScopedBool(prefs, _reminderEnabledKey) ?? false,
      reminderTime: _readReminderTime(prefs),
      studyLog: studyLog,
      unlockedBadgeIds:
          _readScopedStringList(prefs, _badgeUnlockedKey)?.toSet() ??
              <String>{},
      storedBestStreak: _readScopedInt(prefs, _bestStreakKey) ?? 0,
    );
  }

  Future<ProgressSnapshot> _updateGoals({
    required int dailyGoalMinutes,
    required int weeklyGoalDays,
  }) async {
    final prefs = await _storage();

    final normalizedDaily = dailyGoalMinutes.clamp(5, 120);
    final normalizedWeekly = weeklyGoalDays.clamp(1, 7);

    return _buildAndPersistSnapshot(
      prefs,
      dailyGoalMinutes: normalizedDaily,
      weeklyGoalDays: normalizedWeekly,
      reminderEnabled: _readScopedBool(prefs, _reminderEnabledKey) ?? false,
      reminderTime: _readReminderTime(prefs),
      studyLog: _readStudyLog(prefs),
      unlockedBadgeIds:
          _readScopedStringList(prefs, _badgeUnlockedKey)?.toSet() ??
              <String>{},
      storedBestStreak: _readScopedInt(prefs, _bestStreakKey) ?? 0,
    );
  }

  Future<ProgressSnapshot> _updateReminder({
    required bool enabled,
    required TimeOfDay time,
  }) async {
    final prefs = await _storage();

    if (enabled) {
      try {
        await ReminderService.instance.scheduleDailyReminder(time);
      } catch (_) {
        // Notification failures should not break goal tracking.
      }
    } else {
      try {
        await ReminderService.instance.cancelReminder();
      } catch (_) {
        // Ignore platform-level failures.
      }
    }

    return _buildAndPersistSnapshot(
      prefs,
      dailyGoalMinutes: _readDailyGoal(prefs),
      weeklyGoalDays: _readWeeklyGoal(prefs),
      reminderEnabled: enabled,
      reminderTime: time,
      studyLog: _readStudyLog(prefs),
      unlockedBadgeIds:
          _readScopedStringList(prefs, _badgeUnlockedKey)?.toSet() ??
              <String>{},
      storedBestStreak: _readScopedInt(prefs, _bestStreakKey) ?? 0,
    );
  }

  Future<ProgressSnapshot> _buildAndPersistSnapshot(
    SharedPreferences prefs, {
    required int dailyGoalMinutes,
    required int weeklyGoalDays,
    required bool reminderEnabled,
    required TimeOfDay reminderTime,
    required Map<String, int> studyLog,
    required Set<String> unlockedBadgeIds,
    required int storedBestStreak,
  }) async {
    final now = DateTime.now();
    final normalizedLog = _normalizeStudyLog(studyLog);
    final todayMinutes = normalizedLog[_dateKey(now)] ?? 0;

    final weekDays = _buildWeekDays(
      now: now,
      dailyGoalMinutes: dailyGoalMinutes,
      studyLog: normalizedLog,
    );

    final activeDaysThisWeek =
        weekDays.where((day) => day.isActive).length.clamp(0, 7);

    final currentStreak = _calculateCurrentStreak(
      now: now,
      dailyGoalMinutes: dailyGoalMinutes,
      studyLog: normalizedLog,
    );

    final computedBestStreak = _calculateBestStreak(
      dailyGoalMinutes: dailyGoalMinutes,
      studyLog: normalizedLog,
    );

    final bestStreak = math.max(storedBestStreak, computedBestStreak);

    final dailyGoalHitCount = normalizedLog.values
        .where((minutes) => minutes >= dailyGoalMinutes)
        .length;

    final weeklyGoalHitCount = _countWeeklyGoalHits(
      now: now,
      weeklyGoalDays: weeklyGoalDays,
      studyLog: normalizedLog,
    );

    final mergedUnlockedBadgeIds = computeUnlockedBadgeIds(
      bestStreak: bestStreak,
      weeklyGoalHitCount: weeklyGoalHitCount,
      dailyGoalHitCount: dailyGoalHitCount,
      persistedUnlockedIds: unlockedBadgeIds,
    );

    final badges = buildBadgeProgress(
      bestStreak: bestStreak,
      weeklyGoalHitCount: weeklyGoalHitCount,
      dailyGoalHitCount: dailyGoalHitCount,
      unlockedIds: mergedUnlockedBadgeIds,
    );

    await Future.wait([
      _scopedPrefs!.setInt(_dailyGoalKey, dailyGoalMinutes),
      _scopedPrefs!.setInt(_weeklyGoalKey, weeklyGoalDays),
      _scopedPrefs!.setInt(_bestStreakKey, bestStreak),
      _scopedPrefs!.setInt(_currentStreakKey, currentStreak),
      _scopedPrefs!.setBool(_reminderEnabledKey, reminderEnabled),
      _scopedPrefs!.setString(_reminderTimeKey, _timeToString(reminderTime)),
      _scopedPrefs!.setString(_studyLogKey, jsonEncode(normalizedLog)),
      _scopedPrefs!.setStringList(
        _badgeUnlockedKey,
        mergedUnlockedBadgeIds.toList(),
      ),
    ]);

    return ProgressSnapshot(
      dailyGoalMinutes: dailyGoalMinutes,
      weeklyGoalDays: weeklyGoalDays,
      todayMinutes: todayMinutes,
      activeDaysThisWeek: activeDaysThisWeek,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      dailyGoalHitCount: dailyGoalHitCount,
      weeklyGoalHitCount: weeklyGoalHitCount,
      reminderEnabled: reminderEnabled,
      reminderTime: reminderTime,
      studyLog: normalizedLog,
      unlockedBadgeIds: mergedUnlockedBadgeIds,
      weekDays: weekDays,
      badges: badges,
    );
  }

  int _readDailyGoal(SharedPreferences prefs) {
    return (_readScopedInt(prefs, _dailyGoalKey) ?? _defaultDailyGoal)
        .clamp(5, 120);
  }

  int _readWeeklyGoal(SharedPreferences prefs) {
    return (_readScopedInt(prefs, _weeklyGoalKey) ?? _defaultWeeklyGoal)
        .clamp(1, 7);
  }

  TimeOfDay _readReminderTime(SharedPreferences prefs) {
    final raw = _readScopedString(prefs, _reminderTimeKey);
    if (raw == null || raw.isEmpty) return _defaultReminderTime;

    final parts = raw.split(':');
    if (parts.length != 2) return _defaultReminderTime;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return _defaultReminderTime;

    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return _defaultReminderTime;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  String _timeToString(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Map<String, int> _readStudyLog(SharedPreferences prefs) {
    final raw = _readScopedString(prefs, _studyLogKey);
    if (raw == null || raw.isEmpty) return <String, int>{};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, int>{};

      return decoded.map(
        (key, value) {
          final numeric = value is num ? value.toInt() : 0;
          return MapEntry(key.toString(), numeric);
        },
      );
    } catch (_) {
      return <String, int>{};
    }
  }

  Map<String, int> _normalizeStudyLog(Map<String, int> raw) {
    final normalized = <String, int>{};

    for (final entry in raw.entries) {
      final key = entry.key;
      if (!_isValidDateKey(key)) continue;
      final value = entry.value < 0 ? 0 : entry.value;
      normalized[key] = value;
    }

    return normalized;
  }

  bool _isValidDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return false;

    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);

    if (y == null || m == null || d == null) return false;

    try {
      final dt = DateTime(y, m, d);
      return dt.year == y && dt.month == m && dt.day == d;
    } catch (_) {
      return false;
    }
  }

  String _dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DateTime _dateFromKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  DateTime _startOfWeek(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final delta = day.weekday - DateTime.monday;
    return day.subtract(Duration(days: delta));
  }

  List<WeekDayProgress> _buildWeekDays({
    required DateTime now,
    required int dailyGoalMinutes,
    required Map<String, int> studyLog,
  }) {
    final weekStart = _startOfWeek(now);
    return List<WeekDayProgress>.generate(7, (index) {
      final date = weekStart.add(Duration(days: index));
      final minutes = studyLog[_dateKey(date)] ?? 0;
      return WeekDayProgress(
        date: date,
        minutes: minutes,
        isActive: minutes > 0,
        hitDailyGoal: minutes >= dailyGoalMinutes,
      );
    });
  }

  int _calculateCurrentStreak({
    required DateTime now,
    required int dailyGoalMinutes,
    required Map<String, int> studyLog,
  }) {
    final hitDays = studyLog.entries
        .where((entry) => entry.value >= dailyGoalMinutes)
        .map((entry) => entry.key)
        .toSet();

    if (hitDays.isEmpty) return 0;

    final today = DateTime(now.year, now.month, now.day);
    var cursor = today;

    if (!hitDays.contains(_dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!hitDays.contains(_dateKey(cursor))) {
        return 0;
      }
    }

    var streak = 0;
    while (hitDays.contains(_dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  int _calculateBestStreak({
    required int dailyGoalMinutes,
    required Map<String, int> studyLog,
  }) {
    final dates = studyLog.entries
        .where((entry) => entry.value >= dailyGoalMinutes)
        .map((entry) => _dateFromKey(entry.key))
        .toList()
      ..sort();

    if (dates.isEmpty) return 0;

    var best = 1;
    var run = 1;

    for (int i = 1; i < dates.length; i++) {
      final diff = dates[i].difference(dates[i - 1]).inDays;
      if (diff == 1) {
        run++;
      } else if (diff > 1) {
        run = 1;
      }
      best = math.max(best, run);
    }

    return best;
  }

  int _countWeeklyGoalHits({
    required DateTime now,
    required int weeklyGoalDays,
    required Map<String, int> studyLog,
  }) {
    if (studyLog.isEmpty) return 0;

    DateTime? first;
    for (final key in studyLog.keys) {
      final date = _dateFromKey(key);
      if (first == null || date.isBefore(first)) {
        first = date;
      }
    }

    if (first == null) return 0;

    var weekStart = _startOfWeek(first);
    final endWeek = _startOfWeek(now);
    var hitCount = 0;

    while (!weekStart.isAfter(endWeek)) {
      var activeDays = 0;
      for (int i = 0; i < 7; i++) {
        final date = weekStart.add(Duration(days: i));
        final minutes = studyLog[_dateKey(date)] ?? 0;
        if (minutes > 0) activeDays++;
      }
      if (activeDays >= weeklyGoalDays) {
        hitCount++;
      }

      weekStart = weekStart.add(const Duration(days: 7));
    }

    return hitCount;
  }

  String? _readScopedString(SharedPreferences prefs, String key) {
    final scopedPrefs = _scopedPrefs;
    if (scopedPrefs == null) return prefs.getString(key);
    final scopedKey = scopedPrefs.scopedKey(key);
    final scopedValue = prefs.getString(scopedKey);
    if (scopedValue != null) return scopedValue;
    final legacyValue = prefs.getString(key);
    if (legacyValue != null) {
      prefs.setString(scopedKey, legacyValue);
    }
    return legacyValue;
  }

  int? _readScopedInt(SharedPreferences prefs, String key) {
    final scopedPrefs = _scopedPrefs;
    if (scopedPrefs == null) return prefs.getInt(key);
    final scopedKey = scopedPrefs.scopedKey(key);
    final scopedValue = prefs.getInt(scopedKey);
    if (scopedValue != null) return scopedValue;
    final legacyValue = prefs.getInt(key);
    if (legacyValue != null) {
      prefs.setInt(scopedKey, legacyValue);
    }
    return legacyValue;
  }

  bool? _readScopedBool(SharedPreferences prefs, String key) {
    final scopedPrefs = _scopedPrefs;
    if (scopedPrefs == null) return prefs.getBool(key);
    final scopedKey = scopedPrefs.scopedKey(key);
    final scopedValue = prefs.getBool(scopedKey);
    if (scopedValue != null) return scopedValue;
    final legacyValue = prefs.getBool(key);
    if (legacyValue != null) {
      prefs.setBool(scopedKey, legacyValue);
    }
    return legacyValue;
  }

  List<String>? _readScopedStringList(SharedPreferences prefs, String key) {
    final scopedPrefs = _scopedPrefs;
    if (scopedPrefs == null) return prefs.getStringList(key);
    final scopedKey = scopedPrefs.scopedKey(key);
    final scopedValue = prefs.getStringList(scopedKey);
    if (scopedValue != null) return scopedValue;
    final legacyValue = prefs.getStringList(key);
    if (legacyValue != null) {
      prefs.setStringList(scopedKey, legacyValue);
    }
    return legacyValue;
  }
}
