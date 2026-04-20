import 'package:ogrenme_ui_clone/features/ai/data/gateways/ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/firebase_ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/protected_ai_gateway.dart';
import 'package:ogrenme_ui_clone/features/ai/data/gateways/vertex_ai_gateway.dart';

class AiGatewayFactory {
  const AiGatewayFactory({
    FirebaseAiGateway? firebaseGateway,
    VertexAiGateway? vertexGateway,
    ProtectedAiGateway? protectedGateway,
  })  : _firebaseGateway = firebaseGateway,
        _vertexGateway = vertexGateway,
        _protectedGateway = protectedGateway;

  final FirebaseAiGateway? _firebaseGateway;
  final VertexAiGateway? _vertexGateway;
  final ProtectedAiGateway? _protectedGateway;

  AiGateway create({required String backend}) {
    switch (backend.trim().toLowerCase()) {
      case 'vertex':
      case 'vertexai':
      case 'vertex_ai':
        return _vertexGateway ??
            VertexAiGateway(delegate: _firebaseGateway ?? FirebaseAiGateway());
      case 'protected':
      case 'callable':
      case 'functions':
        return _protectedGateway ?? const ProtectedAiGateway();
      case 'google':
      case 'developer':
      case 'gemini':
      default:
        return _firebaseGateway ?? FirebaseAiGateway();
    }
  }
}
