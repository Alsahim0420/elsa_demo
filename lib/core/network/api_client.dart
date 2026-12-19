import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'access_token_provider.dart';
import 'api_exception.dart';
import 'uuid_v7.dart';

/// Cliente HTTP de la API de ELSA 360 (contrato v0.27.0).
///
/// - Arma la URL con `AppConfig.api` y manda JSON.
/// - Las llamadas protegidas van con `Bearer` (nunca cookie). Ante un 401
///   refresca el token una vez y reintenta.
/// - [idempotent] agrega `Idempotency-Key` (UUIDv7), el mismo en el
///   reintento.
/// - Los errores salen como [ApiException]: el `code` del cuerpo y
///   `Retry-After`; sin respuesta, [ApiException.network].
class ApiClient {
  ApiClient({
    required this.config,
    required this._client,
    this._tokens,
    this.timeout = const Duration(seconds: 20),
    this.language = 'es',
  });

  final AppConfig config;
  final http.Client _client;
  final AccessTokenProvider? _tokens;
  final Duration timeout;

  /// `Accept-Language` (textos y versiones de los consentimientos).
  final String language;

  Future<Object?> get(
    String path, {
    Map<String, String>? query,
    bool authenticated = true,
  }) => send('GET', path, query: query, authenticated: authenticated);

  Future<Object?> post(
    String path, {
    Object? body,
    bool authenticated = true,
    bool idempotent = false,
  }) => send(
    'POST',
    path,
    body: body,
    authenticated: authenticated,
    idempotent: idempotent,
  );

  Future<Object?> patch(String path, {Object? body}) =>
      send('PATCH', path, body: body);

  Future<Object?> delete(String path) => send('DELETE', path);

  /// Hace la llamada y devuelve el JSON de la respuesta (`null` si viene
  /// vacía, como en 202 y 204).
  Future<Object?> send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    bool authenticated = true,
    bool idempotent = false,
  }) async {
    final key = idempotent ? uuidV7() : null;
    final uri = config.api(path, query);

    String? token;
    if (authenticated) {
      token = await _token(() => _tokens?.accessToken());
      if (token == null) throw _unauthenticated;
    }

    var response = await _once(method, uri, body, token, key);
    if (authenticated && response.statusCode == 401) {
      final code = _errorFrom(response).code;
      // Pedir entrar de nuevo hace poco no se arregla con otro token.
      if (code != 'AUTH_REAUTH_REQUIRED') {
        final fresh = await _token(() => _tokens?.refreshAccessToken());
        if (fresh == null) throw _unauthenticated;
        response = await _once(method, uri, body, fresh, key);
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.bodyBytes.isEmpty) return null;
      try {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        return null;
      }
    }
    throw _errorFrom(response);
  }

  static const _unauthenticated = ApiException(
    statusCode: 401,
    code: 'AUTH_UNAUTHENTICATED',
  );

  Future<String?> _token(Future<String?>? Function() read) async {
    try {
      return await read();
    } on ApiException {
      rethrow;
    } catch (_) {
      // El refresh no pudo hablar con el proveedor.
      throw const ApiException.network();
    }
  }

  Future<http.Response> _once(
    String method,
    Uri uri,
    Object? body,
    String? token,
    String? idempotencyKey,
  ) async {
    final request = http.Request(method, uri)
      ..headers.addAll({
        'Accept': 'application/json',
        'Accept-Language': language,
        'Authorization': ?(token == null ? null : 'Bearer $token'),
        'Idempotency-Key': ?idempotencyKey,
      });
    if (body != null) {
      request
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode(body);
    }
    try {
      final streamed = await _client.send(request).timeout(timeout);
      return await http.Response.fromStream(streamed).timeout(timeout);
    } on TimeoutException {
      throw const ApiException.network();
    } on http.ClientException {
      throw const ApiException.network();
    } on Exception {
      // SocketException, HandshakeException y similares.
      throw const ApiException.network();
    }
  }

  /// Lee `code` del cuerpo (`{"code": …}` o `{"error": {"code": …}}`).
  static ApiException _errorFrom(http.Response response) {
    String? code;
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is Map<String, dynamic>) {
        final error = json['error'];
        final source = error is Map<String, dynamic> ? error : json;
        final value = source['code'];
        if (value is String) code = value;
      }
    } catch (_) {
      // Cuerpo vacío o no JSON: queda solo el código HTTP.
    }
    return ApiException(
      statusCode: response.statusCode,
      code: code,
      retryAfterSeconds: int.tryParse(response.headers['retry-after'] ?? ''),
    );
  }
}
