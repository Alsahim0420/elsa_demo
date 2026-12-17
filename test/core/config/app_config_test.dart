import 'package:app_elsa_360/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

/// URL de las APIs por ambiente y validación al arrancar.
void main() {
  const cognito = CognitoConfig(
    region: 'us-east-1',
    userPoolId: 'us-east-1_x',
    clientId: 'cliente',
    domain: 'auth.elsa360.com',
    redirectUri: 'elsa360://elsa360.com/grant',
  );

  AppConfig config(AppEnvironment env, String api) =>
      AppConfig(environment: env, cognito: cognito, apiBaseUrl: api);

  test('arma la URL del endpoint con o sin barra final', () {
    for (final base in [
      'https://api.elsa360.com/',
      'https://api.elsa360.com',
    ]) {
      expect(
        config(AppEnvironment.prod, base).api('/me/club/balance').toString(),
        'https://api.elsa360.com/me/club/balance',
      );
    }
    expect(
      config(
        AppEnvironment.dev,
        'https://api.dev.elsa360.com',
      ).api('store/products', {'category': 'jersey'}).toString(),
      'https://api.dev.elsa360.com/store/products?category=jersey',
    );
  });

  test('un ambiente real exige una API https', () {
    expect(
      () => config(AppEnvironment.qa, 'https://api.qa.elsa360.com').validate(),
      returnsNormally,
    );
    expect(() => config(AppEnvironment.dev, '').validate(), throwsStateError);
    expect(
      () => config(AppEnvironment.prod, 'http://api.elsa360.com').validate(),
      throwsStateError,
    );
  });

  test('local no necesita API (todo simulado)', () {
    expect(() => config(AppEnvironment.local, '').validate(), returnsNormally);
    expect(config(AppEnvironment.local, '').usesCognito, isFalse);
  });
}
