import '../../../../../core/network/api_client.dart';
import '../../../../../core/network/api_exception.dart';
import '../../models/account_model.dart';
import '../../models/auth_session_model.dart';
import '../../models/auth_user_model.dart';
import '../../models/cognito_tokens_model.dart';
import '../../models/consent_model.dart';
import '../../models/id_token_claims_model.dart';
import '../../models/referral_model.dart';
import '../auth_exception.dart';
import '../auth_remote_data_source.dart';
import '../cognito/cognito_auth_client.dart';
import '../cognito/cognito_token_storage.dart';

/// Acceso con correo contra la API de ELSA 360 (contrato v0.27.0, secciones
/// `auth` y `account`).
///
/// | Operación de la app | Endpoint |
/// |---|---|
/// | Entrar | `POST /v1/auth/password/login` (`channel: mobile`): devuelve los tokens del proveedor |
/// | Sesión | `GET /v1/account` + `GET /v1/account/consents` |
/// | Registro | `POST /v1/auth/signup` (202, sin sesión) |
/// | Verificar | `POST /v1/auth/signup/confirmation` y luego entrar |
/// | Reenviar código | `POST /v1/auth/signup/resend` |
/// | Recuperar contraseña | `POST /v1/auth/password/forgot` y `/reset` |
/// | Aceptar términos | `POST /v1/account/consents` por cada uno pendiente |
/// | Reactivar | `POST /v1/account/reactivation` |
/// | Desactivar / eliminar | `DELETE /v1/account` (30 días para reactivar) |
/// | Salir | `POST /v1/auth/logout` + revocar el refresh token en Cognito |
///
/// Los tokens se guardan en [CognitoTokenStorage] (los mismos que usan Google
/// y Apple). Los referidos no tienen endpoint todavía: van a [referrals].
class ApiAuthRemoteDataSource implements AuthRemoteDataSource {
  ApiAuthRemoteDataSource({
    required this._api,
    required this._tokens,
    required this._cognito,
    required this._referrals,
    this.language = 'es',
  });

  final ApiClient _api;
  final CognitoTokenStorage _tokens;
  final CognitoAuthClient _cognito;

  /// Referidos simulados hasta que el contrato tenga sus endpoints.
  final AuthRemoteDataSource _referrals;

  /// Idioma del correo con el código.
  final String language;

  /// Correo y contraseña del registro en curso, solo en memoria, para entrar
  /// solos después de verificar (el contrato pide `signInWithPassword` tras
  /// la confirmación). Nunca se guardan en el teléfono.
  ({String email, String password})? _pendingSignUp;

  /// Segundos entre reenvíos del código (contrato: uno cada 120 s).
  static const resendCooldownSeconds = 120;

  @override
  Future<AuthSessionModel> currentSession() async {
    if (await _tokens.read() == null) return _unauthenticated;
    return _call(_sessionFromServer);
  }

  @override
  Future<AuthSessionModel> resolveSession(AuthSessionModel fromProvider) =>
      _call(_sessionFromServer);

  @override
  Future<AuthSessionModel> signInWithEmail(String email, String password) =>
      _call(() async {
        final json = await _api.post(
          '/v1/auth/password/login',
          authenticated: false,
          body: {'email': email, 'password': password, 'channel': 'mobile'},
        );
        if (json is! Map<String, dynamic>) {
          throw const AuthException(AuthException.expired);
        }
        await _tokens.write(CognitoTokensModel.fromJson(json));
        return _sessionFromServer();
      });

  @override
  Future<AuthSessionModel> signUp({
    required String name,
    required String email,
    required String password,
    String? referralCode,
  }) => _call(() async {
    // El código de referido aún no está en el contrato.
    await _api.post(
      '/v1/auth/signup',
      authenticated: false,
      body: {
        'email': email,
        'password': password,
        'full_name': name,
        'terms_accepted': true,
        'lang': language,
        'channel': 'mobile',
      },
    );
    _pendingSignUp = (email: email, password: password);
    return AuthSessionModel(
      status: AuthStatusModel.pendingVerification,
      user: AuthUserModel(id: '', email: email, name: name),
      pendingEmail: email,
    );
  });

  @override
  Future<AuthSessionModel> verifyEmail(String email, String code) =>
      _call(() async {
        await _api.post(
          '/v1/auth/signup/confirmation',
          authenticated: false,
          body: {'email': email, 'code': code},
        );
        final pending = _pendingSignUp;
        _pendingSignUp = null;
        // Si la app se cerró en medio, la contraseña ya no está: a entrar.
        if (pending == null || pending.email != email) return _unauthenticated;
        await signInWithEmail(pending.email, pending.password);
        // Los términos se aceptaron en el formulario de registro. Si no se
        // pudo guardar, la sesión queda en «términos» y la hoja lo reintenta.
        try {
          await _grantPendingTerms(surface: 'signup');
        } on ApiException {
          // Sigue abajo con lo que diga el servidor.
        }
        return _sessionFromServer();
      });

  @override
  Future<int> resendVerificationCode(String email) => _call(() async {
    await _api.post(
      '/v1/auth/signup/resend',
      authenticated: false,
      body: {'email': email, 'lang': language},
    );
    return resendCooldownSeconds;
  });

  @override
  Future<void> requestPasswordReset(String email) => _call(
    () => _api.post(
      '/v1/auth/password/forgot',
      authenticated: false,
      body: {'email': email, 'lang': language},
    ),
  );

  @override
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) => _call(
    () => _api.post(
      '/v1/auth/password/reset',
      authenticated: false,
      body: {'email': email, 'code': code, 'new_password': newPassword},
    ),
  );

  @override
  Future<AuthSessionModel> acceptTerms() => _call(() async {
    await _grantPendingTerms();
    return _sessionFromServer();
  });

  @override
  Future<AuthSessionModel> reactivateAccount() => _call(() async {
    final json = await _api.post('/v1/account/reactivation');
    return _sessionFromServer(account: AccountModel.fromResponse(json));
  });

  @override
  Future<void> signOut() async {
    final tokens = await _tokens.read();
    if (tokens == null) return;
    try {
      await _api.post('/v1/auth/logout');
    } catch (_) {
      // Sin conexión o sesión vencida: igual se sale en el teléfono.
    }
    await _tokens.clear();
    final refreshToken = tokens.refreshToken;
    if (refreshToken == null) return;
    try {
      // Con Bearer el servidor no revoca: lo hace el teléfono (contrato).
      await _cognito.revoke(refreshToken);
    } catch (_) {
      // Revocar es la mejor intención: la sesión local ya se borró.
    }
  }

  @override
  Future<AuthSessionModel> deactivateAccount(
    String userId,
    String email,
    String name,
  ) => _call(() async {
    final json = await _api.delete('/v1/account');
    return _sessionFromServer(account: AccountModel.fromResponse(json));
  });

  /// El contrato no tiene borrado inmediato: `DELETE /v1/account` deja 30
  /// días para reactivar y después anonimiza. Aquí además se sale.
  @override
  Future<void> deleteAccount(String userId) => _call(() async {
    try {
      await _api.delete('/v1/account');
    } on ApiException catch (e) {
      // Ya estaba desactivada: queda igual, solo falta salir.
      if (e.code != 'AUTH_ACCOUNT_DEACTIVATED') rethrow;
    }
    await signOut();
  });

  @override
  Future<ReferralModel> lookupReferral(String code) =>
      _referrals.lookupReferral(code);

  @override
  Future<String> myReferralCode() => _referrals.myReferralCode();

  // ── Sesión ──────────────────────────────────────────────────────────────

  static const _unauthenticated = AuthSessionModel(
    status: AuthStatusModel.unauthenticated,
  );

  /// Arma la sesión con la cuenta del servidor ([account] si ya llegó) y los
  /// datos del ID token para lo que la cuenta no traiga.
  Future<AuthSessionModel> _sessionFromServer({AccountModel? account}) async {
    final AccountModel current;
    try {
      current =
          account ?? AccountModel.fromResponse(await _api.get('/v1/account'));
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // No se pudo refrescar: la sesión del teléfono ya no sirve.
        await _tokens.clear();
        return _unauthenticated;
      }
      rethrow;
    }

    final tokens = await _tokens.read();
    if (tokens == null) return _unauthenticated;
    final IdTokenClaimsModel claims;
    try {
      claims = IdTokenClaimsModel.fromJwt(tokens.idToken);
    } on FormatException {
      await _tokens.clear();
      return _unauthenticated;
    }

    final name = current.fullName?.trim();
    final user = AuthUserModel(
      id: current.id ?? claims.sub,
      email: current.email ?? claims.email ?? '',
      name: name == null || name.isEmpty ? claims.displayName : name,
    );

    if (current.isDeactivated) {
      return AuthSessionModel(
        status: AuthStatusModel.deactivated,
        user: user,
        reactivableUntil: current.reactivableUntil,
      );
    }
    final terms = await _pendingTerms();
    return AuthSessionModel(
      status: terms.isEmpty
          ? AuthStatusModel.authenticated
          : AuthStatusModel.termsPending,
      user: user,
    );
  }

  /// Términos y Privacidad que faltan por aceptar. Si no se pueden leer por
  /// un error del servidor no se bloquea la entrada; sin conexión sí falla.
  Future<List<ConsentModel>> _pendingTerms() async {
    try {
      final json = await _api.get('/v1/account/consents');
      return ConsentModel.listFrom(json)
          .where((c) => c.needsAcceptance)
          .toList();
    } on ApiException catch (e) {
      if (e.isNetwork) rethrow;
      return const [];
    }
  }

  /// Registra cada consentimiento pendiente (`granted`). [surface] dice
  /// dónde lo hizo la persona; si no se da, se deduce.
  Future<void> _grantPendingTerms({String? surface}) async {
    final pending = await _pendingTerms();
    for (final consent in pending) {
      await _api.post(
        '/v1/account/consents',
        idempotent: true,
        body: {
          'type': consent.type,
          'action': 'granted',
          'surface':
              surface ?? (consent.outdated ? 'policy_update_modal' : 'signup'),
        },
      );
    }
  }

  // ── Errores ─────────────────────────────────────────────────────────────

  Future<T> _call<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiException catch (e) {
      throw toAuthException(e);
    }
  }

  /// Traduce los `ErrorCode` del contrato.
  static AuthException toAuthException(ApiException e) {
    if (e.isNetwork || e.statusCode >= 500) {
      return const AuthException(AuthException.network);
    }
    final code = switch (e.code) {
      'AUTH_INVALID_CREDENTIALS' => AuthException.invalidCredentials,
      'AUTH_CODE_INVALID' => AuthException.invalidCode,
      'LIM_RATE_LIMITED' => AuthException.tooManyRequests,
      'AUTH_LINK_REQUIRED' => AuthException.linkRequired,
      'AUTH_PASSWORD_RESET_REQUIRED' => AuthException.passwordResetRequired,
      'AUTH_FORBIDDEN' || 'AUTH_ACCOUNT_DEACTIVATED' => AuthException.forbidden,
      'AUTH_LOGIN_EXPIRED' ||
      'AUTH_SESSION_EXPIRED' ||
      'AUTH_UNAUTHENTICATED' ||
      'AUTH_REAUTH_REQUIRED' ||
      'ENT_ACCOUNT_GRACE_EXPIRED' => AuthException.expired,
      final other => other ?? 'http-${e.statusCode}',
    };
    return AuthException(code, retryAfterSeconds: e.retryAfterSeconds);
  }
}
