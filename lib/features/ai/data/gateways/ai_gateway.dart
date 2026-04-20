import 'dart:async';

class AiGatewayRequest {
  const AiGatewayRequest({
    required this.model,
    required this.backend,
    required this.location,
    required this.systemInstruction,
    required this.prompt,
    required this.temperature,
    required this.maxOutputTokens,
    required this.timeout,
    this.responseMimeType,
    this.responseJsonSchema,
  });

  final String model;
  final String backend;
  final String location;
  final String systemInstruction;
  final String prompt;
  final double temperature;
  final int maxOutputTokens;
  final Duration timeout;
  final String? responseMimeType;
  final Map<String, Object?>? responseJsonSchema;
}

class AiGatewayResponse {
  const AiGatewayResponse({
    required this.text,
    this.promptTokenCount,
    this.candidatesTokenCount,
    this.totalTokenCount,
  });

  final String? text;
  final int? promptTokenCount;
  final int? candidatesTokenCount;
  final int? totalTokenCount;
}

abstract class AiGateway {
  Future<AiGatewayResponse> generateText(AiGatewayRequest request);

  Future<AiGatewayResponse> generateStructured(AiGatewayRequest request);

  Stream<String> streamText(AiGatewayRequest request) {
    throw UnimplementedError('Streaming is intentionally not enabled yet.');
  }
}
