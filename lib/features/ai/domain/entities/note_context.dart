import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';

@immutable
class NoteContext {
  const NoteContext({
    required this.noteId,
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.noteBody,
    this.transcript,
  });

  final String noteId;
  final String title;
  final String summary;
  final List<String> keyPoints;
  final String noteBody;
  final String? transcript;

  static const int _maxBodyLength = 2400;

  String toPromptContext() {
    final buffer = StringBuffer();
    buffer.writeln('=== NOTE: $title ===');
    if (summary.isNotEmpty) {
      buffer.writeln('SUMMARY: $summary');
    }
    if (keyPoints.isNotEmpty) {
      buffer.writeln('KEY POINTS:');
      for (final point in keyPoints) {
        buffer.writeln('- $point');
      }
    }
    buffer.writeln('FULL NOTE:');
    final body =
        noteBody.length > _maxBodyLength ? noteBody.substring(0, _maxBodyLength) : noteBody;
    buffer.write(body);
    return buffer.toString();
  }

  factory NoteContext.fromLibraryWork(LibraryWork note) {
    return NoteContext(
      noteId: note.id,
      title: note.title,
      summary: note.summary,
      keyPoints: note.keyPoints,
      noteBody: note.editableBody,
      transcript: note.transcript.trim().isEmpty ? null : note.transcript,
    );
  }

  NoteContext copyWith({
    String? noteId,
    String? title,
    String? summary,
    List<String>? keyPoints,
    String? noteBody,
    String? transcript,
  }) {
    return NoteContext(
      noteId: noteId ?? this.noteId,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      keyPoints: keyPoints ?? this.keyPoints,
      noteBody: noteBody ?? this.noteBody,
      transcript: transcript ?? this.transcript,
    );
  }
}
