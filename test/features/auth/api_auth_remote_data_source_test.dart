import 'dart:convert';

import 'package:app_elsa_360/core/config/app_config.dart';
import 'package:app_elsa_360/core/network/api_client.dart';
import 'package:app_elsa_360/features/auth/data/datasources/api/api_auth_remote_data_source.dart';
import 'package:app_elsa_360/features/auth/data/datasources/auth_exception.dart';
import 'package:app_elsa_360/features/auth/data/datasources/cognito/cognito_access_token_provider.dart';
import 'package:app_elsa_360/features/auth/data/datasources/cognito/cognito_auth_client.dart';
import 'package:app_elsa_360/features/auth/data/datasources/cognito/cognito_token_storage.dart';
import 'package:app_elsa_360/features/auth/data/datasources/fake_auth_remote_data_source.dart';
import 'package:app_elsa_360/features/auth/data/models/auth_session_model.dart';
import 'package:app_elsa_360/features/auth/data/models/cognito_tokens_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'cognito_social_auth_data_source_test.dart' show jwt;

const cognito = CognitoConfig(
  region: 'us-east-1',
  userPoolId: 'us-east-1_TEST',
  clientId: 'client-123',
  domain: 'auth.ejemplo.co',
  redirectUri: 'elsa360://elsa360.com/grant',
);

const config = AppConfig(
  environment: AppEnvironment.qa,
  cognito: cognito,
  apiBaseUrl: 'https://api.qa.elsa360.com',
);

final now = DateTime.utc(2026, 12, 17, 12);

String token({Duration valid = const Duration(hours: 1)}) => jwt({
  'sub': 'sub-1',
  'email': 'laura@ejemplo.co',
  'name': 'Laura del token',
  'exp': now.add(valid).millisecondsSinceEpoch ~/ 1000,
});

Map<String, Object?> tokens({Duration valid = const Duration(hours: 1)}) => {
  'id_token': token(valid: valid),
  'access_token': token(valid: valid),
  'refresh_token': 'refresh',
  'expires_in': 3600,
  'token_type': 'Bearer',
};

/// Respuesta del servidor simulado: estado y cuerpo.
typedef Reply = (int, Object?);

void main() {
  late InMemoryCognitoTokenStorage storage;
  late List<http.Request> requests;
  late Map<String, Reply Function(http.Request)> routes;

  ApiAuthRemoteDataSource build() {
    final client = MockClient((request) async {
      requests.add(request);
      final key = '${request.method} ${request.url.path}';
      final handler = routes[key];
      if (handler == null) return http.Response('', 404);
      final (status, body) = handler(request);
      // JSON en UTF-8, como lo manda el servidor.
      return http.Response.bytes(
        body == null ? const [] : utf8.encode(jsonEncode(body)),
        status,
        headers: status == 429 ? {'retry-after': '90'} : const {},
      );
    });
    final cognitoClient = CognitoAuthClient(config: cognito, client: client);
    return ApiAuthRemoteDataSource(
      api: ApiClient(
        config: config,
        client: client,
        tokens: CognitoAccessTokenProvider(
          storage: storage,
          client: cognitoClient,
          clock: () => now,
        ),
      ),
      tokens: storage,
      cognito: cognitoClient,
      referrals: FakeAuthRemoteDataSource(latency: Duration.zero),
    );
  }

  Map<String, dynamic> body(http.Request r) =>
      jsonDecode(r.body) as Map<String, dynamic>;

  List<String> calls() =>
      requests.map((r) => '${r.method} ${r.url.path}').toList();

  setUp(() {
    storage = InMemoryCognitoTokenStorage();
    requests = [];
    routes = {
      'POST /v1/auth/password/login': (_) => (200, tokens()),
      'GET /v1/account': (_) => (
        200,
        {
          'id': 'acc-1',
          'email': 'laura@ejemplo.co',
          'full_name': 'Laura Gómez',
        },
      ),
      'GET /v1/account/consents': (_) => (
        200,
        {
          'items': [
            {'type': 'tos', 'action': 'granted', 'version': '3'},
            {'type': 'privacy', 'action': 'granted', 'version': '2'},
            {'type': 'email_news', 'action': null},
          ],
          'next_cursor': null,
        },
      ),
    };
  });

  group('entrar con correo', () {
    test('guarda los tokens y arma la sesión con la cuenta', () async {
      final session = await build().signInWithEmail('laura@ejemplo.co', 'x');

      expect(session.status, AuthStatusModel.authenticated);
      expect(session.user!.id, 'acc-1');
      expect(session.user!.name, 'Laura Gómez');
      expect(storage.tokens!.refreshToken, 'refresh');

      final login = requests.first;
      expect(login.headers.containsKey('Authorization'), isFalse);
      expect(body(login), {
        'email': 'laura@ejemplo.co',
        'password': 'x',
        'channel': 'mobile',
      });
      // Las protegidas van con el token de acceso.
      expect(requests[1].headers['Authorization'], startsWith('Bearer '));
    });

    test('si la cuenta no trae nombre usa el del ID token', () async {
      routes['GET /v1/account'] = (_) => (200, {'account': {}});
      final session = await build().signInWithEmail('laura@ejemplo.co', 'x');
      expect(session.user!.name, 'Laura del token');
      expect(session.user!.id, 'sub-1');
    });

    test('términos sin aceptar o desactualizados → termsPending', () async {
      routes['GET /v1/account/consents'] = (_) => (
        200,
        {
          'items': [
            {'type': 'tos', 'action': 'granted', 'outdated': true},
            {'type': 'privacy', 'action': 'granted'},
          ],
        },
      );
      final session = await build().signInWithEmail('laura@ejemplo.co', 'x');
      expect(session.status, AuthStatusModel.termsPending);
    });

    test(
      'cuenta desactivada → deactivated con la fecha para reactivar',
      () async {
        routes['GET /v1/account'] = (_) => (
          200,
          {
            'id': 'acc-1',
            'status': 'deactivated',
            'deactivated_at': '2026-12-01T00:00:00Z',
          },
        );
        final session = await build().signInWithEmail('laura@ejemplo.co', 'x');
        expect(session.status, AuthStatusModel.deactivated);
        expect(session.reactivableUntil, DateTime.utc(2026, 12, 31));
        expect(calls(), isNot(contains('GET /v1/account/consents')));
      },
    );

    for (final (code, status, expected) in [
      ('AUTH_INVALID_CREDENTIALS', 401, AuthException.invalidCredentials),
      ('AUTH_LINK_REQUIRED', 409, AuthException.linkRequired),
      (
        'AUTH_PASSWORD_RESET_REQUIRED',
        409,
        AuthException.passwordResetRequired,
      ),
      ('AUTH_ACCOUNT_DEACTIVATED', 403, AuthException.forbidden),
      ('SYS_UNAVAILABLE', 503, AuthException.network),
    ]) {
      test('$code → $expected', () async {
        routes['POST /v1/auth/password/login'] = (_) =>
            (status, {'code': code});
        await expectLater(
          build().signInWithEmail('laura@ejemplo.co', 'x'),
          throwsA(isA<AuthException>().having((e) => e.code, 'code', expected)),
        );
        expect(storage.tokens, isNull);
      });
    }
  });

  group('registro', () {
    test('signUp manda el formulario y queda pendiente de verificar', () async {
      routes['POST /v1/auth/signup'] = (_) => (202, null);
      final session = await build().signUp(
        name: 'Ana Torres',
        email: 'ana@ejemplo.co',
        password: 'larga-y-facil',
      );

      expect(session.status, AuthStatusModel.pendingVerification);
      expect(session.pendingEmail, 'ana@ejemplo.co');
      expect(body(requests.single), {
        'email': 'ana@ejemplo.co',
        'password': 'larga-y-facil',
        'full_name': 'Ana Torres',
        'terms_accepted': true,
        'lang': 'es',
        'channel': 'mobile',
      });
      expect(storage.tokens, isNull);
    });

    test('verificar confirma, entra solo y registra los términos', () async {
      routes['POST /v1/auth/signup'] = (_) => (202, null);
      routes['POST /v1/auth/signup/confirmation'] = (_) => (204, null);
      var accepted = false;
      routes['GET /v1/account/consents'] = (_) => (
        200,
        {
          'items': [
            {'type': 'tos', 'action': accepted ? 'granted' : null},
          ],
        },
      );
      routes['POST /v1/account/consents'] = (_) {
        accepted = true;
        return (201, {'type': 'tos', 'action': 'granted'});
      };

      final remote = build();
      await remote.signUp(
        name: 'Ana Torres',
        email: 'ana@ejemplo.co',
        password: 'larga-y-facil',
      );
      final session = await remote.verifyEmail('ana@ejemplo.co', '123456');

      expect(session.status, AuthStatusModel.authenticated);
      final login = requests.firstWhere(
        (r) => r.url.path == '/v1/auth/password/login',
      );
      expect(body(login)['password'], 'larga-y-facil');
      final consent = requests.lastWhere(
        (r) => r.method == 'POST' && r.url.path == '/v1/account/consents',
      );
      expect(body(consent), {
        'type': 'tos',
        'action': 'granted',
        'surface': 'signup',
      });
      expect(consent.headers['Idempotency-Key'], isNotNull);
    });

    test('sin la contraseña en memoria (app reiniciada) pide entrar', () async {
      routes['POST /v1/auth/signup/confirmation'] = (_) => (204, null);
      final session = await build().verifyEmail('ana@ejemplo.co', '123456');
      expect(session.status, AuthStatusModel.unauthenticated);
    });

    test('código inválido y reenvío con espera', () async {
      routes['POST /v1/auth/signup/confirmation'] = (_) =>
          (422, {'code': 'AUTH_CODE_INVALID'});
      await expectLater(
        build().verifyEmail('ana@ejemplo.co', '000000'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            AuthException.invalidCode,
          ),
        ),
      );

      routes['POST /v1/auth/signup/resend'] = (_) => (202, null);
      expect(await build().resendVerificationCode('ana@ejemplo.co'), 120);

      routes['POST /v1/auth/signup/resend'] = (_) =>
          (429, {'code': 'LIM_RATE_LIMITED'});
      await expectLater(
        build().resendVerificationCode('ana@ejemplo.co'),
        throwsA(
          isA<AuthException>()
              .having((e) => e.code, 'code', AuthException.tooManyRequests)
              .having((e) => e.retryAfterSeconds, 'espera', 90),
        ),
      );
    });
  });

  test('recuperar contraseña: forgot y reset', () async {
    routes['POST /v1/auth/password/forgot'] = (_) => (202, null);
    routes['POST /v1/auth/password/reset'] = (_) => (204, null);
    final remote = build();
    await remote.requestPasswordReset('laura@ejemplo.co');
    await remote.confirmPasswordReset(
      email: 'laura@ejemplo.co',
      code: '123456',
      newPassword: 'otra-larga',
    );
    expect(body(requests.last), {
      'email': 'laura@ejemplo.co',
      'code': '123456',
      'new_password': 'otra-larga',
    });
  });

  group('con sesión guardada', () {
    setUp(() {
      storage.tokens = CognitoTokensModel.fromJson(tokens());
    });

    test('currentSession sin tokens no llama al servidor', () async {
      storage.tokens = null;
      final session = await build().currentSession();
      expect(session.status, AuthStatusModel.unauthenticated);
      expect(requests, isEmpty);
    });

    test('token vencido: refresca en Cognito antes de llamar', () async {
      storage.tokens = CognitoTokensModel.fromJson(
        tokens(valid: const Duration(hours: -1)),
      );
      routes['POST /oauth2/token'] = (_) => (200, tokens());
      final session = await build().currentSession();

      expect(session.status, AuthStatusModel.authenticated);
      expect(calls().first, 'POST /oauth2/token');
      expect(storage.tokens!.refreshToken, 'refresh');
    });

    test('varios pedidos con el token vencido comparten un refresh', () async {
      storage.tokens = CognitoTokensModel.fromJson(
        tokens(valid: const Duration(hours: -1)),
      );
      routes['POST /oauth2/token'] = (_) => (200, tokens());
      final provider = CognitoAccessTokenProvider(
        storage: storage,
        client: CognitoAuthClient(
          config: cognito,
          client: MockClient((r) async {
            requests.add(r);
            return http.Response(jsonEncode(tokens()), 200);
          }),
        ),
        clock: () => now,
      );
      final results = await Future.wait([
        provider.accessToken(),
        provider.accessToken(),
        provider.refreshAccessToken(),
      ]);
      expect(results.toSet(), hasLength(1));
      expect(calls().where((c) => c == 'POST /oauth2/token'), hasLength(1));
    });

    test('refresh vencido: borra los tokens y queda sin sesión', () async {
      storage.tokens = CognitoTokensModel.fromJson(
        tokens(valid: const Duration(hours: -1)),
      );
      routes['POST /oauth2/token'] = (_) => (400, {'error': 'invalid_grant'});
      final session = await build().currentSession();

      expect(session.status, AuthStatusModel.unauthenticated);
      expect(storage.tokens, isNull);
    });

    test('sin conexión: lanza network y conserva los tokens', () async {
      routes['GET /v1/account'] = (_) => throw http.ClientException('sin red');
      await expectLater(
        build().currentSession(),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            AuthException.network,
          ),
        ),
      );
      expect(storage.tokens, isNotNull);
    });

    test('aceptar términos registra cada pendiente', () async {
      var pending = true;
      routes['GET /v1/account/consents'] = (_) => (
        200,
        {
          'items': [
            {'type': 'tos', 'action': 'granted', 'outdated': pending},
          ],
        },
      );
      routes['POST /v1/account/consents'] = (_) {
        pending = false;
        return (201, {});
      };
      final session = await build().acceptTerms();

      expect(session.status, AuthStatusModel.authenticated);
      final post = requests.firstWhere((r) => r.method == 'POST');
      expect(body(post)['surface'], 'policy_update_modal');
    });

    test('desactivar y reactivar usan la cuenta que responde', () async {
      routes['DELETE /v1/account'] = (_) => (
        200,
        {
          'id': 'acc-1',
          'status': 'deactivated',
          'grace_ends_at': '2027-01-16T00:00:00Z',
        },
      );
      routes['POST /v1/account/reactivation'] = (_) => (
        200,
        {'id': 'acc-1', 'status': 'active', 'full_name': 'Laura Gómez'},
      );
      final remote = build();

      final off = await remote.deactivateAccount('acc-1', '', '');
      expect(off.status, AuthStatusModel.deactivated);
      expect(off.reactivableUntil, DateTime.utc(2027, 1, 16));
      expect(storage.tokens, isNotNull);

      final on = await remote.reactivateAccount();
      expect(on.status, AuthStatusModel.authenticated);
    });

    test('salir avisa al servidor, revoca en Cognito y borra', () async {
      routes['POST /v1/auth/logout'] = (_) => (200, {});
      routes['POST /oauth2/revoke'] = (_) => (200, {});
      await build().signOut();

      expect(calls(), ['POST /v1/auth/logout', 'POST /oauth2/revoke']);
      expect(requests.first.headers['Authorization'], startsWith('Bearer '));
      expect(storage.tokens, isNull);
    });

    test('salir sin conexión igual borra en el teléfono', () async {
      routes['POST /v1/auth/logout'] = (_) => throw http.ClientException('x');
      routes['POST /oauth2/revoke'] = (_) => throw http.ClientException('x');
      await build().signOut();
      expect(storage.tokens, isNull);
    });

    test('eliminar: borra la cuenta en el servidor y sale', () async {
      routes['DELETE /v1/account'] = (_) => (200, {'status': 'deactivated'});
      routes['POST /v1/auth/logout'] = (_) => (200, {});
      routes['POST /oauth2/revoke'] = (_) => (200, {});
      await build().deleteAccount('acc-1');

      expect(calls().first, 'DELETE /v1/account');
      expect(storage.tokens, isNull);
    });
  });
}
