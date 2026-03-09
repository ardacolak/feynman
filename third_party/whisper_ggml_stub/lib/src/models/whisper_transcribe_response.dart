class WhisperTranscribeResponse {
  const WhisperTranscribeResponse({
    required this.type,
    required this.text,
    required this.segments,
  });

  final String type;
  final String text;
  final List<WhisperTranscribeSegment>? segments;
}

class WhisperTranscribeSegment {
  const WhisperTranscribeSegment();
}
