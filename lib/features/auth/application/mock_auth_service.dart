abstract class AuthService {
  bool get isLoggedIn;
  Future<bool> signInWithGoogle();
  Future<void> signOut();
}

class MockAuthService implements AuthService {
  MockAuthService._();

  static final MockAuthService instance = MockAuthService._();

  bool _loggedIn = false;

  @override
  bool get isLoggedIn => _loggedIn;

  @override
  Future<bool> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    _loggedIn = true;
    return true;
  }

  @override
  Future<void> signOut() async {
    _loggedIn = false;
  }
}
