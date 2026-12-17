/// Ambiente de la app. Se elige en compilación con
/// `--dart-define-from-file=.env.qa` (ver `.env.example`).
enum AppEnvironment {
  /// Sin `.env`: acceso simulado (desarrollo local y tests).
  local,
  dev,
  qa,
  prod,
}

/// Configuración de Amazon Cognito (Hosted UI + OAuth 2.0 con PKCE).
class CognitoConfig {
  const CognitoConfig({
    required this.region,
    required this.userPoolId,
    required this.clientId,
    required this.domain,
    required this.redirectUri,
    this.scopes = const ['openid', 'email', 'profile'],
  });

  /// Esquema registrado en `AndroidManifest.xml` para recibir el callback.
  static const callbackScheme = 'elsa360';

  final String region;
  final String userPoolId;
  final String clientId;

  /// Dominio de la Hosted UI, sin `https://`.
  final String domain;
  final String redirectUri;
  final List<String> scopes;

  bool get isConfigured =>
      region.isNotEmpty &&
      userPoolId.isNotEmpty &&
      clientId.isNotEmpty &&
      domain.isNotEmpty &&
      redirectUri.isNotEmpty;

  Uri get authorizeUri => Uri.https(domain, '/oauth2/authorize');
  Uri get tokenUri => Uri.https(domain, '/oauth2/token');
  Uri get revokeUri => Uri.https(domain, '/oauth2/revoke');

  /// Emisor esperado en el `iss` del ID token.
  String get issuer => 'https://cognito-idp.$region.amazonaws.com/$userPoolId';

  /// URL de la Hosted UI que va directo al proveedor ([identityProvider]:
  /// `Google` o `SignInWithApple`, como se llamen en el User Pool).
  Uri authorizeUrl({
    required String identityProvider,
    required String state,
    required String codeChallenge,
  }) => authorizeUri.replace(
    queryParameters: {
      'response_type': 'code',
      'client_id': clientId,
      'redirect_uri': redirectUri,
      'identity_provider': identityProvider,
      'scope': scopes.join(' '),
      'state': state,
      'code_challenge': codeChallenge,
      'code_challenge_method': 'S256',
    },
  );
}

/// Configuración de la app leída de las variables de compilación.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.cognito,
    this.apiBaseUrl = '',
  });

  factory AppConfig.fromEnvironment() {
    const env = String.fromEnvironment('APP_ENV');
    const scopes = String.fromEnvironment(
      'COGNITO_SCOPES',
      defaultValue: 'openid email profile',
    );
    return AppConfig(
      environment: switch (env) {
        'dev' => AppEnvironment.dev,
        'qa' => AppEnvironment.qa,
        'prod' => AppEnvironment.prod,
        _ => AppEnvironment.local,
      },
      cognito: CognitoConfig(
        region: const String.fromEnvironment('COGNITO_REGION'),
        userPoolId: const String.fromEnvironment('COGNITO_USER_POOL_ID'),
        clientId: const String.fromEnvironment('COGNITO_APP_CLIENT_ID'),
        domain: const String.fromEnvironment('COGNITO_DOMAIN'),
        redirectUri: const String.fromEnvironment('COGNITO_REDIRECT_URI'),
        scopes: scopes
            .split(RegExp(r'\s+'))
            .where((s) => s.isNotEmpty)
            .toList(),
      ),
      apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
    );
  }

  final AppEnvironment environment;
  final CognitoConfig cognito;

  /// URL base de las APIs del backend (`API_BASE_URL`): dev
  /// `https://api.dev.elsa360.com`, QA `https://api.qa.elsa360.com` y prod
  /// `https://api.elsa360.com`. Vacía en `local` (todo simulado).
  final String apiBaseUrl;

  /// [apiBaseUrl] sin la barra final; las rutas se agregan con `/…`.
  Uri get apiBaseUri => Uri.parse(apiBaseUrl.replaceFirst(RegExp(r'/+$'), ''));

  /// URL de un endpoint: `api('/me/club/balance')`.
  Uri api(String path, [Map<String, String>? query]) {
    final base = apiBaseUri;
    return base.replace(
      path: '${base.path}${path.startsWith('/') ? path : '/$path'}',
      queryParameters: query,
    );
  }

  /// ¿Se usa Cognito real? En `local` se usa el acceso simulado.
  bool get usesCognito => environment != AppEnvironment.local;

  /// Falla al arrancar si un ambiente real está mal configurado, para no
  /// publicar por error una build con el acceso simulado.
  void validate() {
    if (!usesCognito) return;
    final api = Uri.tryParse(apiBaseUrl);
    if (api == null || api.scheme != 'https' || api.host.isEmpty) {
      throw StateError(
        'API_BASE_URL falta o no es https para ${environment.name}. '
        'Revisa .env.${environment.name} (ver .env.example).',
      );
    }
    if (!cognito.isConfigured) {
      throw StateError(
        'Faltan variables de Cognito para ${environment.name}. '
        'Revisa .env.${environment.name} (ver .env.example).',
      );
    }
    final scheme = Uri.parse(cognito.redirectUri).scheme;
    if (scheme != CognitoConfig.callbackScheme) {
      throw StateError(
        'COGNITO_REDIRECT_URI debe usar el esquema '
        '${CognitoConfig.callbackScheme}:// (registrado en AndroidManifest).',
      );
    }
  }
}
