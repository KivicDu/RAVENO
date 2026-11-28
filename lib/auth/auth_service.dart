import 'package:shared_preferences/shared_preferences.dart';

/// Keys persisted across cold starts.
abstract final class AuthKeys {
  static const token = 'raveno_token';
  static const onboardingSeen = 'raveno_onboarding_seen';
}

/// Authentication boundary for the prototype.
///
/// Screens only talk to this class, so a real backend can replace the mock
/// without touching any UI code.
class AuthService {
  AuthService(this._prefs);

  /// In-memory variant for widget tests and previews: no platform storage.
  AuthService.inMemory() : _prefs = null;

  final SharedPreferences? _prefs;
  final Map<String, String> _memory = <String, String>{};

  bool get isSignedIn => _read(AuthKeys.token) != null;

  bool get hasSeenOnboarding => _read(AuthKeys.onboardingSeen) == 'true';

  String? _read(String key) => _prefs?.getString(key) ?? _memory[key];

  Future<void> _write(String key, String value) async {
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.setString(key, value);
    } else {
      _memory[key] = value;
    }
  }

  /// Mock sign-in. Any valid email and a password of 8+ characters are
  /// accepted; the real backend check belongs here later.
  Future<void> signIn(String email, String password) async {
    final validEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(
      email.trim(),
    );
    if (!validEmail || password.length < 8) {
      throw ArgumentError('Invalid credentials.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await _write(
      AuthKeys.token,
      'mock:${DateTime.now().microsecondsSinceEpoch}',
    );
  }

  Future<void> signOut() async {
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.remove(AuthKeys.token);
    } else {
      _memory.remove(AuthKeys.token);
    }
  }

  Future<void> completeOnboarding() =>
      _write(AuthKeys.onboardingSeen, 'true');

  /// Debug/preview helper: lets the introduction play again.
  Future<void> resetOnboarding() async {
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.remove(AuthKeys.onboardingSeen);
    } else {
      _memory.remove(AuthKeys.onboardingSeen);
    }
  }
}
