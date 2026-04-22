import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';

typedef FirebaseAiTransportRunner = Future<AiGatewayResponse> Function(
  AiGatewayRequest request,
);

class FirebaseAiGateway implements AiGateway {
  FirebaseAiGateway({
    FirebaseAiTransportRunner? requestRunner,
  }) : _requestRunner = requestRunner ?? _defaultRequestRunner;

  final FirebaseAiTransportRunner _requestRunner;

  @override
  Future<AiGatewayResponse> generateText(AiGatewayRequest request) {
    return _run(request);
  }

  @override
  Future<AiGatewayResponse> generateStructured(AiGatewayRequest request) {
    return _run(request);
  }

  @override
  Stream<String> streamText(AiGatewayRequest request) {
    throw UnimplementedError('Streaming is intentionally not enabled yet.');
  }

  Future<AiGatewayResponse> _run(AiGatewayRequest request) async {
    try {
      return await _requestRunner(request).timeout(request.timeout);
    } on TimeoutException {
      throw const AiNetworkFailure('The AI request timed out.');
    } on QuotaExceeded catch (error) {
      throw AiQuotaExceededFailure(error.message);
    } on InvalidApiKey catch (_) {
      throw const AiProviderFailure(
        'Firebase AI rejected the project configuration.',
      );
    } on UnsupportedUserLocation catch (_) {
      throw const AiProviderFailure(
        'Firebase AI is not available in this location.',
      );
    } on ServiceApiNotEnabled catch (error) {
      if (_isAppCheckFailure(error.message)) {
        throw const AiProviderFailure(
          'Firebase AI rejected the App Check token. Refresh or register the App Check debug token for this app, or use Play Integrity for release builds.',
        );
      }
      throw AiProviderFailure(error.message);
    } on FirebaseAIException catch (error) {
      final message = error.message.toLowerCase();
      if (message.contains('timeout') ||
          message.contains('deadline') ||
          message.contains('network') ||
          message.contains('unavailable')) {
        throw AiNetworkFailure(error.message);
      }
      throw AiProviderFailure(error.message);
    } on FirebaseAISdkException catch (error) {
      throw AiProviderFailure(error.message);
    }
  }

  static Future<AiGatewayResponse> _defaultRequestRunner(
    AiGatewayRequest request,
  ) async {
    final model = await AiModelFactory.create(
      modelName: request.model,
      backend: request.backend,
      location: request.location,
      systemInstruction: request.systemInstruction,
    );
    final response = await model.generateContent(
      <Content>[Content.text(request.prompt)],
      generationConfig: AiGenerationConfigFactory.create(request),
    );
    return AiGatewayResponse(
      text: response.text,
      promptTokenCount: response.usageMetadata?.promptTokenCount,
      candidatesTokenCount: response.usageMetadata?.candidatesTokenCount,
      totalTokenCount: response.usageMetadata?.totalTokenCount,
    );
  }
}

class AiModelFactory {
  AiModelFactory._();

  static Future<GenerativeModel> create({
    required String modelName,
    required String backend,
    required String location,
    required String systemInstruction,
  }) async {
    final app = Firebase.app();
    final auth = FirebaseAuth.instanceFor(app: app);
    final appCheck = _appCheckIfEnabled(app);
    if (appCheck != null) {
      await _refreshAppCheckToken(appCheck);
    }
    final normalizedBackend = backend.trim().toLowerCase();
    final sdk = normalizedBackend == 'vertex'
        ? FirebaseAI.vertexAI(
            app: app,
            appCheck: appCheck,
            auth: auth,
            location: location.trim().isEmpty ? 'us-central1' : location.trim(),
          )
        : FirebaseAI.googleAI(
            app: app,
            appCheck: appCheck,
            auth: auth,
          );
    return sdk.generativeModel(
      model: modelName.trim(),
      systemInstruction: Content.system(systemInstruction),
    );
  }

  static FirebaseAppCheck? _appCheckIfEnabled(FirebaseApp app) {
    const enabled = bool.fromEnvironment(
      'FIREBASE_APP_CHECK_ENABLED',
      defaultValue: false,
    );
    if (!enabled) return null;
    return FirebaseAppCheck.instanceFor(app: app);
  }

  static Future<void> _refreshAppCheckToken(FirebaseAppCheck appCheck) async {
    try {
      final token = await appCheck.getToken(true).timeout(
            const Duration(seconds: 15),
          );
      if ((token ?? '').trim().isEmpty) {
        throw const AiProviderFailure(
          'Firebase App Check returned an empty token before the AI request.',
        );
      }
    } on AiFailure {
      rethrow;
    } catch (error) {
      throw AiProviderFailure(
        'Firebase App Check token refresh failed before the AI request: $error',
      );
    }
  }
}

bool _isAppCheckFailure(String message) {
  final lower = message.toLowerCase();
  return lower.contains('app check') ||
      lower.contains('appcheck') ||
      lower.contains('app attestation') ||
      lower.contains('attestation token');
}

class AiGenerationConfigFactory {
  AiGenerationConfigFactory._();

  static GenerationConfig create(AiGatewayRequest request) {
    return GenerationConfig(
      temperature: request.temperature,
      maxOutputTokens: request.maxOutputTokens,
      responseMimeType: request.responseMimeType,
      responseJsonSchema: request.responseJsonSchema,
    );
  }
}
