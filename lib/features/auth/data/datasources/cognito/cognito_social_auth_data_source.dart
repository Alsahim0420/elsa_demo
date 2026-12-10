import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import '../../../../../core/config/app_config.dart';
import '../../../domain/entities/social_provider.dart';
import '../../models/auth_session_model.dart';
import '../../models/cognito_tokens_model.dart';
import '../../models/id_token_claims_model.dart';
import '../auth_exception.dart';
import '../social_auth_data_source.dart';
import 'cognito_auth_client.dart';
import 'cognito_token_storage.dart';
import 'pkce.dart';

/// Abre [url] en el navegador del sistema y devuelve la URL del callback.
typedef WebAuthenticate = Future<String> Function(
  String url,
  String callbackScheme,
);

Future<String> _flutterWebAuth(String url, String callbackScheme) =>
    FlutterWebAuth2.authenticate(
      url: url,
      callbackUrlScheme: callbackScheme,
      // Sesión efímera en iOS: no reutiliza cookies de la Hosted UI, así al
      // salir y volver a entrar se puede elegir otra cuenta.
      options: const FlutterWebAuth2Options(preferEphemeral: true),
    );

/// Google y Apple a través de la Hosted UI de Cognito (authorization code +
/// PKCE). Los tokens quedan en [CognitoTokenStorage] y se refrescan al
/// restaurar la sesión.
class CognitoSocialAuthDataSource implements SocialAuthDataSource {
  CognitoSocialAuthDataSource({
    required this.config,
    required this._client,
    required this._storage,
    WebAuthenticate? webAuthenticate,
    DateTime Function()? clock,
  }) : _webAuthenticate = webAuthenticate ?? _flutterWebAuth,
       _clock = clock ?? DateTime.now;

  final CognitoConfig config;
  final CognitoAuthClient _client;
  final CognitoTokenStorage _storage;
  final WebAuthenticate _webAuthenticate;
  final DateTime Function() _clock;

  /// Nombres por defecto de los proveedores en el User Pool.
  static const identityProviders = {
    SocialProvider.google: 'Google',
    SocialProvider.apple: 'SignInWithApple',
  };

  /// Por la Hosted UI, Apple funciona también en Android.
  @override
  List<SocialProvider> get availableProviders => SocialProvider.values;

  @override
  Future<AuthSessionModel> signIn(SocialProvider provider) async {
    final pkce = Pkce.generate();
    final state = Pkce.randomUrlSafe(32);
    final url = config.authorizeUrl(
      identityProvider: identityProviders[provider]!,
      state: state,
      codeChallenge: pkce.challenge,
    );

    final String result;
    try {
      result = await _webAuthenticate(
        url.toString(),
        CognitoConfig.callbackScheme,
      );
    } on PlatformException catch (e) {
      throw AuthException(
        e.code == 'CANCELED' ? AuthException.cancelled : AuthException.network,
      );
    }

    final callback = Uri.parse(result);
    final params = callback.queryParameters;
    final error = params['error'];
    if (error != null) {
      // access_denied: la persona rechazó el permiso en Google o Apple.
      throw AuthException(
        error == 'access_denied' ? AuthException.cancelled : error,
      );
    }
    if (params['state'] != state) {
      throw const AuthException(AuthException.expired);
    }
    final code = params['code'];
    if (code == null || code.isEmpty) {
      throw const AuthException(AuthException.expired);
    }

    final tokens = await _client.exchangeCode(
      code: code,
      codeVerifier: pkce.verifier,
    );
    await _storage.write(tokens);
    return _sessionFrom(tokens);
  }

  @override
  Future<AuthSessionModel?> restoreSession() async {
    final stored = await _storage.read();
    if (stored == null) return null;

    final IdTokenClaimsModel claims;
    try {
      claims = IdTokenClaimsModel.fromJwt(stored.idToken);
    } on FormatException {
      await _storage.clear();
      return null;
    }
    if (!claims.isExpired(_clock())) return _sessionFrom(stored);

    final refreshToken = stored.refreshToken;
    if (refreshToken == null) {
      await _storage.clear();
      return null;
    }
    try {
      final fresh = await _client.refresh(refreshToken);
      await _storage.write(fresh);
      return _sessionFrom(fresh);
    } on AuthException catch (e) {
      // Sin conexión se conservan los tokens para reintentar al volver a
      // abrir la app; si el refresh venció, hay que entrar de nuevo.
      if (e.code != AuthException.network) await _storage.clear();
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    final stored = await _storage.read();
    await _storage.clear();
    final refreshToken = stored?.refreshToken;
    if (refreshToken == null) return;
    try {
      await _client.revoke(refreshToken);
    } on AuthException {
      // Revocar es la mejor intención: la sesión local ya se borró.
    }
  }

  AuthSessionModel _sessionFrom(CognitoTokensModel tokens) {
    final claims = IdTokenClaimsModel.fromJwt(tokens.idToken);
    final wrongIssuer = claims.iss != null && claims.iss != config.issuer;
    final wrongAudience = claims.aud != null && claims.aud != config.clientId;
    if (wrongIssuer || wrongAudience) {
      throw const AuthException(AuthException.forbidden);
    }
    return AuthSessionModel(
      status: AuthStatusModel.authenticated,
      user: claims.toUser(),
    );
  }
}
