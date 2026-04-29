import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/storage/cloud/firestore_sync_bus.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';
import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

class PersistedLibraryFolder {
  final String id;
  final String name;
  final DateTime createdAt;

  const PersistedLibraryFolder({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  Map<String, String> toJson() {
    return <String, String>{
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PersistedLibraryFolder.fromJson(Map<String, dynamic> json) {
    return PersistedLibraryFolder(
      id: json['id']?.toString().trim() ?? '',
      name: json['name']?.toString().trim() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  PersistedLibraryFolder copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
  }) {
    return PersistedLibraryFolder(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class LibraryFolderService {
  static const String _prefsCustomFoldersKey = 'library_custom_folders_v2';
  static const String _legacyPrefsCustomFoldersKey =
      'library_custom_folders_v1';
  static const String _prefsSelectedFolderKey = 'library_selected_folder_v1';

  static final ValueNotifier<int> revisionNotifier = ValueNotifier<int>(0);
  static final StudyRepository _repository = StudyRepository.instance;

  static Future<List<PersistedLibraryFolder>> loadCustomFolders() async {
    await _migratePrefsToSqliteIfNeeded();
    final rows = await _repository.loadLibraryFolders();
    return rows.map(_folderFromRow).toList(growable: false);
  }

  static Future<void> saveCustomFolders(
    List<PersistedLibraryFolder> folders,
  ) async {
    await _migratePrefsToSqliteIfNeeded();
    final normalized = _normalizeFolders(folders);
    final current = await loadCustomFolders();
    if (_sameFolders(current, normalized)) return;

    await _repository.replaceLibraryFolders(
      normalized.map(_folderToRow).toList(growable: false),
    );
    notifyFoldersChanged();
    FirestoreSyncBus.instance.notifyLocalMutation();
  }

  static Future<bool> createFolder(String rawName) async {
    final name = rawName.trim();
    if (name.isEmpty || name.length > 25) return false;
    if (name.toLowerCase() == 'all notes') return false;

    final folders = await loadCustomFolders();
    final exists =
        folders.any((entry) => entry.name.toLowerCase() == name.toLowerCase());
    if (exists) return false;

    await saveCustomFolders(
      <PersistedLibraryFolder>[
        ...folders,
        PersistedLibraryFolder(
          id: newFolderId(name),
          name: name,
          createdAt: DateTime.now(),
        ),
      ],
    );
    return true;
  }

  static Future<bool> renameFolder({
    required String id,
    required String toName,
  }) async {
    final folderId = id.trim();
    final newName = toName.trim();
    if (folderId.isEmpty || newName.isEmpty || newName.length > 25) {
      return false;
    }
    if (newName.toLowerCase() == 'all notes') return false;

    final folders = await loadCustomFolders();
    final index = folders.indexWhere((entry) => entry.id == folderId);
    if (index < 0) return false;
    final duplicate = folders.any(
      (entry) =>
          entry.id != folderId &&
          entry.name.toLowerCase() == newName.toLowerCase(),
    );
    if (duplicate) return false;

    final updated = List<PersistedLibraryFolder>.from(folders);
    updated[index] = updated[index].copyWith(name: newName);
    await saveCustomFolders(updated);
    return true;
  }

  static Future<bool> deleteFolder(String id) async {
    final folderId = id.trim();
    if (folderId.isEmpty || folderId == 'all_notes') return false;
    await _migratePrefsToSqliteIfNeeded();
    final folders = await loadCustomFolders();
    final exists = folders.any((entry) => entry.id == folderId);
    if (!exists) return false;
    await _repository.softDeleteLibraryFolder(folderId);
    notifyFoldersChanged();
    FirestoreSyncBus.instance.notifyLocalMutation();
    return true;
  }

  static Future<String> loadSelectedFolderId() async {
    await _migratePrefsToSqliteIfNeeded();
    return await _repository.loadLibraryStateValue(
          StudyRepository.selectedFolderStateKey,
        ) ??
        'all_notes';
  }

  static Future<void> saveSelectedFolderId(String folderId) async {
    await _migratePrefsToSqliteIfNeeded();
    final current = await _repository.loadLibraryStateValue(
      StudyRepository.selectedFolderStateKey,
    );
    if (current == folderId) return;
    await _repository.saveLibraryStateValue(
      StudyRepository.selectedFolderStateKey,
      folderId,
    );
  }

  static void notifyFoldersChanged() {
    revisionNotifier.value = revisionNotifier.value + 1;
  }

  static Future<void> _migratePrefsToSqliteIfNeeded() async {
    final migrationMarker = await _repository.loadLibraryStateValue(
      StudyRepository.folderPrefsMigratedStateKey,
    );
    if (migrationMarker == 'done') return;

    final prefs = await SharedPreferences.getInstance();
    final scoped = await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );

    final existingFolders =
        await _repository.loadLibraryFolders(includeDeleted: true);
    if (existingFolders.isEmpty) {
      final structured = await _readStructuredFolders(scoped);
      final folders = structured ??
          _normalizeLegacyNames(await _readLegacyFolderNames(scoped))
              .map(
                (name) => PersistedLibraryFolder(
                  id: legacyFolderId(name),
                  name: name,
                  createdAt: DateTime.now(),
                ),
              )
              .toList(growable: false);
      if (folders.isNotEmpty) {
        await _repository.replaceLibraryFolders(
          folders.map(_folderToRow).toList(growable: false),
        );
      }
    }

    final existingSelected = await _repository.loadLibraryStateValue(
      StudyRepository.selectedFolderStateKey,
    );
    if (existingSelected == null || existingSelected.isEmpty) {
      final selected = await scoped.getString(_prefsSelectedFolderKey);
      if (selected != null && selected.trim().isNotEmpty) {
        await _repository.saveLibraryStateValue(
          StudyRepository.selectedFolderStateKey,
          selected.trim(),
        );
      }
    }

    await _repository.saveLibraryStateValue(
      StudyRepository.folderPrefsMigratedStateKey,
      'done',
    );
  }

  static Future<List<PersistedLibraryFolder>?> _readStructuredFolders(
    UserScopedPreferences prefs,
  ) async {
    final raw = await prefs.getString(_prefsCustomFoldersKey);
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return _normalizeFolders(
        decoded
            .whereType<Map>()
            .map(
              (entry) => PersistedLibraryFolder.fromJson(
                entry.map((key, value) => MapEntry(key.toString(), value)),
              ),
            )
            .toList(growable: false),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<List<String>> _readLegacyFolderNames(
    UserScopedPreferences prefs,
  ) async {
    final list = await prefs.getStringList(_legacyPrefsCustomFoldersKey);
    if (list != null) {
      return _normalizeLegacyNames(list);
    }

    final rawString = await prefs.getString(_legacyPrefsCustomFoldersKey);
    if (rawString == null || rawString.trim().isEmpty) return <String>[];

    const legacyPrefixText = 'This is the prefix for a list.';
    const legacyPrefixB64 = 'VGhpcyBpcyB0aGUgcHJlZml4IGZvciBhIGxpc3Qu!';

    var payload = rawString.trim();
    if (payload.startsWith(legacyPrefixB64)) {
      payload = payload.substring(legacyPrefixB64.length);
    } else if (payload.startsWith(legacyPrefixText)) {
      payload = payload.substring(legacyPrefixText.length);
    }

    try {
      final decoded = jsonDecode(payload);
      if (decoded is List) {
        return _normalizeLegacyNames(decoded.whereType<String>());
      }
    } catch (_) {
      return <String>[];
    }
    return <String>[];
  }

  static List<String> _normalizeLegacyNames(Iterable<String> names) {
    final seen = <String>{'all notes'};
    final result = <String>[];
    for (final item in names) {
      final name = item.trim();
      if (name.isEmpty) continue;
      final lower = name.toLowerCase();
      if (lower == 'all notes' || seen.contains(lower)) continue;
      seen.add(lower);
      result.add(name);
    }
    return result;
  }

  static List<PersistedLibraryFolder> _normalizeFolders(
    Iterable<PersistedLibraryFolder> folders,
  ) {
    final seenIds = <String>{};
    final seenNames = <String>{'all notes'};
    final result = <PersistedLibraryFolder>[];
    for (final folder in folders) {
      final id = folder.id.trim();
      final name = folder.name.trim();
      final lower = name.toLowerCase();
      if (id.isEmpty || name.isEmpty) continue;
      if (lower == 'all notes') continue;
      if (seenIds.contains(id) || seenNames.contains(lower)) continue;
      seenIds.add(id);
      seenNames.add(lower);
      result.add(
        PersistedLibraryFolder(
          id: id,
          name: name,
          createdAt: folder.createdAt,
        ),
      );
    }
    return result;
  }

  static bool _sameFolders(
    List<PersistedLibraryFolder> left,
    List<PersistedLibraryFolder> right,
  ) {
    if (left.length != right.length) return false;
    for (var index = 0; index < left.length; index++) {
      if (left[index].id != right[index].id) return false;
      if (left[index].name != right[index].name) return false;
      if (left[index].createdAt != right[index].createdAt) return false;
    }
    return true;
  }

  static PersistedLibraryFolder _folderFromRow(Map<String, Object?> row) {
    return PersistedLibraryFolder(
      id: row['id']?.toString() ?? '',
      name: row['name']?.toString() ?? '',
      createdAt: DateTime.tryParse(row['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  static Map<String, Object?> _folderToRow(PersistedLibraryFolder folder) {
    return <String, Object?>{
      'id': folder.id,
      'remoteId': folder.id,
      'name': folder.name,
      'createdAt': folder.createdAt.toIso8601String(),
      'updatedAt': folder.createdAt.toIso8601String(),
    };
  }

  static String sanitizeFolderKey(String name) {
    return name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  static String legacyFolderId(String name) {
    final normalized = sanitizeFolderKey(name);
    if (normalized.isEmpty) return 'folder_${_stableHash(name)}';
    return 'folder_$normalized';
  }

  static String newFolderId(String name) {
    final seed = '${DateTime.now().microsecondsSinceEpoch}_${name.trim()}';
    return 'folder_${_stableHash(seed)}';
  }

  static int _stableHash(String input) {
    var hash = 5381;
    for (final code in input.codeUnits) {
      hash = ((hash << 5) + hash) ^ code;
      hash &= 0x7fffffff;
    }
    return hash;
  }
}
