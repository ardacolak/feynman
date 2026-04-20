import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';

class ProtectedAiGateway implements AiGateway {
  const ProtectedAiGateway();

  @override
  Future<AiGatewayResponse> generateText(AiGatewayRequest request) {
    return _notConfigured();
  }

  @override
  Future<AiGatewayResponse> generateStructured(AiGatewayRequest request) {
    return _notConfigured();
  }

  @override
  Stream<String> streamText(AiGatewayRequest request) {
    throw const AiProviderFailure(
      'Protected AI backend streaming is not implemented yet.',
    );
  }

  Future<AiGatewayResponse> _notConfigured() {
    throw const AiProviderFailure(
      'Protected AI backend is not implemented yet.',
    );
  }
}
