import '../../features/auth/domain/entities/auth_session.dart';
import '../../features/onboarding/domain/entities/onboarding_progress.dart';
import 'app_routes.dart';
import 'auth_redirect.dart';

/// Redirección según la sesión y el onboarding. Devuelve la ruta a la que
/// hay que ir, o `null` si [location] está permitida.
///
/// - Sin sesión completa → lo decide [authRedirect] (Entrada, Verifica…).
/// - Con sesión y el progreso cargando → vista de carga.
/// - Con sesión y pasos del onboarding sin completar → onboarding en
///   páginas (objetivo … dispositivo), antes de Inicio.
/// - Con sesión y la entrada hecha → Inicio (o «Sincroniza tus
///   dispositivos»).
String? appRedirect(
  AuthStatus auth,
  OnboardingStage onboarding,
  String location,
) {
  if (AppRoutes.open.contains(location)) return null;
  if (auth != AuthStatus.authenticated) return authRedirect(auth, location);
  String? only(String route) => location == route ? null : route;
  return switch (onboarding) {
    OnboardingStage.unknown => only(AppRoutes.splash),
    OnboardingStage.entryPending => only(AppRoutes.onboardingEntry),
    OnboardingStage.done =>
      AppRoutes.signedIn.contains(location) ? null : AppRoutes.home,
  };
}

/// ¿Se puede abrir ya el destino de una notificación? Solo con la sesión
/// completa (sin la hoja de términos encima) y el onboarding hecho. Si no,
/// se guarda y se abre al llegar a Inicio; [authRedirect] no cambia.
bool canOpenDestination(AuthStatus auth, OnboardingStage onboarding) =>
    auth == AuthStatus.authenticated && onboarding == OnboardingStage.done;
