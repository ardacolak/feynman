import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/study_room_progress_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

class StudyRoomProgressStore {
  StudyRoomProgressStore._();

  static final StudyRoomProgressStore instance = StudyRoomProgressStore._();

  static const String _actionLogKey = 'studyRoom.actionLog';
  static const String _acknowledgedMasteriesKey =
      'studyRoom.acknowledgedMasteredTopicIds';

  SharedPreferences? _prefs;
  UserScopedPreferences? _scopedPrefs;

  static Future<StudyRoomProgressSnapshot> load() => instance._load();

  static Future<StudyRoomProgressSnapshot> recordMeaningfulAction(
    MeaningfulLearningAction action, {
    DateTime? occurredAt,
  }) {
    return instance._recordMeaningfulAction(
      action,
      occurredAt: occurredAt,
    );
  }

  static Future<StudyRoomProgressSnapshot> acknowledgeMasteredTopics(
    Iterable<String> topicIds,
  ) {
    return instance._acknowledgeMasteredTopics(topicIds);
  }

  Future<StudyRoomProgressSnapshot> _load() async {
    final prefs = await _storage();
    return _buildSnapshot(prefs);
  }

  Future<StudyRoomProgressSnapshot> _recordMeaningfulAction(
    MeaningfulLearningAction action, {
    DateTime? occurredAt,
  }) async {
    final prefs = await _storage();
    final actionLog = _readActionLog(prefs);
    final key = StudyRoomDateCodec.keyFor(occurredAt ?? DateTime.now());
    final todayActions = <MeaningfulLearningAction>{
      ...?actionLog[key],
      action,
    }.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    actionLog[key] = todayActions;
    await _scopedPrefs!.setString(_actionLogKey, _encodeActionLog(actionLog));
    return _buildSnapshot(prefs);
  }

  Future<StudyRoomProgressSnapshot> _acknowledgeMasteredTopics(
    Iterable<String> topicIds,
  ) async {
    final prefs = await _storage();
    final updated = <String>{
      ..._readScopedStringList(prefs, _acknowledgedMasteriesKey) ??
          const <String>[],
      ...topicIds.where((topicId) => topicId.trim().isNotEmpty),
    }.toList()
      ..sort();
    await _scopedPrefs!.setStringList(_acknowledgedMasteriesKey, updated);
    return _buildSnapshot(prefs);
  }

  Future<SharedPreferences> _storage() async {
    _prefs ??= await SharedPreferences.getInstance();
    _scopedPrefs = await UserScopedPreferences.forCurrentUser(
      preferences: _prefs,
    );
    return _prefs!;
  }

  StudyRoomProgressSnapshot _buildSnapshot(SharedPreferences prefs) {
    return StudyRoomProgressSnapshot.fromActionLog(
      actionLog: _readActionLog(prefs),
      acknowledgedMasteredTopicIds:
          _readScopedStringList(prefs, _acknowledgedMasteriesKey)?.toSet() ??
              const <String>{},
    );
  }

  Map<String, List<MeaningfulLearningAction>> _readActionLog(
    SharedPreferences prefs,
  ) {
    final raw = _readScopedString(prefs, _actionLogKey);
    if (raw == null || raw.trim().isEmpty) {
      return <String, List<MeaningfulLearningAction>>{};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, List<MeaningfulLearningAction>>{};
      final actionLog = <String, List<MeaningfulLearningAction>>{};
      for (final entry in decoded.entries) {
        final key = entry.key.toString();
        if (!StudyRoomDateCodec.isValidKey(key)) continue;
        final rawValues = entry.value;
        if (rawValues is! List) continue;
        final actions = <MeaningfulLearningAction>[];
        for (final rawAction in rawValues) {
          final parsed = _decodeAction(rawAction?.toString());
          if (parsed != null) {
            actions.add(parsed);
          }
        }
        if (actions.isNotEmpty) {
          actionLog[key] = actions;
        }
      }
      return actionLog;
    } catch (_) {
      return <String, List<MeaningfulLearningAction>>{};
    }
  }

  String _encodeActionLog(
      Map<String, List<MeaningfulLearningAction>> actionLog) {
    final encoded = <String, List<String>>{};
    for (final entry in actionLog.entries) {
      encoded[entry.key] = entry.value.map((action) => action.name).toList();
    }
    return jsonEncode(encoded);
  }

  MeaningfulLearningAction? _decodeAction(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final action in MeaningfulLearningAction.values) {
      if (action.name == raw) return action;
    }
    return null;
  }

  @visibleForTesting
  Future<void> clearLocalData() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _scopedPrefs ??= await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );
    await Future.wait(<Future<bool>>[
      _scopedPrefs!.remove(_actionLogKey),
      _scopedPrefs!.remove(_acknowledgedMasteriesKey),
    ]);
    _prefs = null;
    _scopedPrefs = null;
  }

  Future<void> resetScopedSession() async {
    _prefs = null;
    _scopedPrefs = null;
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
