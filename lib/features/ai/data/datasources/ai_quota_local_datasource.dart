import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final DateTime Function() _clock;

  Future<AiQuotaSnapshot> snapshot(AiAction action) async {
    await _ensurePrefs();
    await _resetCycleIfNeeded();
    final actionKey = _actionKey(action);
    return AiQuotaSnapshot(
      requestsToday: _prefs?.getInt(_totalKey) ?? 0,
      requestsForActionToday: _prefs?.getInt(actionKey) ?? 0,
      cycleDate: _cycleDate(),
      lastRequestAt: DateTime.tryParse(
        _prefs?.getString(_lastRequestAtKey) ?? '',
      ),
    );
  }

  Future<void> record(AiAction action) async {
    await _ensurePrefs();
    await _resetCycleIfNeeded();
    final total = (_prefs?.getInt(_totalKey) ?? 0) + 1;
    final actionKey = _actionKey(action);
    final actionTotal = (_prefs?.getInt(actionKey) ?? 0) + 1;
    await _prefs?.setInt(_totalKey, total);
    await _prefs?.setInt(actionKey, actionTotal);
    await _prefs?.setString(_lastRequestAtKey, _clock().toIso8601String());
  }

  Future<void> clearLocalData() async {
    await _ensurePrefs();
    final keys = _prefs!.getKeys().where((key) => key.startsWith('ai_quota.'));
    for (final key in keys.toList()) {
      await _prefs!.remove(key);
    }
  }

  Future<void> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> _resetCycleIfNeeded() async {
    final today = _normalizeDay(_clock());
    final cycle = _cycleDate();
    if (cycle.year == today.year &&
        cycle.month == today.month &&
        cycle.day == today.day) {
      return;
    }
    final keys = _prefs!.getKeys().where(
          (key) => key == _totalKey || key.startsWith(_actionPrefix),
        );
    for (final key in keys.toList()) {
      await _prefs!.remove(key);
    }
    await _prefs!.setString(_cycleDateKey, today.toIso8601String());
  }

  DateTime _cycleDate() {
    return _normalizeDay(
      DateTime.tryParse(_prefs?.getString(_cycleDateKey) ?? '') ?? _clock(),
    );
  }

  String _actionKey(AiAction action) => '$_actionPrefix${action.cacheKey}';
}

DateTime _normalizeDay(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}
