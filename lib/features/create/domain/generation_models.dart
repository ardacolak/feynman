import 'dart:typed_data';

enum GenerationInputType {
  text,
  pdf,
  youtube,
  uploadedAudio,
  recordedAudio,
  capturedTextImage,
}

enum GenerationBackendPreference {
  auto,
  localOnly,
  remotePreferred,
}

class GenerationRequest {
  final GenerationInputType inputType;
  final String sourceLabel;
  final String outputLanguage;
  final String text;
  final String? fileName;
  final String? filePath;
  final Uint8List? fileBytes;
  final int? fileSizeBytes;
  final int? pageCount;
  final String? url;
  final String? videoId;
  final Duration? audioDuration;
  final bool hasCapturedImage;
  final GenerationBackendPreference backendPreference;

  const GenerationRequest({
    required this.inputType,
    required this.sourceLabel,
    this.outputLanguage = 'auto',
    this.text = '',
    this.fileName,
    this.filePath,
    this.fileBytes,
    this.fileSizeBytes,
    this.pageCount,
    this.url,
    this.videoId,
    this.audioDuration,
    this.hasCapturedImage = false,
    this.backendPreference = GenerationBackendPreference.auto,
  });
}

class SourceChunk {
  final String id;
  final String label;
  final String text;
  final int? pageStart;
  final int? pageEnd;
  final String kind;
  final String summary;
  final List<String> concepts;
  final List<String> relations;

  const SourceChunk({
    required this.id,
    required this.label,
    required this.text,
    this.pageStart,
    this.pageEnd,
    this.kind = 'semantic',
    this.summary = '',
    this.concepts = const <String>[],
    this.relations = const <String>[],
  });

  String get pageLabel {
    final start = pageStart;
    final end = pageEnd;
    if (start == null && end == null) return '';
    if (start != null && end != null && start != end) {
      return 'p. $start-$end';
    }
    return 'p. ${start ?? end}';
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'label': label,
      'text': text,
      'pageStart': pageStart,
      'pageEnd': pageEnd,
      'kind': kind,
      'summary': summary,
      'concepts': concepts,
      'relations': relations,
    };
  }

  factory SourceChunk.fromJson(Map<String, dynamic> json) {
    return SourceChunk(
      id: json['id']?.toString() ?? 'chunk_missing',
      label: json['label']?.toString() ?? 'Chunk',
      text: json['text']?.toString() ?? '',
      pageStart: _intFromJson(json['pageStart'] ?? json['page_start']),
      pageEnd: _intFromJson(json['pageEnd'] ?? json['page_end']),
      kind: json['kind']?.toString() ?? 'semantic',
      summary: json['summary']?.toString() ?? '',
      concepts: _stringListFromJson(json['concepts']),
      relations: _stringListFromJson(json['relations']),
    );
  }

  static int? _intFromJson(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '');
  }

  static List<String> _stringListFromJson(Object? raw) {
    if (raw is! List) return const <String>[];
    return raw
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
}

class SourceCitation {
  final String label;
  final String snippet;

  const SourceCitation({
    required this.label,
    required this.snippet,
  });

  Map<String, String> toJson() {
    return <String, String>{
      'label': label,
      'snippet': snippet,
    };
  }

  factory SourceCitation.fromJson(Map<String, dynamic> json) {
    return SourceCitation(
      label: json['label']?.toString() ?? 'Reference',
      snippet: json['snippet']?.toString() ?? '',
    );
  }
}

class GenerationResult {
  final String source;
  final String title;
  final String summary;
  final List<String> keyPoints;
  final String transcript;
  final String noteBody;
  final Map<String, String> sourceMetadata;
  final List<SourceCitation> citations;
  final String? sourceArtifactId;
  final String? generationRecordId;

  const GenerationResult({
    required this.source,
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.transcript,
    required this.noteBody,
    this.sourceMetadata = const <String, String>{},
    this.citations = const <SourceCitation>[],
    this.sourceArtifactId,
    this.generationRecordId,
  });

  GenerationResult copyWith({
    String? source,
    String? title,
    String? summary,
    List<String>? keyPoints,
    String? transcript,
    String? noteBody,
    Map<String, String>? sourceMetadata,
    List<SourceCitation>? citations,
    String? sourceArtifactId,
    String? generationRecordId,
  }) {
    return GenerationResult(
      source: source ?? this.source,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      keyPoints: keyPoints ?? this.keyPoints,
      transcript: transcript ?? this.transcript,
      noteBody: noteBody ?? this.noteBody,
      sourceMetadata: sourceMetadata ?? this.sourceMetadata,
      citations: citations ?? this.citations,
      sourceArtifactId: sourceArtifactId ?? this.sourceArtifactId,
      generationRecordId: generationRecordId ?? this.generationRecordId,
    );
  }
}

class TranscriptUnavailableException implements Exception {
  const TranscriptUnavailableException();
}

class GenerationFailureException implements Exception {
  final String message;

  const GenerationFailureException(this.message);

  @override
  String toString() => message;
}
