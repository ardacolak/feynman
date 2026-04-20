import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GuestSession extends ChangeNotifier {
  GuestSession._();

  static final GuestSession instance = GuestSession._();
  static const String _guestModeKey = 'auth.guest_mode';

  SharedPreferences? _prefs;
  bool _initialized = false;
  bool _enabled = false;

  bool get isEnabled => _enabled;
  bool get isInitialized => _initialized;

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _enabled = _prefs?.getBool(_guestModeKey) ?? false;
    _initialized = true;
  }

  Future<void> enable() async {
    await ensureInitialized();
    if (_enabled) return;
    _enabled = true;
    notifyListeners();
    await _prefs?.setBool(_guestModeKey, true);
  }

  Future<void> clear() async {
    await ensureInitialized();
    final changed = _enabled;
    _enabled = false;
    if (changed) {
      notifyListeners();
    }
    await _prefs?.remove(_guestModeKey);
  }
}
