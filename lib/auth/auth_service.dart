import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ogrenme_ui_clone/auth/firebase_bootstrap.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: const ['email'],
  );

  bool get isReady => FirebaseBootstrap.initialized;

  User? get currentUser {
    if (!isReady) return null;
    return FirebaseAuth.instance.currentUser;
  }

  Stream<User?> authStateChanges() {
    if (!isReady) return const Stream<User?>.empty();
    return FirebaseAuth.instance.authStateChanges();
  }

  Future<UserCredential?> signInWithGoogle() async {
    if (!isReady) {
      throw StateError(
        'Firebase is not initialized. Add google-services.json and restart.',
      );
    }

    final GoogleSignInAccount? account = await _googleSignIn.signIn();
    if (account == null) {
      return null;
    }
    final GoogleSignInAuthentication authentication =
        await account.authentication;
    final String? idToken = authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError('Google Sign-In did not return an ID token.');
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    if (!isReady) return;
    await Future.wait([
      FirebaseAuth.instance.signOut(),
      _googleSignIn.signOut(),
    ]);
  }
}
