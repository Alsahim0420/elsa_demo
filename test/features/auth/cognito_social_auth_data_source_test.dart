import 'dart:convert';

import 'package:app_elsa_360/core/config/app_config.dart';
import 'package:app_elsa_360/features/auth/data/datasources/auth_exception.dart';
import 'package:app_elsa_360/features/auth/data/datasources/cognito/cognito_auth_client.dart';
import 'package:app_elsa_360/features/auth/data/datasources/cognito/cognito_social_auth_data_source.dart';
import 'package:app_elsa_360/features/auth/data/datasources/cognito/cognito_token_storage.dart';
import 'package:app_elsa_360/features/auth/data/datasources/cognito/pkce.dart';
import 'package:app_elsa_360/features/auth/data/models/auth_session_model.dart';
import 'package:app_elsa_360/features/auth/data/models/cognito_tokens_model.dart';
import 'package:app_elsa_360/features/auth/domain/entities/social_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const config = CognitoConfig(
  region: 'us-east-1',
  userPoolId: 'us-east-1_TEST',
  clientId: 'client-123',
  domain: 'auth.ejemplo.co',
  redirectUri: 'elsa360://elsa360.com/grant',
);

final now = DateTime.utc(2026, 12, 9, 12);

/// JWT sin firma válida (el cliente no la verifica).
String jwt(Map<String, dynamic> claims) {
  String b64(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${b64({'alg': 'RS256'})}.${b64(claims)}.firma';
}

String idToken({DateTime? exp, String? iss, String? name = 'Laura Gómez'}) =>
    jwt({
      'sub': 'sub-1',
      'email': 'laura@ejemplo.co',
      'name': ?name,
      'aud': config.clientId,
      'iss': iss ?? config.issuer,
      'exp':
          (exp ?? now.add(const Duration(hours: 1))).millisecondsSinceEpoch ~/
          1000,
    });

Map<String, String> tokenResponse({String? id, bool withRefresh = true}) => {
  'id_token': id ?? idToken(),
  'access_token': 'access',
  'refresh_token': ?(withRefresh ? 'refresh' : null),
  'token_type': 'Bearer',
};

void main() {
  late InMemoryCognitoTokenStorage storage;
  late List<http.Request> requests;
  late Map<String, Object?> Function(http.Request) respond;
  late String? lastAuthorizeUrl;
  late Future<String> Function(Uri authorize) browser;

  CognitoSocialAuthDataSource build() {
    final client = MockClient((request) async {
      requests.add(request);
      final body = respond(request);
      final status = (body['_status'] as int?) ?? 200;
      return http.Response(jsonEncode(body..remove('_status')), status);
    });
    return CognitoSocialAuthDataSource(
      config: config,
      client: CognitoAuthClient(config: config, client: client),
      storage: storage,
      clock: () => now,
      webAuthenticate: (url, scheme) {
        expect(scheme, 'elsa360');
        lastAuthorizeUrl = url;
        return browser(Uri.parse(url));
      },
    );
  }

  /// Simula la Hosted UI: vuelve al callback con el `state` recibido.
  Future<String> approve(Uri authorize) async =>
      'elsa360://elsa360.com/grant?code=abc&state=${authorize.queryParameters['state']}';

  setUp(() {
    storage = InMemoryCognitoTokenStorage();
    requests = [];
    respond = (_) => tokenResponse();
    lastAuthorizeUrl = null;
    browser = approve;
  });

  test('PKCE: challenge = BASE64URL(SHA256(verifier)) sin relleno', () {
    // Vector calculado con hashlib de Python (implementación independiente).
    expect(
      Pkce.challengeFor('elsa360-verificador-pkce-de-prueba-0123456789'),
      'xhuCqAnsgM8mn3T7qHR3ikhe8JWZ8ic4Hf-92-UzmGQ',
    );
    final p = Pkce.generate();
    expect(p.verifier.length, 64);
    expect(p.verifier, matches(RegExp(r'^[A-Za-z0-9\-._~]+$')));
    expect(p.challenge, Pkce.challengeFor(p.verifier));
    expect(p.challenge, isNot(contains('=')));
  });

  test(
    'entrar con Google: URL de la Hosted UI, intercambio y sesión',
    () async {
      final session = await build().signIn(SocialProvider.google);

      final authorize = Uri.parse(lastAuthorizeUrl!);
      expect(authorize.host, 'auth.ejemplo.co');
      expect(authorize.path, '/oauth2/authorize');
      expect(
        authorize.queryParameters,
        containsPair('identity_provider', 'Google'),
      );
      expect(
        authorize.queryParameters,
        containsPair('client_id', 'client-123'),
      );
      expect(
        authorize.queryParameters,
        containsPair('code_challenge_method', 'S256'),
      );
      expect(authorize.queryParameters['scope'], 'openid email profile');

      final token = requests.single;
      expect(token.url.toString(), 'https://auth.ejemplo.co/oauth2/token');
      expect(token.bodyFields['grant_type'], 'authorization_code');
      expect(token.bodyFields['code'], 'abc');
      expect(token.bodyFields['redirect_uri'], 'elsa360://elsa360.com/grant');
      // El verifier enviado corresponde al challenge de la URL.
      expect(
        Pkce.challengeFor(token.bodyFields['code_verifier']!),
        authorize.queryParameters['code_challenge'],
      );

      expect(session.status, AuthStatusModel.authenticated);
      expect(session.user?.id, 'sub-1');
      expect(session.user?.name, 'Laura Gómez');
      expect(storage.tokens?.refreshToken, 'refresh');
    },
  );

  test(
    'Apple usa el proveedor SignInWithApple y el correo como nombre',
    () async {
      respond = (_) => tokenResponse(id: idToken(name: null));
      final session = await build().signIn(SocialProvider.apple);
      expect(
        Uri.parse(lastAuthorizeUrl!).queryParameters['identity_provider'],
        'SignInWithApple',
      );
      expect(session.user?.name, 'laura');
    },
  );

  test('cerrar el navegador = cancelado, sin llamar a Cognito', () async {
    browser = (_) async =>
        throw PlatformException(code: 'CANCELED', message: 'cancelado');
    await expectLater(
      build().signIn(SocialProvider.google),
      throwsA(
        isA<AuthException>().having(
          (e) => e.code,
          'code',
          AuthException.cancelled,
        ),
      ),
    );
    expect(requests, isEmpty);
  });

  test('rechazar el permiso (access_denied) = cancelado', () async {
    browser = (_) async =>
        'elsa360://elsa360.com/grant?error=access_denied&error_description=x';
    await expectLater(
      build().signIn(SocialProvider.google),
      throwsA(isA<AuthException>().having((e) => e.code, 'code', 'cancelled')),
    );
  });

  test('state distinto se rechaza (protección CSRF)', () async {
    browser = (_) async => 'elsa360://elsa360.com/grant?code=abc&state=otro';
    await expectLater(
      build().signIn(SocialProvider.google),
      throwsA(isA<AuthException>().having((e) => e.code, 'code', 'expired')),
    );
    expect(requests, isEmpty);
  });

  test(
    'código vencido (invalid_grant) = «Tu intento de entrar venció»',
    () async {
      respond = (_) => {'error': 'invalid_grant', '_status': 400};
      await expectLater(
        build().signIn(SocialProvider.google),
        throwsA(isA<AuthException>().having((e) => e.code, 'code', 'expired')),
      );
      expect(storage.tokens, isNull);
    },
  );

  test('token de otro User Pool se rechaza', () async {
    respond = (_) => tokenResponse(id: idToken(iss: 'https://otro'));
    await expectLater(
      build().signIn(SocialProvider.google),
      throwsA(isA<AuthException>().having((e) => e.code, 'code', 'forbidden')),
    );
  });

  group('restaurar sesión', () {
    test('sin tokens guardados → null', () async {
      expect(await build().restoreSession(), isNull);
    });

    test('token vigente → sesión sin llamar a Cognito', () async {
      storage.tokens = CognitoTokensModel.fromJson(tokenResponse());
      final s = await build().restoreSession();
      expect(s?.user?.email, 'laura@ejemplo.co');
      expect(requests, isEmpty);
    });

    test('token vencido → refresca y conserva el refresh token', () async {
      storage.tokens = CognitoTokensModel.fromJson(
        tokenResponse(id: idToken(exp: now.subtract(const Duration(hours: 1)))),
      );
      respond = (_) => tokenResponse(withRefresh: false);
      final s = await build().restoreSession();

      expect(s?.status, AuthStatusModel.authenticated);
      expect(requests.single.bodyFields, {
        'grant_type': 'refresh_token',
        'client_id': 'client-123',
        'refresh_token': 'refresh',
      });
      expect(storage.tokens?.refreshToken, 'refresh');
    });

    test('refresh vencido → borra tokens y pide entrar', () async {
      storage.tokens = CognitoTokensModel.fromJson(
        tokenResponse(id: idToken(exp: now.subtract(const Duration(hours: 1)))),
      );
      respond = (_) => {'error': 'invalid_grant', '_status': 400};
      expect(await build().restoreSession(), isNull);
      expect(storage.tokens, isNull);
    });

    test('sin conexión → null pero conserva los tokens', () async {
      storage.tokens = CognitoTokensModel.fromJson(
        tokenResponse(id: idToken(exp: now.subtract(const Duration(hours: 1)))),
      );
      respond = (_) => {'_status': 503};
      expect(await build().restoreSession(), isNull);
      expect(storage.tokens, isNotNull);
    });
  });

  test('salir borra los tokens y revoca el refresh token', () async {
    storage.tokens = CognitoTokensModel.fromJson(tokenResponse());
    await build().signOut();
    expect(storage.tokens, isNull);
    expect(requests.single.url.path, '/oauth2/revoke');
    expect(requests.single.bodyFields, {
      'token': 'refresh',
      'client_id': 'client-123',
    });
  });

  test('AppConfig: un ambiente real sin variables falla al arrancar', () {
    const empty = CognitoConfig(
      region: '',
      userPoolId: '',
      clientId: '',
      domain: '',
      redirectUri: '',
    );
    expect(
      const AppConfig(environment: AppEnvironment.qa, cognito: empty).validate,
      throwsStateError,
    );
    expect(
      const AppConfig(
        environment: AppEnvironment.local,
        cognito: empty,
      ).validate,
      returnsNormally,
    );
    const wrongScheme = CognitoConfig(
      region: 'us-east-1',
      userPoolId: 'p',
      clientId: 'c',
      domain: 'd',
      redirectUri: 'otraapp://cb',
    );
    expect(
      const AppConfig(
        environment: AppEnvironment.prod,
        cognito: wrongScheme,
      ).validate,
      throwsStateError,
    );
  });
}
