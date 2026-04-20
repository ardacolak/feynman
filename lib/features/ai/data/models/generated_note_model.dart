class GeneratedNotePayloadModel {
  const GeneratedNotePayloadModel({
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.noteBody,
  });

  final String title;
  final String summary;
  final List<String> keyPoints;
  final String noteBody;

  factory GeneratedNotePayloadModel.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['key_points'];
    final keyPoints = rawPoints is List
        ? rawPoints
            .map((e) => e.toString().trim())
            .where((s) => s.isNotEmpty)
            .toList(growable: false)
        : const <String>[];

    return GeneratedNotePayloadModel(
      title: json['title']?.toString().trim() ?? '',
      summary: json['summary']?.toString().trim() ?? '',
      keyPoints: keyPoints,
      noteBody: json['note_body']?.toString().trim() ?? '',
    );
  }
}
