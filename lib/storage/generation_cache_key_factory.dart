import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

class GenerationCacheKeyFactory {
  const GenerationCacheKeyFactory._();

  static String buildSourceHash({
    required GenerationRequest request,
    required IngestedSource source,
  }) {
    final payload = jsonEncode(<String, Object?>{
      'inputType': request.inputType.name,
      'titleHint': _normalizeText(source.titleHint),
      'transcript': _normalizeText(source.transcript),
    });
    return sha256.convert(utf8.encode(payload)).toString();
  }

  static String buildGenerationKey({
    required String sourceHash,
    required String task,
    required String outputLanguage,
    required String model,
    required String promptVersion,
  }) {
    final payload = jsonEncode(<String, String>{
      'sourceHash': sourceHash,
      'task': task.trim(),
      'outputLanguage': outputLanguage.trim().toLowerCase(),
      'model': model.trim(),
      'promptVersion': promptVersion.trim(),
    });
    return sha256.convert(utf8.encode(payload)).toString();
  }

  static String _normalizeText(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  }
}
