import 'package:app_elsa_360/app/router/app_routes.dart';
import 'package:app_elsa_360/app/router/auth_redirect.dart';
import 'package:app_elsa_360/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sin sesión va a Entrada, salvo pantallas públicas', () {
    const s = AuthStatus.unauthenticated;
    expect(authRedirect(s, AppRoutes.home), AppRoutes.login);
    expect(authRedirect(s, AppRoutes.splash), AppRoutes.login);
    expect(authRedirect(s, AppRoutes.verify), AppRoutes.login);
    expect(authRedirect(s, AppRoutes.login), isNull);
    expect(authRedirect(s, AppRoutes.register), isNull);
    expect(authRedirect(s, AppRoutes.resetPassword), isNull);
  });

  test('con sesión va a Inicio', () {
    const s = AuthStatus.authenticated;
    expect(authRedirect(s, AppRoutes.login), AppRoutes.home);
    expect(authRedirect(s, AppRoutes.register), AppRoutes.home);
    expect(authRedirect(s, AppRoutes.splash), AppRoutes.home);
    expect(authRedirect(s, AppRoutes.home), isNull);
  });

  test('estados intermedios', () {
    expect(authRedirect(AuthStatus.unknown, AppRoutes.login), AppRoutes.splash);
    expect(
      authRedirect(AuthStatus.pendingVerification, AppRoutes.register),
      AppRoutes.verify,
    );
    expect(
      authRedirect(AuthStatus.deactivated, AppRoutes.login),
      AppRoutes.deactivated,
    );
    // Términos: la hoja sale sobre Entrar o sobre Inicio.
    expect(authRedirect(AuthStatus.termsPending, AppRoutes.login), isNull);
    expect(authRedirect(AuthStatus.termsPending, AppRoutes.home), isNull);
    expect(
      authRedirect(AuthStatus.termsPending, AppRoutes.splash),
      AppRoutes.home,
    );
  });

  test('la galería del sistema de diseño se abre con cualquier estado', () {
    for (final s in AuthStatus.values) {
      expect(authRedirect(s, AppRoutes.designSystem), isNull);
    }
  });
}
