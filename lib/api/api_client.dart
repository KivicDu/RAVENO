import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

/// The backend's base URL, for example `http://localhost:3000/v1`.
///
/// Read from `--dart-define=API_BASE_URL=...`. When it is empty the app runs on
/// its bundled collection with a local sign-in, as the prototype always has,
/// so tests, previews and the web build need no server.
const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

/// A request the server answered with its error envelope.
class ApiException implements Exception {
  const ApiException(this.status, this.code, this.message, {this.field});

  final int status;
  final String code;

  /// The server's sentence, safe to show (see `docs/API_CONTRACT.md`).
  final String message;

  /// `details.field` when the server names the field at fault.
  final String? field;

  bool get isUnauthorized => status == 401;

  @override
  String toString() => 'ApiException($status $code): $message';
}

/// The server could not be reached, or answered with something that is not
/// the contract. Screens show a quiet local sentence for this.
class ApiUnavailable implements Exception {
  const ApiUnavailable([this.cause]);

  final Object? cause;

  @override
  String toString() => 'ApiUnavailable($cause)';
}

/// Tokens returned by `POST /auth/session` and `POST /auth/refresh`.
class SessionTokens {
  const SessionTokens({required this.access, required this.refresh});

  final String access;
  final String refresh;
}

/// One thin client for the RAVENO API.
///
/// It adds the bearer token, decodes the error envelope and, when a request
/// answers 401, exchanges the refresh token once and retries. Persisting the
/// tokens is the caller's job, through [onTokens] and [onExpired].
class ApiClient {
  ApiClient(String baseUrl, {http.Client? httpClient})
    : _base = baseUrl.endsWith('/')
          ? baseUrl.substring(0, baseUrl.length - 1)
          : baseUrl,
      _http = httpClient ?? http.Client();

  final String _base;
  final http.Client _http;

  static const _timeout = Duration(seconds: 15);

  String? accessToken;
  String? refreshToken;

  /// Called whenever the server hands out new tokens.
  void Function(SessionTokens tokens)? onTokens;

  /// Called when the refresh token is refused: the session is over.
  void Function()? onExpired;

  Future<void>? _refreshing;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(
    String path,
    Object? body, {
    Map<String, String>? headers,
    bool authenticated = true,
  }) => _send(
    'POST',
    path,
    body: body,
    headers: headers,
    authenticated: authenticated,
  );

  Future<Object?> put(String path) => _send('PUT', path);

  Future<Object?> delete(String path) => _send('DELETE', path);

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Map<String, String>? headers,
    bool authenticated = true,
    bool retry = true,
  }) async {
    var uri = Uri.parse('$_base$path');
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: query);
    }

    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    if (headers != null) request.headers.addAll(headers);
    final token = accessToken;
    if (authenticated && token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      final streamed = await _http.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamed).timeout(_timeout);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw ApiUnavailable(error);
    }

    if (response.statusCode == 401 &&
        authenticated &&
        retry &&
        refreshToken != null) {
      await _refresh();
      return _send(
        method,
        path,
        query: query,
        body: body,
        headers: headers,
        authenticated: authenticated,
        retry: false,
      );
    }

    final text = utf8.decode(response.bodyBytes);
    Object? decoded;
    if (text.isNotEmpty) {
      try {
        decoded = jsonDecode(text);
      } on FormatException catch (error) {
        throw ApiUnavailable(error);
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    throw _error(response.statusCode, decoded);
  }

  /// One refresh at a time; concurrent 401s wait for the same exchange.
  Future<void> _refresh() {
    return _refreshing ??= _exchange().whenComplete(() => _refreshing = null);
  }

  Future<void> _exchange() async {
    final token = refreshToken;
    if (token == null) throw const ApiException(401, 'unauthorized', '');
    try {
      final session = await _send(
        'POST',
        '/auth/refresh',
        body: {'refreshToken': token},
        authenticated: false,
        retry: false,
      );
      final tokens = tokensFrom(session);
      accessToken = tokens.access;
      refreshToken = tokens.refresh;
      onTokens?.call(tokens);
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        accessToken = null;
        refreshToken = null;
        onExpired?.call();
      }
      rethrow;
    }
  }

  static SessionTokens tokensFrom(Object? session) {
    if (session is Map<String, dynamic> &&
        session['accessToken'] is String &&
        session['refreshToken'] is String) {
      return SessionTokens(
        access: session['accessToken'] as String,
        refresh: session['refreshToken'] as String,
      );
    }
    throw const ApiUnavailable('The session was not in the contract shape.');
  }

  static ApiException _error(int status, Object? body) {
    if (body is Map<String, dynamic> && body['error'] is Map<String, dynamic>) {
      final error = body['error'] as Map<String, dynamic>;
      final details = error['details'];
      return ApiException(
        status,
        error['code'] is String ? error['code'] as String : 'internal',
        error['message'] is String ? error['message'] as String : '',
        field: details is Map<String, dynamic> && details['field'] is String
            ? details['field'] as String
            : null,
      );
    }
    return ApiException(status, 'internal', '');
  }

  void close() => _http.close();
}

/// A random key for `Idempotency-Key`, so a retried enquiry is stored once.
String newIdempotencyKey() {
  final random = math.Random.secure();
  const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
  return List.generate(32, (_) => alphabet[random.nextInt(alphabet.length)])
      .join();
}
