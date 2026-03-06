import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ogrenme_ui_clone/auth/firebase_bootstrap.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _googleInitialized = false;

  bool get isReady => FirebaseBootstrap.initialized;

  User? get currentUser {
    if (!isReady) return null;
    return FirebaseAuth.instance.currentUser;
  }

  Stream<User?> authStateChanges() {
    if (!isReady) return const Stream<User?>.empty();
    return FirebaseAuth.instance.authStateChanges();
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await _googleSignIn.initialize();
    _googleInitialized = true;
  }

  Future<UserCredential?> signInWithGoogle() async {
    if (!isReady) {
      throw StateError(
        'Firebase is not initialized. Add google-services.json and restart.',
      );
    }

    await _ensureGoogleInitialized();

    try {
      final GoogleSignInAccount account = await _googleSignIn.authenticate(
        scopeHint: const ['email'],
      );
      final String? idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw StateError('Google Sign-In did not return an ID token.');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      return FirebaseAuth.instance.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (!isReady) return;
    await _ensureGoogleInitialized();
    await Future.wait([
      FirebaseAuth.instance.signOut(),
      _googleSignIn.signOut(),
    ]);
  }
}
