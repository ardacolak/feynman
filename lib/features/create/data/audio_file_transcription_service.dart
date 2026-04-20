import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/app_environment.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_language.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:whisper_ggml/whisper_ggml.dart';

class AudioFileTranscriptionResult {
  final String transcript;
  final String modelName;
  final String languageCode;
  final Duration processingTime;

  const AudioFileTranscriptionResult({
    required this.transcript,
    required this.modelName,
    required this.languageCode,
    required this.processingTime,
  });
}

class AudioFileTranscriptionService {
  AudioFileTranscriptionService({
    WhisperController? controller,
    WhisperModel model = WhisperModel.tiny,
  })  : _controller = controller ?? WhisperController(),
        _model = model;

  static final AudioFileTranscriptionService instance =
      AudioFileTranscriptionService();

  final WhisperController _controller;
  final WhisperModel _model;

  Future<void>? _prepareFuture;
  bool _modelReady = false;

  bool get supportsOnDeviceTranscription {
    if (!AppEnvironment.shouldExposeCreateFlow(
      GenerationInputType.uploadedAudio,
    )) {
      return false;
    }
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
  }

  String get modelName => _model.modelName;

  Future<void> ensureModelReady() async {
    if (!supportsOnDeviceTranscription) {
      throw const GenerationFailureException(
        'Uploaded audio transcription is not available in this build.',
      );
    }
    if (_modelReady) return;
    _prepareFuture ??= _downloadModel();
    try {
      await _prepareFuture;
      _modelReady = true;
    } finally {
      _prepareFuture = null;
    }
  }

  Future<AudioFileTranscriptionResult> transcribe({
    required String audioPath,
    required String outputLanguage,
  }) async {
    if (!supportsOnDeviceTranscription) {
      throw const GenerationFailureException(
        'On-device audio transcription is not supported on this platform.',
      );
    }

    final trimmedPath = audioPath.trim();
    if (trimmedPath.isEmpty) {
      throw const GenerationFailureException(
        'No audio file path was provided for transcription.',
      );
    }

    final file = File(trimmedPath);
    if (!await file.exists()) {
      throw const GenerationFailureException(
        'The selected audio file could not be found on this device.',
      );
    }

    await ensureModelReady();

    final languageCode = _languageCodeFor(outputLanguage);
    final result = await _controller.transcribe(
      model: _model,
      audioPath: trimmedPath,
      lang: languageCode,
    );
    final transcript = result?.transcription.text.trim() ?? '';
    if (transcript.isEmpty ||
        transcript.toLowerCase() ==
            'transcription is unavailable in this build.') {
      throw const GenerationFailureException(
        'Audio transcription did not return any text.',
      );
    }

    return AudioFileTranscriptionResult(
      transcript: transcript,
      modelName: _model.modelName,
      languageCode: languageCode,
      processingTime: result?.time ?? Duration.zero,
    );
  }

  Future<void> _downloadModel() async {
    try {
      await _controller.downloadModel(_model);
    } catch (_) {
      throw const GenerationFailureException(
        'Speech model download failed. Check your internet connection and try again.',
      );
    }
  }
}

String _languageCodeFor(String language) {
  return normalizeGenerationLanguageCode(language);
}
