import 'dart:async';

import '../../../../../core/network/access_token_provider.dart';
import '../../models/cognito_tokens_model.dart';
import '../../models/id_token_claims_model.dart';
import '../auth_exception.dart';
import 'cognito_auth_client.dart';
import 'cognito_token_storage.dart';

/// Token de acceso de Cognito para la API. Lo refresca con el refresh token
/// cuando está por vencer o tras un 401; varios pedidos a la vez comparten
/// el mismo refresh.
///
/// Sin conexión lanza `AuthException(network)` y conserva los tokens; si el
/// refresh venció, los borra y devuelve `null` (hay que entrar de nuevo).
class CognitoAccessTokenProvider implements AccessTokenProvider {
  CognitoAccessTokenProvider({
    required this._storage,
    required this._client,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final CognitoTokenStorage _storage;
  final CognitoAuthClient _client;
  final DateTime Function() _clock;
  Future<String?>? _refreshing;

  @override
  Future<String?> accessToken() async {
    final tokens = await _storage.read();
    if (tokens == null) return null;
    if (!_isExpired(tokens)) return tokens.accessToken;
    return refreshAccessToken();
  }

  @override
  Future<String?> refreshAccessToken() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<String?> _refresh() async {
    final tokens = await _storage.read();
    final refreshToken = tokens?.refreshToken;
    if (tokens == null || refreshToken == null) {
      await _storage.clear();
      return null;
    }
    try {
      final fresh = await _client.refresh(refreshToken);
      await _storage.write(fresh);
      return fresh.accessToken;
    } on AuthException catch (e) {
      if (e.code == AuthException.network) rethrow;
      await _storage.clear();
      return null;
    }
  }

  /// El de acceso es un JWT con `exp`; si no se puede leer se usa el del ID
  /// token, que vence a la vez.
  bool _isExpired(CognitoTokensModel tokens) {
    for (final token in [tokens.accessToken, tokens.idToken]) {
      try {
        return IdTokenClaimsModel.fromJwt(token).isExpired(_clock());
      } catch (_) {
        continue;
      }
    }
    return true;
  }
}
