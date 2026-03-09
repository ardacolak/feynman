import 'dart:async';

import 'models/whisper_model.dart';
import 'models/whisper_result.dart';
import 'models/whisper_transcribe_response.dart';

class WhisperController {
  Future<void> initModel(WhisperModel model) async {}

  Future<TranscribeResult?> transcribe({
    required WhisperModel model,
    required String audioPath,
    String lang = 'auto',
  }) async {
    final start = DateTime.now();
    await initModel(model);

    await Future<void>.delayed(const Duration(milliseconds: 10));

    return TranscribeResult(
      time: DateTime.now().difference(start),
      transcription: const WhisperTranscribeResponse(
        type: 'stub',
        text: 'Transcription is unavailable in this build.',
        segments: [],
      ),
    );
  }

  Future<String> downloadModel(WhisperModel model) async {
    return 'stub://whisper/${model.modelName}';
  }
}
