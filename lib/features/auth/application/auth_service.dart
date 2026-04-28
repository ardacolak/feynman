import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/auth/data/firebase_bootstrap.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: const ['email'],
  );

  bool get isReady => FirebaseBootstrap.initialized;

  User? get _visibleCurrentUser {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous) {
      return null;
    }
    return user;
  }

  User? get currentUser {
    if (!isReady) return null;
    return _visibleCurrentUser;
  }

  User? get currentFirebaseUser {
    if (!isReady) return null;
    return FirebaseAuth.instance.currentUser;
  }

  Stream<User?> authStateChanges() {
    if (!isReady) return const Stream<User?>.empty();
    return FirebaseAuth.instance.authStateChanges().map((user) {
      if (user == null || user.isAnonymous) {
        return null;
      }
      return user;
    });
  }

  Stream<User?> rawAuthStateChanges() {
    if (!isReady) return const Stream<User?>.empty();
    return FirebaseAuth.instance.authStateChanges();
  }

  Future<UserCredential?> signInWithGoogle() async {
    if (!isReady) {
      throw StateError(
        FirebaseBootstrap.failureReason ??
            'Firebase is not initialized. Check the Firebase configuration and restart.',
      );
    }

    final GoogleSignInAccount? account = await _googleSignIn.signIn();
    if (account == null) {
      return null;
    }
    final GoogleSignInAuthentication authentication =
        await account.authentication;
    final String? idToken = authentication.idToken;
    final String? accessToken = authentication.accessToken;
    if ((idToken == null || idToken.isEmpty) &&
        (accessToken == null || accessToken.isEmpty)) {
      throw StateError(
        'Google Sign-In did not return a usable authentication token.',
      );
    }

    final credential = GoogleAuthProvider.credential(
      idToken: idToken,
      accessToken: accessToken,
    );
    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    if (!isReady) return;
    await Future.wait([
      FirebaseAuth.instance.signOut(),
      _googleSignIn.signOut(),
    ]);
    await _ensureFirebaseAiGuestSession();
  }

  Future<void> _ensureFirebaseAiGuestSession() async {
    if (!AiDefaults.enabled) return;

    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
    } catch (_) {
      // Keep sign-out resilient even if anonymous auth is not enabled.
    }
  }
}
