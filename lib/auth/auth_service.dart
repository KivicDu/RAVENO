import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_client.dart';

/// Keys persisted across cold starts.
abstract final class AuthKeys {
  static const token = 'raveno_token';
  static const refreshToken = 'raveno_refresh_token';
  static const onboardingSeen = 'raveno_onboarding_seen';
  static const privateAccess = 'raveno_private_access';
}

/// The sign-in was refused, or the server could not be reached. [message] is
/// a sentence the login screen can show as it is.
class SignInFailure implements Exception {
  const SignInFailure(this.message);

  final String message;

  @override
  String toString() => 'SignInFailure: $message';
}

/// Authentication boundary.
///
/// Screens only talk to this class. With `--dart-define=API_BASE_URL=...` it
/// signs in against the backend; without it, it keeps the prototype's local
/// check so previews and tests need no server.
class AuthService {
  AuthService(this._prefs, {ApiClient? api})
    : api = api ?? (apiBaseUrl.isEmpty ? null : ApiClient(apiBaseUrl)) {
    _attach();
  }

  /// In-memory variant for widget tests and previews: no platform storage and
  /// no server.
  AuthService.inMemory({bool privateAccess = false, this.api}) : _prefs = null {
    if (privateAccess) _memory[AuthKeys.privateAccess] = 'true';
    _attach();
  }

  final SharedPreferences? _prefs;
  final Map<String, String> _memory = <String, String>{};

  /// The backend, or null when the app runs on its bundled data.
  final ApiClient? api;

  bool get usesServer => api != null;

  /// Set when the server ended the session (the refresh token was refused).
  /// The shell sends the visitor back to sign in.
  bool sessionExpired = false;

  void _attach() {
    final api = this.api;
    if (api == null) return;
    final token = _read(AuthKeys.token);
    // A token left by the local prototype is not a server session.
    api.accessToken = token != null && !token.startsWith('mock:')
        ? token
        : null;
    api.refreshToken = _read(AuthKeys.refreshToken);
    api.onTokens = (tokens) {
      _write(AuthKeys.token, tokens.access);
      _write(AuthKeys.refreshToken, tokens.refresh);
    };
    api.onExpired = () {
      sessionExpired = true;
      _clearSession();
    };
  }

  bool get isSignedIn {
    final token = _read(AuthKeys.token);
    if (token == null) return false;
    // After switching a build to the server, an old local token must not
    // count as a session.
    return !(usesServer && token.startsWith('mock:'));
  }

  bool get hasSeenOnboarding => _read(AuthKeys.onboardingSeen) == 'true';

  /// Invitation-only access to Boutique. With a server this mirrors the
  /// collector's `privateAccess`; the API still refuses Boutique to anyone
  /// without it. Without a server it is the prototype preview flag. Public
  /// accounts never see the private landing.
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

  Future<void> _remove(String key) async {
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.remove(key);
    } else {
      _memory.remove(key);
    }
  }

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Signs in. A bad email or a short password throws [ArgumentError] before
  /// any request; a refusal or an unreachable server throws [SignInFailure].
  Future<void> signIn(String email, String password) async {
    final validEmail = _email.hasMatch(email.trim());
    if (!validEmail || password.length < 8) {
      throw ArgumentError('Invalid credentials.');
    }

    final api = this.api;
    if (api == null) {
      // Prototype: any valid email and a password of 8+ characters.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await _write(
        AuthKeys.token,
        'mock:${DateTime.now().microsecondsSinceEpoch}',
      );
      return;
    }

    Object? session;
    try {
      session = await api.post('/auth/session', {
        'email': email.trim(),
        'password': password,
      }, authenticated: false);
    } on ApiException catch (error) {
      if (error.status == 401 || error.status == 422) {
        throw ArgumentError('Invalid credentials.');
      }
      throw SignInFailure(
        error.message.isNotEmpty
            ? error.message
            : 'The house could not sign you in. Try again shortly.',
      );
    } on ApiUnavailable {
      throw const SignInFailure(
        'The house cannot be reached. Try again shortly.',
      );
    }

    final tokens = ApiClient.tokensFrom(session);
    api
      ..accessToken = tokens.access
      ..refreshToken = tokens.refresh;
    sessionExpired = false;
    await _write(AuthKeys.token, tokens.access);
    await _write(AuthKeys.refreshToken, tokens.refresh);
    await _storeCollector(session);
  }

  /// `GET /collector`, to pick up a change of access since sign in. Returns
  /// silently when there is no server or the request fails.
  Future<void> refreshCollector() async {
    final api = this.api;
    if (api == null || !isSignedIn) return;
    try {
      await _storeCollector({'collector': await api.get('/collector')});
    } on ApiException {
      return;
    } on ApiUnavailable {
      return;
    }
  }

  Future<void> _storeCollector(Object? session) async {
    if (session is! Map<String, dynamic>) return;
    final collector = session['collector'];
    if (collector is! Map<String, dynamic>) return;
    if (collector['privateAccess'] == true) {
      await _write(AuthKeys.privateAccess, 'true');
    } else {
      await _remove(AuthKeys.privateAccess);
    }
  }

  Future<void> signOut() async {
    final api = this.api;
    if (api != null && api.accessToken != null) {
      try {
        // Revoke on the server; leaving locally must not depend on it.
        await api.delete('/auth/session');
      } on ApiException {
        // Already ended server-side.
      } on ApiUnavailable {
        // Offline: the token still expires on its own.
      }
    }
    await _clearSession();
  }

  Future<void> _clearSession() async {
    final api = this.api;
    if (api != null) {
      api
        ..accessToken = null
        ..refreshToken = null;
    }
    await _remove(AuthKeys.token);
    await _remove(AuthKeys.refreshToken);
    await _remove(AuthKeys.privateAccess);
  }

  /// Prototype preview only. With a server the access comes from the
  /// collector and this is not offered.
  Future<void> setPrivateAccess(bool value) async {
    if (value) {
      await _write(AuthKeys.privateAccess, 'true');
    } else {
      await _remove(AuthKeys.privateAccess);
    }
  }

  Future<void> completeOnboarding() => _write(AuthKeys.onboardingSeen, 'true');

  /// Debug/preview helper: lets the introduction play again.
  Future<void> resetOnboarding() => _remove(AuthKeys.onboardingSeen);
}
