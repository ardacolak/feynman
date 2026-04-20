import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/app/security/ai/ai_request_guard.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';

void main() {
  group('AiRequestGuard', () {
    test('rejects empty input', () {
      expect(
        () => const AiRequestGuard().validateInput(
          '   ',
          AiDefaults.config(),
        ),
        throwsA(isA<AiInputTooLargeFailure>()),
      );
    });

    test('rejects oversized input unless truncation is allowed', () {
      final config = AiDefaults.config().copyWith(maxInputChars: 5);
      expect(
        () => const AiRequestGuard().validateInput('123456', config),
        throwsA(isA<AiInputTooLargeFailure>()),
      );

      final truncated = const AiRequestGuard().validateInput(
        '123456',
        config,
        allowTruncate: true,
      );
      expect(truncated, '12345');
    });
  });
}
