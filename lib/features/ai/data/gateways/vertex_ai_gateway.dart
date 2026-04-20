import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/firebase_ai_gateway.dart';

class VertexAiGateway implements AiGateway {
  VertexAiGateway({
    FirebaseAiGateway? delegate,
  }) : _delegate = delegate ?? FirebaseAiGateway();

  final FirebaseAiGateway _delegate;

  @override
  Future<AiGatewayResponse> generateText(AiGatewayRequest request) {
    return _delegate.generateText(_forceVertex(request));
  }

  @override
  Future<AiGatewayResponse> generateStructured(AiGatewayRequest request) {
    return _delegate.generateStructured(_forceVertex(request));
  }

  @override
  Stream<String> streamText(AiGatewayRequest request) {
    return _delegate.streamText(_forceVertex(request));
  }

  AiGatewayRequest _forceVertex(AiGatewayRequest request) {
    return AiGatewayRequest(
      model: request.model,
      backend: 'vertex',
      location: request.location,
      systemInstruction: request.systemInstruction,
      prompt: request.prompt,
      temperature: request.temperature,
      maxOutputTokens: request.maxOutputTokens,
      timeout: request.timeout,
      responseMimeType: request.responseMimeType,
      responseJsonSchema: request.responseJsonSchema,
    );
  }
}
