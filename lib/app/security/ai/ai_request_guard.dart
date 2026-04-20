import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';

class AiRequestGuard {
  const AiRequestGuard();

  String validateInput(
    String input,
    AiConfig config, {
    bool allowTruncate = false,
  }) {
    final normalized = input.trim();
    if (normalized.isEmpty) {
      throw const AiInputTooLargeFailure('AI needs some text to work with.');
    }
    if (normalized.length <= config.maxInputChars) {
      return normalized;
    }
    if (!allowTruncate) {
      throw AiInputTooLargeFailure(
        'This text is too long for AI. Keep it under '
        '${config.maxInputChars} characters.',
      );
    }
    return normalized.substring(0, config.maxInputChars).trimRight();
  }
}
