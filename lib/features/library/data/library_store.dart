import 'dart:convert';

import 'package:ogrenme_ui_clone/analytics/study_activity_service.dart';
import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/storage/cloud/firestore_sync_bus.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

enum WorkThumbnailType { book, emoji }

class LibraryWork {
  final String id;
  final String title;
  final DateTime dateTime;
  final WorkThumbnailType thumbnailType;
  final bool playable;
  final String folderId;
  final String source;
  final String transcript;
  final String editableBody;
  final String summary;
  final List<String> keyPoints;
  final Map<String, String> sourceMetadata;
  final List<SourceCitation> citations;
  final String? sourceArtifactId;
  final String? generationRecordId;

  const LibraryWork({
    required this.id,
    required this.title,
    required this.dateTime,
    required this.thumbnailType,
    required this.playable,
    required this.folderId,
    required this.source,
    required this.transcript,
    required this.editableBody,
    this.summary = '',
    this.keyPoints = const <String>[],
    this.sourceMetadata = const <String, String>{},
    this.citations = const <SourceCitation>[],
    this.sourceArtifactId,
    this.generationRecordId,
  });

  LibraryWork copyWith({
    String? id,
    String? title,
    DateTime? dateTime,
    WorkThumbnailType? thumbnailType,
    bool? playable,
    String? folderId,
    String? source,
    String? transcript,
    String? editableBody,
    String? summary,
    List<String>? keyPoints,
    Map<String, String>? sourceMetadata,
    List<SourceCitation>? citations,
    String? sourceArtifactId,
    String? generationRecordId,
  }) {
    return LibraryWork(
      id: id ?? this.id,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      thumbnailType: thumbnailType ?? this.thumbnailType,
      playable: playable ?? this.playable,
      folderId: folderId ?? this.folderId,
      source: source ?? this.source,
      transcript: transcript ?? this.transcript,
      editableBody: editableBody ?? this.editableBody,
      summary: summary ?? this.summary,
      keyPoints: keyPoints ?? this.keyPoints,
      sourceMetadata: sourceMetadata ?? this.sourceMetadata,
      citations: citations ?? this.citations,
      sourceArtifactId: sourceArtifactId ?? this.sourceArtifactId,
      generationRecordId: generationRecordId ?? this.generationRecordId,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'dateTime': dateTime.toIso8601String(),
      'thumbnailType': thumbnailType.name,
      'playable': playable,
      'folderId': folderId,
      'source': source,
      'transcript': transcript,
      'editableBody': editableBody,
      'summary': summary,
      'keyPoints': keyPoints,
      'sourceMetadata': sourceMetadata,
      'citations': citations.map((item) => item.toJson()).toList(),
      'sourceArtifactId': sourceArtifactId,
      'generationRecordId': generationRecordId,
    };
  }

  Map<String, Object?> toDatabaseMap() {
    return <String, Object?>{
      'id': id,
      'sourceArtifactId': sourceArtifactId,
      'generationRecordId': generationRecordId,
      'title': title,
      'dateTime': dateTime.toIso8601String(),
      'thumbnailType': thumbnailType.name,
      'playable': playable,
      'folderId': folderId,
      'source': source,
      'transcript': transcript,
      'editableBody': editableBody,
      'summary': summary,
      'keyPoints': keyPoints,
      'sourceMetadata': sourceMetadata,
      'citations': citations.map((item) => item.toJson()).toList(),
    };
  }

  factory LibraryWork.fromDatabaseMap(Map<String, Object?> map) {
    return LibraryWork(
      id: map['id']?.toString() ?? _fallbackId(),
      title: _resolvedTitle(map['title']),
      dateTime: DateTime.tryParse(map['dateTime']?.toString() ?? '') ??
          DateTime.now(),
      thumbnailType: _thumbnailFromRaw(map['thumbnailType']),
      playable: map['playable'] is bool ? map['playable'] as bool : true,
      folderId: map['folderId']?.toString() ?? LibraryStore.allNotesId,
      source: map['source']?.toString() ?? 'Generated',
      transcript: map['transcript']?.toString() ?? '',
      editableBody: map['editableBody']?.toString() ?? '',
      summary: map['summary']?.toString() ?? '',
      keyPoints: _stringListFromRaw(map['keyPoints']),
      sourceMetadata: _stringMapFromRaw(map['sourceMetadata']),
      citations: _citationsFromRaw(map['citations']),
      sourceArtifactId: map['sourceArtifactId']?.toString(),
      generationRecordId: map['generationRecordId']?.toString(),
    );
  }

  factory LibraryWork.fromJson(Map<String, dynamic> json) {
    return LibraryWork(
      id: json['id']?.toString() ?? _fallbackId(),
      title: _resolvedTitle(json['title']),
      dateTime: DateTime.tryParse(json['dateTime']?.toString() ?? '') ??
          DateTime.now(),
      thumbnailType: _thumbnailFromRaw(json['thumbnailType']),
      playable: json['playable'] is bool ? json['playable'] as bool : true,
      folderId: json['folderId']?.toString() ?? LibraryStore.allNotesId,
      source: json['source']?.toString() ?? 'Generated',
      transcript: json['transcript']?.toString() ?? '',
      editableBody: json['editableBody']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      keyPoints: _stringListFromRaw(json['keyPoints']),
      sourceMetadata: _stringMapFromRaw(json['sourceMetadata']),
      citations: _citationsFromRaw(json['citations']),
      sourceArtifactId: json['sourceArtifactId']?.toString(),
      generationRecordId: json['generationRecordId']?.toString(),
    );
  }

  static WorkThumbnailType _thumbnailFromRaw(Object? raw) {
    final name = raw?.toString() ?? '';
    for (final value in WorkThumbnailType.values) {
      if (value.name == name) return value;
    }
    return WorkThumbnailType.book;
  }

  static List<String> _stringListFromRaw(Object? raw) {
    if (raw is List) {
      return raw
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const <String>[];
  }

  static Map<String, String> _stringMapFromRaw(Object? raw) {
    if (raw is Map) {
      return raw.map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      );
    }
    return const <String, String>{};
  }

  static List<SourceCitation> _citationsFromRaw(Object? raw) {
    if (raw is! List) return const <SourceCitation>[];
    return raw
        .whereType<Map>()
        .map((entry) => SourceCitation.fromJson(
              entry.map(
                (key, value) => MapEntry(key.toString(), value),
              ),
            ))
        .where((citation) => citation.snippet.trim().isNotEmpty)
        .toList();
  }

  static String _resolvedTitle(Object? raw) {
    final value = raw?.toString().trim() ?? '';
    return value.isEmpty ? 'Untitled note' : value;
  }

  static String _fallbackId() =>
      'note_${DateTime.now().microsecondsSinceEpoch}';
}

class LibraryStore {
  LibraryStore._({
    StudyRepository? repository,
  }) : _repository = repository ?? StudyRepository.instance;

  static final LibraryStore instance = LibraryStore._();

  static const String allNotesId = 'all_notes';
  static const String _legacyPrefsWorksKey = 'library_works_v2';
  static const String _seedBootstrapCompletedKey =
      'library_seed_bootstrap_completed_v1';

  final StudyRepository _repository;

  final ValueNotifier<List<LibraryWork>> worksNotifier =
      ValueNotifier<List<LibraryWork>>(const <LibraryWork>[]);

  bool _initialized = false;
  Future<void>? _pendingInitialization;

  List<LibraryWork> get works => worksNotifier.value;

  Future<void> ensureInitialized() {
    if (_initialized) return Future<void>.value();
    _pendingInitialization ??= _load();
    return _pendingInitialization!;
  }

  @visibleForTesting
  Future<void> resetForTesting() => clearLocalData();

  Future<void> resetScopedSession() async {
    final pending = _pendingInitialization;
    if (pending != null) {
      try {
        await pending;
      } catch (_) {
        // Ignore pending load failures while switching storage scopes.
      }
    }
    _initialized = false;
    _pendingInitialization = null;
    await StudyDatabase.instance.close();
    worksNotifier.value = const <LibraryWork>[];
  }

  Future<void> clearLocalData() async {
    final pending = _pendingInitialization;
    if (pending != null) {
      try {
        await pending;
      } catch (_) {
        // Ignore initialization failures in tests and reset to a clean state.
      }
    }
    _initialized = false;
    _pendingInitialization = null;
    await StudyDatabase.instance.deleteDatabaseFile();
    final prefs = await SharedPreferences.getInstance();
    final scoped = await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );
    await scoped.remove(_legacyPrefsWorksKey);
    await scoped.remove(_seedBootstrapCompletedKey);
    worksNotifier.value = const <LibraryWork>[];
  }

  Future<void> refreshFromRepository() async {
    final loaded = await _repository.loadLibraryNotes();
    worksNotifier.value = loaded.map(LibraryWork.fromDatabaseMap).toList();
  }

  Future<LibraryWork> addGeneratedWork({
    required String title,
    required String source,
    String seedText = '',
    String? transcript,
    String? editableBody,
    String summary = '',
    List<String> keyPoints = const <String>[],
    Map<String, String> sourceMetadata = const <String, String>{},
    List<SourceCitation> citations = const <SourceCitation>[],
    String? sourceArtifactId,
    String? generationRecordId,
    WorkThumbnailType thumbnailType = WorkThumbnailType.book,
    String folderId = allNotesId,
  }) async {
    await ensureInitialized();

    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Title must not be empty');
    }

    final normalizedTitle = cleanTitle.length > 80
        ? '${cleanTitle.substring(0, 77).trimRight()}...'
        : cleanTitle;
    final note = LibraryWork(
      id: 'note_${DateTime.now().microsecondsSinceEpoch}',
      title: normalizedTitle,
      dateTime: DateTime.now(),
      thumbnailType: thumbnailType,
      playable: true,
      folderId: folderId,
      source: source,
      transcript: _resolvedTranscript(
        transcript,
        seedText: seedText,
        source: source,
        title: normalizedTitle,
      ),
      editableBody: _resolvedBody(
        editableBody,
        seedText: seedText,
        source: source,
        title: normalizedTitle,
      ),
      summary: summary.trim(),
      keyPoints: keyPoints
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
      sourceMetadata: Map<String, String>.from(sourceMetadata),
      citations: citations
          .where((item) => item.snippet.trim().isNotEmpty)
          .toList(growable: false),
      sourceArtifactId: sourceArtifactId,
      generationRecordId: generationRecordId,
    );

    await _repository.insertLibraryNote(note.toDatabaseMap(), index: 0);
    try {
      await StudyActivityService.instance
          .logNoteCreated(note)
          .timeout(const Duration(milliseconds: 600));
    } catch (_) {
      // Analytics must not block note creation.
    }
    worksNotifier.value = [note, ...worksNotifier.value];
    FirestoreSyncBus.instance.notifyLocalMutation();
    return note;
  }

  Future<void> updateWork(LibraryWork updated) async {
    await ensureInitialized();
    final current = List<LibraryWork>.from(worksNotifier.value);
    final index = current.indexWhere((item) => item.id == updated.id);
    if (index < 0) return;
    await _repository.updateLibraryNote(updated.toDatabaseMap());
    current[index] = updated;
    worksNotifier.value = current;
    FirestoreSyncBus.instance.notifyLocalMutation();
  }

  Future<void> deleteWork(String id) async {
    await ensureInitialized();
    final current = List<LibraryWork>.from(worksNotifier.value);
    final next = current.where((item) => item.id != id).toList();
    if (next.length == current.length) return;
    worksNotifier.value = next;
    try {
      await _repository.deleteLibraryNote(id);
      FirestoreSyncBus.instance.notifyLocalMutation();
    } catch (_) {
      worksNotifier.value = current;
      rethrow;
    }
  }

  Future<void> insertWorkAt(int index, LibraryWork work) async {
    await ensureInitialized();
    final current = List<LibraryWork>.from(worksNotifier.value);
    final safeIndex = index.clamp(0, current.length);
    await _repository.insertLibraryNote(work.toDatabaseMap(), index: safeIndex);
    current.insert(safeIndex, work);
    worksNotifier.value = current;
    FirestoreSyncBus.instance.notifyLocalMutation();
  }

  Future<void> moveWorksFromFolder({
    required String fromFolderId,
    String toFolderId = allNotesId,
  }) async {
    await ensureInitialized();
    if (fromFolderId == toFolderId) return;
    await _repository.reassignLibraryNotesFolder(
      fromFolderId: fromFolderId,
      toFolderId: toFolderId,
    );
    final updated = worksNotifier.value
        .map(
          (work) => work.folderId == fromFolderId
              ? work.copyWith(folderId: toFolderId)
              : work,
        )
        .toList(growable: false);
    worksNotifier.value = updated;
    FirestoreSyncBus.instance.notifyLocalMutation();
  }

  Future<void> _load() async {
    final hasNotes = await _repository.hasLibraryNotes();
    if (hasNotes) {
      final loaded = await _repository.loadLibraryNotes();
      worksNotifier.value = loaded.map(LibraryWork.fromDatabaseMap).toList();
      await _markSeedBootstrapCompleted();
      _initialized = true;
      return;
    }

    final initialWorks = await _loadInitialWorks();
    worksNotifier.value = initialWorks;
    await _repository.replaceLibraryNotes(
      initialWorks.map((item) => item.toDatabaseMap()).toList(),
    );
    _initialized = true;
  }

  Future<List<LibraryWork>> _loadInitialWorks() async {
    final prefs = await SharedPreferences.getInstance();
    final scoped = await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );
    final legacyWorks = await _loadLegacyWorks(scoped);
    if (legacyWorks.isNotEmpty) {
      await _markSeedBootstrapCompleted(scopedPrefs: scoped);
      return legacyWorks;
    }

    final bootstrapCompleted =
        await scoped.getBool(_seedBootstrapCompletedKey) ?? false;
    final initialWorks = bootstrapCompleted
        ? const <LibraryWork>[]
        : List<LibraryWork>.from(_defaultLibraryWorks);
    await _markSeedBootstrapCompleted(scopedPrefs: scoped);
    return initialWorks;
  }

  Future<List<LibraryWork>> _loadLegacyWorks(
      UserScopedPreferences prefs) async {
    final raw = await prefs.getString(_legacyPrefsWorksKey);
    if (raw == null || raw.trim().isEmpty) {
      return const <LibraryWork>[];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) throw const FormatException('Expected list');
      final loaded = decoded
          .whereType<Map>()
          .map(
            (item) => LibraryWork.fromJson(
              item.map(
                (key, value) => MapEntry(key.toString(), value),
              ),
            ),
          )
          .toList();
      if (loaded.isNotEmpty) {
        return loaded;
      }
    } catch (_) {
      // Ignore invalid legacy payloads and fall back to the first-launch rules.
    }

    return const <LibraryWork>[];
  }

  Future<void> _markSeedBootstrapCompleted({
    UserScopedPreferences? scopedPrefs,
  }) async {
    final resolvedPrefs = scopedPrefs ??
        await UserScopedPreferences.forCurrentUser(
          preferences: await SharedPreferences.getInstance(),
        );
    await resolvedPrefs.setBool(_seedBootstrapCompletedKey, true);
  }

  static String _buildTranscript(
    String seedText, {
    required String source,
    required String title,
  }) {
    final seed = seedText.trim();
    if (seed.isEmpty) {
      return 'Generated from $source for "$title".';
    }
    return 'Source: $source\n\n$seed';
  }

  static String _buildBody(
    String seedText, {
    required String source,
    required String title,
  }) {
    final cleanedSeed = seedText.trim().replaceAll(RegExp(r'\s+'), ' ');
    final basis = cleanedSeed.isEmpty
        ? 'This note was generated from $source.'
        : cleanedSeed;
    return [
      title,
      '',
      'Generated from: $source',
      '',
      'Summary',
      basis,
      '',
      'Feynman rewrite',
      'This topic is explained in simpler language so it is easier to review later.',
    ].join('\n');
  }

  static String _resolvedTranscript(
    String? transcript, {
    required String seedText,
    required String source,
    required String title,
  }) {
    final value = transcript?.trim() ?? '';
    if (value.isNotEmpty) return value;
    return _buildTranscript(seedText, source: source, title: title);
  }

  static String _resolvedBody(
    String? editableBody, {
    required String seedText,
    required String source,
    required String title,
  }) {
    final value = editableBody?.trim() ?? '';
    if (value.isNotEmpty) return value;
    return _buildBody(seedText, source: source, title: title);
  }
}

final List<LibraryWork> _defaultLibraryWorks = [
  LibraryWork(
    id: 'seed_hyperboard',
    title: 'HyperBoard Gelistirici Rehberi',
    dateTime: DateTime.utc(2026, 3, 5, 1, 55),
    thumbnailType: WorkThumbnailType.book,
    playable: true,
    folderId: LibraryStore.allNotesId,
    source: 'Example Library',
    transcript:
        'This guide explains the HyperBoard developer setup, architecture, and usage flow for contributors.',
    editableBody:
        'HyperBoard developer guide covers setup steps, architectural decisions, and common development workflows for contributors.',
    summary: 'A seeded note that explains contributor setup and architecture.',
    keyPoints: [
      'Project setup steps for contributors',
      'Architecture and workflow overview',
      'Development conventions and usage flow',
    ],
    citations: [
      const SourceCitation(
        label: 'Example Library',
        snippet:
            'This guide explains the HyperBoard developer setup, architecture, and usage flow for contributors.',
      ),
    ],
  ),
  LibraryWork(
    id: 'seed_welcome',
    title: 'Welcome to Feynman AI: Your Study and Work Companion',
    dateTime: DateTime.utc(2024, 11, 9, 21, 8),
    thumbnailType: WorkThumbnailType.emoji,
    playable: true,
    folderId: LibraryStore.allNotesId,
    source: 'Example Library',
    transcript:
        'Welcome to Feynman AI. This transcript explains how AI converts recordings, podcasts and PDFs into concise notes, flashcards, and quizzes.',
    editableBody:
        'Feynman AI converts recordings, podcasts, videos, and PDFs into clearer study notes so users can review complex topics faster.',
    summary:
        'A seeded onboarding note that introduces AI note generation from multiple sources.',
    keyPoints: [
      'AI converts long-form content into notes',
      'Multiple source types feed one study workflow',
      'Flashcards and quizzes follow the generated note',
    ],
    citations: [
      const SourceCitation(
        label: 'Example Library',
        snippet:
            'This transcript explains how AI converts recordings, podcasts and PDFs into concise notes, flashcards, and quizzes.',
      ),
    ],
  ),
];

final ValueNotifier<List<LibraryWork>> libraryWorksNotifier =
    LibraryStore.instance.worksNotifier;

Future<LibraryWork> addGeneratedLibraryWork({
  required String title,
  required String source,
  String seedText = '',
  String? transcript,
  String? editableBody,
  String summary = '',
  List<String> keyPoints = const <String>[],
  Map<String, String> sourceMetadata = const <String, String>{},
  List<SourceCitation> citations = const <SourceCitation>[],
  String? sourceArtifactId,
  String? generationRecordId,
  WorkThumbnailType thumbnailType = WorkThumbnailType.book,
  String folderId = LibraryStore.allNotesId,
}) {
  return LibraryStore.instance.addGeneratedWork(
    title: title,
    source: source,
    seedText: seedText,
    transcript: transcript,
    editableBody: editableBody,
    summary: summary,
    keyPoints: keyPoints,
    sourceMetadata: sourceMetadata,
    citations: citations,
    sourceArtifactId: sourceArtifactId,
    generationRecordId: generationRecordId,
    thumbnailType: thumbnailType,
    folderId: folderId,
  );
}
