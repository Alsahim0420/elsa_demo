import 'package:app_elsa_360/app/router/app_redirect.dart';
import 'package:app_elsa_360/app/router/app_routes.dart';
import 'package:app_elsa_360/app/router/auth_redirect.dart';
import 'package:app_elsa_360/features/auth/domain/entities/auth_session.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/onboarding_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const auth = AuthStatus.authenticated;

  test('sin sesión manda a Entrada sin importar el onboarding', () {
    for (final stage in OnboardingStage.values) {
      expect(
        appRedirect(AuthStatus.unauthenticated, stage, AppRoutes.home),
        AppRoutes.login,
      );
      expect(
        appRedirect(
          AuthStatus.unauthenticated,
          stage,
          AppRoutes.onboardingEntry,
        ),
        AppRoutes.login,
      );
    }
  });

  test('con sesión y el progreso cargando espera en la vista de carga', () {
    const s = OnboardingStage.unknown;
    expect(appRedirect(auth, s, AppRoutes.login), AppRoutes.splash);
    expect(appRedirect(auth, s, AppRoutes.home), AppRoutes.splash);
    expect(appRedirect(auth, s, AppRoutes.splash), isNull);
  });

  test('con sesión y la entrada pendiente va a la pantalla de dispositivo', () {
    const s = OnboardingStage.entryPending;
    expect(appRedirect(auth, s, AppRoutes.login), AppRoutes.onboardingEntry);
    expect(appRedirect(auth, s, AppRoutes.home), AppRoutes.onboardingEntry);
    expect(appRedirect(auth, s, AppRoutes.devices), AppRoutes.onboardingEntry);
    expect(appRedirect(auth, s, AppRoutes.onboardingEntry), isNull);
  });

  test('con la entrada hecha va a Inicio', () {
    const s = OnboardingStage.done;
    expect(appRedirect(auth, s, AppRoutes.onboardingEntry), AppRoutes.home);
    expect(appRedirect(auth, s, AppRoutes.login), AppRoutes.home);
    expect(appRedirect(auth, s, AppRoutes.splash), AppRoutes.home);
    expect(appRedirect(auth, s, AppRoutes.home), isNull);
    expect(appRedirect(auth, s, AppRoutes.devices), isNull);
  });

  test('objetivos y plan: con la entrada hecha se permiten; si no, no', () {
    const goals = [
      AppRoutes.goal,
      AppRoutes.racePlanEntry,
      AppRoutes.ownRace,
      AppRoutes.racePlanSetup,
      AppRoutes.racePlan,
      AppRoutes.session,
    ];
    for (final route in goals) {
      expect(appRedirect(auth, OnboardingStage.done, route), isNull);
      expect(
        appRedirect(auth, OnboardingStage.entryPending, route),
        AppRoutes.onboardingEntry,
      );
      expect(
        appRedirect(AuthStatus.unauthenticated, OnboardingStage.done, route),
        AppRoutes.login,
      );
    }
  });

  test('Inicio: con sesión y entrada hecha se queda en Inicio (tenga o no '
      'objetivo: «sin objetivo» se resuelve dentro de Inicio); al salir, '
      'a Entrada', () {
    expect(appRedirect(auth, OnboardingStage.done, AppRoutes.home), isNull);
    expect(
      appRedirect(auth, OnboardingStage.done, AppRoutes.login),
      AppRoutes.home,
    );
    expect(
      appRedirect(auth, OnboardingStage.done, AppRoutes.splash),
      AppRoutes.home,
    );
    expect(
      appRedirect(
        AuthStatus.unauthenticated,
        OnboardingStage.done,
        AppRoutes.home,
      ),
      AppRoutes.login,
    );
    expect(
      authRedirect(AuthStatus.unauthenticated, AppRoutes.home),
      AppRoutes.login,
    );
    expect(authRedirect(auth, AppRoutes.home), isNull);
  });

  test('los estados intermedios de la sesión siguen como antes', () {
    expect(
      appRedirect(
        AuthStatus.pendingVerification,
        OnboardingStage.unknown,
        AppRoutes.home,
      ),
      AppRoutes.verify,
    );
    expect(
      appRedirect(
        AuthStatus.termsPending,
        OnboardingStage.entryPending,
        AppRoutes.home,
      ),
      isNull,
    );
    expect(
      appRedirect(auth, OnboardingStage.entryPending, AppRoutes.designSystem),
      isNull,
    );
  });
}
