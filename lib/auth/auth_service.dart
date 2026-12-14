import 'package:shared_preferences/shared_preferences.dart';

/// Keys persisted across cold starts.
abstract final class AuthKeys {
  static const token = 'raveno_token';
  static const onboardingSeen = 'raveno_onboarding_seen';
  static const privateAccess = 'raveno_private_access';
}

/// Authentication boundary for the prototype.
///
/// Screens only talk to this class, so a real backend can replace the mock
/// without touching any UI code.
class AuthService {
  AuthService(this._prefs);

  /// In-memory variant for widget tests and previews: no platform storage.
  AuthService.inMemory({bool privateAccess = false}) : _prefs = null {
    if (privateAccess) _memory[AuthKeys.privateAccess] = 'true';
  }

  final SharedPreferences? _prefs;
  final Map<String, String> _memory = <String, String>{};

  bool get isSignedIn => _read(AuthKeys.token) != null;

  bool get hasSeenOnboarding => _read(AuthKeys.onboardingSeen) == 'true';

  /// Invitation-only access to Boutique. The backend owns this value in
  /// production; the client mirrors it so the invited state can be reviewed
  /// without pretending the client can grant access. Public accounts never see
  /// the private landing.
  bool get hasPrivateAccess => _read(AuthKeys.privateAccess) == 'true';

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
    final validEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email.trim());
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
      await prefs.remove(AuthKeys.privateAccess);
    } else {
      _memory
        ..remove(AuthKeys.token)
        ..remove(AuthKeys.privateAccess);
    }
  }

  Future<void> setPrivateAccess(bool value) async {
    if (value) {
      await _write(AuthKeys.privateAccess, 'true');
      return;
    }
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.remove(AuthKeys.privateAccess);
    } else {
      _memory.remove(AuthKeys.privateAccess);
    }
  }

  Future<void> completeOnboarding() => _write(AuthKeys.onboardingSeen, 'true');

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
