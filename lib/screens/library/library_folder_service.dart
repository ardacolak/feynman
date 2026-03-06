import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LibraryFolderService {
  static const String _prefsCustomFoldersKey = 'library_custom_folders_v1';
  static const String _prefsSelectedFolderKey = 'library_selected_folder_v1';

  static Future<List<String>> loadCustomFolderNames() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = await _readRawFolderNames(prefs);
    final seen = <String>{'all notes'};
    final result = <String>[];
    for (final item in raw) {
      final name = item.trim();
      if (name.isEmpty) continue;
      final lower = name.toLowerCase();
      if (lower == 'all notes' || seen.contains(lower)) continue;
      seen.add(lower);
      result.add(name);
    }
    return result;
  }

  static Future<List<String>> _readRawFolderNames(
    SharedPreferences prefs,
  ) async {
    final list = prefs.getStringList(_prefsCustomFoldersKey);
    if (list != null) return list;

    final rawString = prefs.getString(_prefsCustomFoldersKey);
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
        return decoded.whereType<String>().toList();
      }
    } catch (_) {
      return <String>[];
    }
    return <String>[];
  }

  static Future<void> saveCustomFolderNames(List<String> names) async {
    final prefs = await SharedPreferences.getInstance();
    final seen = <String>{'all notes'};
    final normalized = <String>[];
    for (final item in names) {
      final name = item.trim();
      if (name.isEmpty) continue;
      final lower = name.toLowerCase();
      if (lower == 'all notes' || seen.contains(lower)) continue;
      seen.add(lower);
      normalized.add(name);
    }
    await prefs.setStringList(_prefsCustomFoldersKey, normalized);
  }

  static Future<bool> createFolder(String rawName) async {
    final name = rawName.trim();
    if (name.isEmpty || name.length > 25) return false;
    if (name.toLowerCase() == 'all notes') return false;

    final names = await loadCustomFolderNames();
    final exists = names.any((e) => e.toLowerCase() == name.toLowerCase());
    if (exists) return false;

    await saveCustomFolderNames(<String>[...names, name]);
    return true;
  }

  static Future<bool> renameFolder({
    required String fromName,
    required String toName,
  }) async {
    final oldName = fromName.trim();
    final newName = toName.trim();
    if (oldName.isEmpty || newName.isEmpty || newName.length > 25) {
      return false;
    }
    if (newName.toLowerCase() == 'all notes') return false;

    final names = await loadCustomFolderNames();
    final index = names.indexWhere(
      (e) => e.toLowerCase() == oldName.toLowerCase(),
    );
    if (index < 0) return false;
    final duplicate = names.any(
      (e) => e.toLowerCase() == newName.toLowerCase() && e != names[index],
    );
    if (duplicate) return false;
    names[index] = newName;
    await saveCustomFolderNames(names);
    return true;
  }

  static Future<bool> deleteFolder(String name) async {
    final clean = name.trim();
    if (clean.isEmpty || clean.toLowerCase() == 'all notes') return false;
    final names = await loadCustomFolderNames();
    final updated =
        names.where((e) => e.toLowerCase() != clean.toLowerCase()).toList();
    if (updated.length == names.length) return false;
    await saveCustomFolderNames(updated);
    return true;
  }

  static Future<String> loadSelectedFolderId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefsSelectedFolderKey) ?? 'all_notes';
  }

  static Future<void> saveSelectedFolderId(String folderId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsSelectedFolderKey, folderId);
  }
}
