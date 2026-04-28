import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';

class AiCacheDatasource {
  AiCacheDatasource({
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static final AiCacheDatasource instance = AiCacheDatasource();

  final DateTime Function() _clock;
  final Map<String, _AiCacheEntry> _entries = <String, _AiCacheEntry>{};

  String fingerprint({
    required AiAction action,
    required String promptVersion,
    required String modelName,
    required String input,
    String? title,
    String? question,
    String? responseLanguage,
    NoteContext? noteContext,
    List<String> history = const <String>[],
    Map<String, String> metadata = const <String, String>{},
  }) {
    final payload = jsonEncode(<String, Object?>{
      'action': action.cacheKey,
      'promptVersion': promptVersion,
      'modelName': modelName,
      'input': input,
      'title': title,
      'question': question,
      'responseLanguage': responseLanguage,
      'noteContext': _serializeNoteContext(noteContext),
      'history': history.map((item) => item.trim()).toList(growable: false),
      'metadata': Map<String, String>.from(metadata),
    });
    return sha256.convert(utf8.encode(payload)).toString();
  }

  AiResult? read(String key, AiConfig config) {
    final entry = _entries[key];
    if (entry == null) return null;
    if (_clock().difference(entry.createdAt) > config.cacheTtl) {
      _entries.remove(key);
      return null;
    }
    return entry.result.copyWith(fromCache: true);
  }

  void write(String key, AiResult result) {
    _entries[key] = _AiCacheEntry(result: result, createdAt: _clock());
  }

  void clear() => _entries.clear();

  Map<String, Object?>? _serializeNoteContext(NoteContext? noteContext) {
    if (noteContext == null) return null;
    return <String, Object?>{
      'noteId': noteContext.noteId,
      'title': noteContext.title,
      'summary': noteContext.summary,
      'keyPoints': noteContext.keyPoints,
      'noteBody': noteContext.noteBody,
      'transcript': noteContext.transcript,
      'sourceChunks': noteContext.sourceChunks
          .map((chunk) => chunk.toJson())
          .toList(growable: false),
      'globalSummary': noteContext.globalSummary,
      'conceptGraph': noteContext.conceptGraph,
      'sectionMap': noteContext.sectionMap,
      'learningGoals': noteContext.learningGoals,
    };
  }
}

class _AiCacheEntry {
  const _AiCacheEntry({
    required this.result,
    required this.createdAt,
  });

  final AiResult result;
  final DateTime createdAt;
}
