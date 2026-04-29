import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/study_room_progress_models.dart';
import 'package:ogrenme_ui_clone/features/progress/data/study_room_progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

enum FocusSessionStatus { idle, running, paused }

String formatFocusSessionDuration(int totalSeconds) {
  final safeSeconds = totalSeconds.clamp(0, 599999).toInt();
  final minutes = safeSeconds ~/ 60;
  final seconds = safeSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

class FocusSessionController extends ChangeNotifier
    with WidgetsBindingObserver {
  FocusSessionController._();

  static final FocusSessionController instance = FocusSessionController._();

  static const String _statusKey = 'focusSession.status';
  static const String _totalSecondsKey = 'focusSession.totalSeconds';
  static const String _remainingSecondsKey = 'focusSession.remainingSeconds';

  SharedPreferences? _prefs;
  UserScopedPreferences? _scopedPrefs;
  Timer? _ticker;
  bool _initialized = false;
  bool _observerRegistered = false;
  bool _saving = false;

  int _totalSeconds = 0;
  int _remainingSeconds = 0;
  FocusSessionStatus _status = FocusSessionStatus.idle;

  bool get hasSession => _totalSeconds > 0 && _remainingSeconds > 0;
  bool get isRunning => _status == FocusSessionStatus.running && hasSession;
  bool get isPaused => _status == FocusSessionStatus.paused && hasSession;
  bool get isIdle => !hasSession;
  bool get isSaving => _saving;

  int get totalSeconds => _totalSeconds;
  int get remainingSeconds => _remainingSeconds;
  int get completedSeconds =>
      (_totalSeconds - _remainingSeconds).clamp(0, _totalSeconds).toInt();
  String get timerLabel => formatFocusSessionDuration(_remainingSeconds);

  Future<void> ensureInitialized() async {
    if (_initialized) return;

    final prefs = await _storage();
    _restoreFromPrefs(prefs);
    _registerObserver();
    _initialized = true;

    if (_status == FocusSessionStatus.running && hasSession) {
      _status = FocusSessionStatus.paused;
      await _persistState();
    }

    notifyListeners();
  }

  Future<void> startNewSession({required int durationMinutes}) async {
    await ensureInitialized();

    final normalizedMinutes = durationMinutes.clamp(1, 720).toInt();
    _ticker?.cancel();
    _totalSeconds = normalizedMinutes * 60;
    _remainingSeconds = _totalSeconds;
    _status = FocusSessionStatus.running;
    _startTicker();
    await _persistState();
    notifyListeners();
  }

  Future<void> resumeSession() async {
    await ensureInitialized();
    if (!hasSession || isRunning || _saving) return;

    _status = FocusSessionStatus.running;
    _startTicker();
    await _persistState();
    notifyListeners();
  }

  Future<void> pauseSession() async {
    await ensureInitialized();
    if (!isRunning) return;

    _ticker?.cancel();
    _status = FocusSessionStatus.paused;
    await _persistState();
    notifyListeners();
  }

  Future<int> stopAndSave() async {
    await ensureInitialized();
    if (_saving) return 0;

    _ticker?.cancel();
    final earnedSeconds = completedSeconds;
    final earnedMinutes = (earnedSeconds / 60).ceil();

    if (earnedMinutes <= 0) {
      await _clearSession();
      notifyListeners();
      return 0;
    }

    _saving = true;
    notifyListeners();

    try {
      await ProgressTracker.addStudyMinutes(
        earnedMinutes,
        source: 'focus_session',
      );
      await StudyRoomProgressStore.recordMeaningfulAction(
        MeaningfulLearningAction.learningSessionCompleted,
      );
      await _clearSession();
      return earnedMinutes;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isRunning) return;

      if (_remainingSeconds <= 1) {
        _remainingSeconds = 0;
        _ticker?.cancel();
        notifyListeners();
        unawaited(stopAndSave());
        return;
      }

      _remainingSeconds--;
      if (_remainingSeconds % 5 == 0) {
        unawaited(_persistState());
      }
      notifyListeners();
    });
  }

  void _restoreFromPrefs(SharedPreferences prefs) {
    _totalSeconds = _readScopedInt(prefs, _totalSecondsKey) ?? 0;
    _remainingSeconds = _readScopedInt(prefs, _remainingSecondsKey) ?? 0;
    _status = _parseStatus(_readScopedString(prefs, _statusKey));

    if (_totalSeconds <= 0 || _remainingSeconds <= 0) {
      _resetState();
      return;
    }

    if (_remainingSeconds > _totalSeconds) {
      _remainingSeconds = _totalSeconds;
    }
  }

  FocusSessionStatus _parseStatus(String? raw) {
    switch (raw) {
      case 'running':
        return FocusSessionStatus.running;
      case 'paused':
        return FocusSessionStatus.paused;
      default:
        return FocusSessionStatus.idle;
    }
  }

  String _statusToStorage(FocusSessionStatus status) {
    switch (status) {
      case FocusSessionStatus.running:
        return 'running';
      case FocusSessionStatus.paused:
        return 'paused';
      case FocusSessionStatus.idle:
        return 'idle';
    }
  }

  Future<void> _persistState() async {
    await _storage();

    if (!hasSession) {
      await Future.wait([
        _scopedPrefs!.remove(_statusKey),
        _scopedPrefs!.remove(_totalSecondsKey),
        _scopedPrefs!.remove(_remainingSecondsKey),
      ]);
      return;
    }

    await Future.wait([
      _scopedPrefs!.setString(_statusKey, _statusToStorage(_status)),
      _scopedPrefs!.setInt(_totalSecondsKey, _totalSeconds),
      _scopedPrefs!.setInt(_remainingSecondsKey, _remainingSeconds),
    ]);
  }

  Future<void> _clearSession() async {
    _ticker?.cancel();
    _resetState();
    await _persistState();
  }

  void _resetState() {
    _totalSeconds = 0;
    _remainingSeconds = 0;
    _status = FocusSessionStatus.idle;
  }

  Future<SharedPreferences> _storage() async {
    _prefs ??= await SharedPreferences.getInstance();
    _scopedPrefs = await UserScopedPreferences.forCurrentUser(
      preferences: _prefs,
    );
    return _prefs!;
  }

  void _registerObserver() {
    if (_observerRegistered) return;
    WidgetsBinding.instance.addObserver(this);
    _observerRegistered = true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!isRunning) return;
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        unawaited(pauseSession());
        break;
      case AppLifecycleState.resumed:
        break;
    }
  }

  @visibleForTesting
  Future<void> resetForTesting() => clearLocalData();

  Future<void> resetScopedSession() async {
    _ticker?.cancel();
    if (_status == FocusSessionStatus.running && hasSession) {
      _status = FocusSessionStatus.paused;
    }
    if (_initialized && _scopedPrefs != null && hasSession) {
      await _persistState();
    }
    if (_observerRegistered) {
      WidgetsBinding.instance.removeObserver(this);
      _observerRegistered = false;
    }
    _initialized = false;
    _saving = false;
    _prefs = null;
    _scopedPrefs = null;
    _resetState();
    notifyListeners();
  }

  Future<void> clearLocalData() async {
    _ticker?.cancel();
    if (_observerRegistered) {
      WidgetsBinding.instance.removeObserver(this);
      _observerRegistered = false;
    }
    _initialized = false;
    _saving = false;
    _resetState();

    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _scopedPrefs ??= await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );
    await Future.wait([
      _scopedPrefs!.remove(_statusKey),
      _scopedPrefs!.remove(_totalSecondsKey),
      _scopedPrefs!.remove(_remainingSecondsKey),
    ]);
    _prefs = null;
    _scopedPrefs = null;
    notifyListeners();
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
}
