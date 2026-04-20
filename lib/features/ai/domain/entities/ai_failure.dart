abstract class AiFailure implements Exception {
  const AiFailure(this.message, {this.retryable = false});

  final String message;
  final bool retryable;

  String get userMessage => message;

  @override
  String toString() => message;
}

class AiDisabledFailure extends AiFailure {
  const AiDisabledFailure([super.message = 'AI is not available right now.']);
}

class AiQuotaExceededFailure extends AiFailure {
  const AiQuotaExceededFailure([
    super.message = 'You have reached the AI limit for now.',
  ]);
}

class AiInputTooLargeFailure extends AiFailure {
  const AiInputTooLargeFailure([
    super.message = 'This input is too long for AI processing.',
  ]);
}

class AiNetworkFailure extends AiFailure {
  const AiNetworkFailure([
    super.message = 'The AI request could not reach the network.',
  ]) : super(retryable: true);
}

class AiProviderFailure extends AiFailure {
  const AiProviderFailure([
    super.message = 'The AI provider could not complete the request.',
  ]);
}

class AiParsingFailure extends AiFailure {
  const AiParsingFailure([
    super.message = 'The AI response could not be read safely.',
  ]);
}

class AiUnknownFailure extends AiFailure {
  const AiUnknownFailure([
    super.message = 'The AI request failed.',
  ]);
}
