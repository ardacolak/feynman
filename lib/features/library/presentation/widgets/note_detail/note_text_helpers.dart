part of '../../screens/note_detail_screen.dart';

String _resolvedSummary(BuildContext context, LibraryWork note) {
  final summary = note.summary.trim();
  if (summary.isNotEmpty) return summary;

  final bodyLines = note.editableBody
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && line != note.title.trim())
      .where((line) => !line.endsWith(':'))
      .toList();

  if (bodyLines.isEmpty) {
    return context.l10n.noteSummaryEmptyState;
  }

  return bodyLines.take(3).join(' ');
}

List<String> _resolvedKeyPoints(LibraryWork note) {
  if (note.keyPoints.isNotEmpty) {
    return note.keyPoints
        .map((point) => point.trim())
        .where((point) => point.isNotEmpty)
        .toList();
  }

  return note.editableBody
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.startsWith('- '))
      .map((line) => line.substring(2).trim())
      .where((line) => line.isNotEmpty)
      .take(4)
      .toList();
}

String _previewTranscript(String transcript) {
  final normalized = transcript.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (normalized.length <= 240) return normalized;
  return '${normalized.substring(0, 237).trimRight()}...';
}
