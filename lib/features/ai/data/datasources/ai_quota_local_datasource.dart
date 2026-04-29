import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

class AiQuotaSnapshot {
  const AiQuotaSnapshot({
    required this.requestsToday,
    required this.requestsForActionToday,
    required this.cycleDate,
    this.lastRequestAt,
  });

  final int requestsToday;
  final int requestsForActionToday;
  final DateTime cycleDate;
  final DateTime? lastRequestAt;
}

class AiQuotaLocalDatasource {
  AiQuotaLocalDatasource({
    SharedPreferences? preferences,
    DateTime Function()? clock,
  })  : _prefs = preferences,
        _clock = clock ?? DateTime.now;

  static final AiQuotaLocalDatasource instance = AiQuotaLocalDatasource();

  static const String _cycleDateKey = 'ai_quota.cycle_date';
  static const String _totalKey = 'ai_quota.total';
  static const String _lastRequestAtKey = 'ai_quota.last_request_at';
  static const String _actionPrefix = 'ai_quota.action.';

  SharedPreferences? _prefs;
  UserScopedPreferences? _scopedPrefs;
  final DateTime Function() _clock;

  Future<AiQuotaSnapshot> snapshot(AiAction action) async {
    await _ensurePrefs();
    await _resetCycleIfNeeded();
    final actionKey = _actionKey(action);
    return AiQuotaSnapshot(
      requestsToday: await _scopedPrefs?.getInt(_totalKey) ?? 0,
      requestsForActionToday: await _scopedPrefs?.getInt(actionKey) ?? 0,
      cycleDate: _cycleDate(),
      lastRequestAt: DateTime.tryParse(
        await _scopedPrefs?.getString(_lastRequestAtKey) ?? '',
      ),
    );
  }

  Future<void> record(AiAction action) async {
    await _ensurePrefs();
    await _resetCycleIfNeeded();
    final total = (await _scopedPrefs?.getInt(_totalKey) ?? 0) + 1;
    final actionKey = _actionKey(action);
    final actionTotal = (await _scopedPrefs?.getInt(actionKey) ?? 0) + 1;
    await _scopedPrefs?.setInt(_totalKey, total);
    await _scopedPrefs?.setInt(actionKey, actionTotal);
    await _scopedPrefs?.setString(
      _lastRequestAtKey,
      _clock().toIso8601String(),
    );
  }

  Future<void> clearLocalData() async {
    await _ensurePrefs();
    await _clearScopedQuotaKeys();
  }

  void resetScopedSession() {
    _prefs = null;
    _scopedPrefs = null;
  }

  Future<void> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    _scopedPrefs = await UserScopedPreferences.forCurrentUser(
      preferences: _prefs,
    );
  }

  Future<void> _resetCycleIfNeeded() async {
    final today = _normalizeDay(_clock());
    final cycle = _cycleDate();
    if (cycle.year == today.year &&
        cycle.month == today.month &&
        cycle.day == today.day) {
      return;
    }
    await _clearScopedQuotaKeys(clearCycleDate: false);
    await _scopedPrefs!.setString(_cycleDateKey, today.toIso8601String());
  }

  DateTime _cycleDate() {
    return _normalizeDay(
      DateTime.tryParse(_readCycleDateSync() ?? '') ?? _clock(),
    );
  }

  String _actionKey(AiAction action) => '$_actionPrefix${action.cacheKey}';

  String? _readCycleDateSync() {
    final scopedPrefs = _scopedPrefs;
    final prefs = _prefs;
    if (scopedPrefs == null || prefs == null) return null;
    final namespacedKey = scopedPrefs.scopedKey(_cycleDateKey);
    final scoped = prefs.getString(namespacedKey);
    if (scoped != null) return scoped;

    final legacy = prefs.getString(_cycleDateKey);
    if (legacy != null) {
      prefs.setString(namespacedKey, legacy);
    }
    return legacy;
  }

  Future<void> _clearScopedQuotaKeys({
    bool clearCycleDate = true,
  }) async {
    if (_scopedPrefs == null) return;
    if (clearCycleDate) {
      await _scopedPrefs!.remove(_cycleDateKey);
    }
    await _scopedPrefs!.remove(_totalKey);
    await _scopedPrefs!.remove(_lastRequestAtKey);
    for (final action in AiAction.values) {
      await _scopedPrefs!.remove(_actionKey(action));
    }
  }
}

DateTime _normalizeDay(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}
