import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../../core/config/app_config.dart';
import '../../models/cognito_tokens_model.dart';
import '../auth_exception.dart';

/// Endpoints OAuth 2.0 de la Hosted UI de Cognito (App Client público, sin
/// secreto: el intercambio se protege con PKCE).
class CognitoAuthClient {
  CognitoAuthClient({required this.config, required this._client});

  final CognitoConfig config;
  final http.Client _client;

  static const _timeout = Duration(seconds: 20);

  /// Cambia el código del callback por tokens.
  Future<CognitoTokensModel> exchangeCode({
    required String code,
    required String codeVerifier,
  }) => _token({
    'grant_type': 'authorization_code',
    'client_id': config.clientId,
    'code': code,
    'redirect_uri': config.redirectUri,
    'code_verifier': codeVerifier,
  });

  /// Pide tokens nuevos con el refresh token.
  Future<CognitoTokensModel> refresh(String refreshToken) async {
    final tokens = await _token({
      'grant_type': 'refresh_token',
      'client_id': config.clientId,
      'refresh_token': refreshToken,
    });
    return tokens.keepRefreshToken(refreshToken);
  }

  /// Revoca el refresh token (y los tokens emitidos con él).
  Future<void> revoke(String refreshToken) => _post(config.revokeUri, {
    'token': refreshToken,
    'client_id': config.clientId,
  });

  Future<CognitoTokensModel> _token(Map<String, String> body) async {
    final response = await _post(config.tokenUri, body);
    return CognitoTokensModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<http.Response> _post(Uri uri, Map<String, String> body) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: body,
          )
          .timeout(_timeout);
    } on SocketException {
      throw const AuthException(AuthException.network);
    } on http.ClientException {
      throw const AuthException(AuthException.network);
    } on Exception {
      // TimeoutException y similares.
      throw const AuthException(AuthException.network);
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    throw _errorFrom(response);
  }

  /// Errores OAuth (RFC 6749 §5.2): `invalid_grant` = código o refresh
  /// vencido o ya usado.
  static AuthException _errorFrom(http.Response response) {
    String? error;
    try {
      error =
          (jsonDecode(response.body) as Map<String, dynamic>)['error']
              as String?;
    } catch (_) {}
    if (error == 'invalid_grant') {
      return const AuthException(AuthException.expired);
    }
    if (response.statusCode >= 500) {
      return const AuthException(AuthException.network);
    }
    return AuthException(error ?? 'http-${response.statusCode}');
  }
}
