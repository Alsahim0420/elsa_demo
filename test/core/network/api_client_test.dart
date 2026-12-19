import 'dart:convert';
import 'dart:io';

import 'package:app_elsa_360/core/config/app_config.dart';
import 'package:app_elsa_360/core/network/access_token_provider.dart';
import 'package:app_elsa_360/core/network/api_client.dart';
import 'package:app_elsa_360/core/network/api_exception.dart';
import 'package:app_elsa_360/core/network/uuid_v7.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const config = AppConfig(
  environment: AppEnvironment.dev,
  cognito: CognitoConfig(
    region: '',
    userPoolId: '',
    clientId: '',
    domain: '',
    redirectUri: '',
  ),
  apiBaseUrl: 'https://api.dev.elsa360.com/',
);

class FakeTokens implements AccessTokenProvider {
  String? token = 'viejo';
  String? fresh = 'nuevo';
  int refreshes = 0;
  Object? error;

  @override
  Future<String?> accessToken() async {
    if (error != null) throw error!;
    return token;
  }

  @override
  Future<String?> refreshAccessToken() async {
    refreshes++;
    token = fresh;
    return fresh;
  }
}

void main() {
  late List<http.Request> requests;
  late FakeTokens tokens;
  var responses = <http.Response>[];

  ApiClient build() {
    final client = MockClient((request) async {
      requests.add(request);
      return responses.removeAt(0);
    });
    return ApiClient(config: config, client: client, tokens: tokens);
  }

  setUp(() {
    requests = [];
    tokens = FakeTokens();
    responses = [];
  });

  http.Response json(Object body, [int status = 200, Map<String, String>? h]) =>
      http.Response(jsonEncode(body), status, headers: h ?? const {});

  test('arma la URL, manda JSON con Bearer y lee la respuesta', () async {
    responses = [
      json({'ok': true}),
    ];
    final result = await build().post('/v1/account/consents', body: {'a': 1});

    expect(result, {'ok': true});
    final r = requests.single;
    expect(r.url.toString(), 'https://api.dev.elsa360.com/v1/account/consents');
    expect(r.headers['Authorization'], 'Bearer viejo');
    expect(r.headers['Content-Type'], startsWith('application/json'));
    expect(r.headers['Accept-Language'], 'es');
    expect(r.headers.containsKey('Idempotency-Key'), isFalse);
    expect(jsonDecode(r.body), {'a': 1});
  });

  test('las públicas van sin token y 202 vacío devuelve null', () async {
    responses = [http.Response('', 202)];
    final result = await build().post(
      '/v1/auth/signup',
      authenticated: false,
      body: {'email': 'a@b.co'},
    );
    expect(result, isNull);
    expect(requests.single.headers.containsKey('Authorization'), isFalse);
  });

  test('Idempotency-Key es un UUIDv7 y se repite en el reintento', () async {
    responses = [
      json({'code': 'AUTH_SESSION_EXPIRED'}, 401),
      json({'ok': true}),
    ];
    await build().post('/v1/x', body: {}, idempotent: true);

    final keys = requests.map((r) => r.headers['Idempotency-Key']).toList();
    expect(keys[0], keys[1]);
    expect(
      keys[0],
      matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab]')),
    );
  });

  test('ante un 401 refresca una vez y reintenta con el token nuevo', () async {
    responses = [
      json({'code': 'AUTH_SESSION_EXPIRED'}, 401),
      json({'ok': true}),
    ];
    await build().get('/v1/account');

    expect(tokens.refreshes, 1);
    expect(requests.last.headers['Authorization'], 'Bearer nuevo');
  });

  test('si el refresh no da token, sale 401 sin reintentar', () async {
    tokens.fresh = null;
    responses = [
      json({'code': 'AUTH_SESSION_EXPIRED'}, 401),
    ];

    await expectLater(
      build().get('/v1/account'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
    expect(requests, hasLength(1));
  });

  test('AUTH_REAUTH_REQUIRED no se arregla refrescando', () async {
    responses = [
      json({'code': 'AUTH_REAUTH_REQUIRED'}, 401),
    ];
    await expectLater(
      build().delete('/v1/account'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          'AUTH_REAUTH_REQUIRED',
        ),
      ),
    );
    expect(tokens.refreshes, 0);
  });

  test('sin sesión no llama al servidor', () async {
    tokens.token = null;
    await expectLater(
      build().get('/v1/account'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          'AUTH_UNAUTHENTICATED',
        ),
      ),
    );
    expect(requests, isEmpty);
  });

  test('lee el código del error, también envuelto, y Retry-After', () async {
    responses = [
      json(
        {
          'error': {'code': 'LIM_RATE_LIMITED'},
        },
        429,
        {'retry-after': '42'},
      ),
    ];
    await expectLater(
      build().post('/v1/auth/signup/resend', authenticated: false, body: {}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', 'LIM_RATE_LIMITED')
            .having((e) => e.retryAfterSeconds, 'retry', 42),
      ),
    );
  });

  test(
    'sin conexión o si el refresh falla por red: ApiException.network',
    () async {
      final offline = ApiClient(
        config: config,
        client: MockClient((_) async => throw const SocketException('sin red')),
        tokens: tokens,
      );
      await expectLater(
        offline.get('/v1/account'),
        throwsA(isA<ApiException>().having((e) => e.isNetwork, 'red', isTrue)),
      );

      tokens.error = Exception('sin red');
      await expectLater(
        build().get('/v1/account'),
        throwsA(isA<ApiException>().having((e) => e.isNetwork, 'red', isTrue)),
      );
    },
  );

  test('uuidV7 lleva el tiempo al inicio y es distinto cada vez', () {
    final at = DateTime.utc(2026, 12, 17);
    final a = uuidV7(now: at);
    final b = uuidV7(now: at);
    expect(a, isNot(b));
    final ms = int.parse(a.replaceAll('-', '').substring(0, 12), radix: 16);
    expect(ms, at.millisecondsSinceEpoch);
  });
}
