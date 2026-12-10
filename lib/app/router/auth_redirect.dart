import '../../features/auth/domain/entities/auth_session.dart';
import 'app_routes.dart';

/// Redirección según la sesión. Devuelve la ruta a la que hay que ir, o
/// `null` si [location] está permitida.
///
/// - Sin sesión → Entrada (salvo registro y recuperar contraseña).
/// - Con sesión → Inicio.
/// - Verificación pendiente → Verifica tu cuenta.
/// - Cuenta desactivada → Cuenta desactivada.
/// - Términos pendientes → se queda en Entrada o Crear cuenta (la hoja sale
///   encima) o va a Inicio (la hoja sale sobre Inicio).
String? authRedirect(AuthStatus status, String location) {
  if (AppRoutes.open.contains(location)) return null;
  String? only(String route) => location == route ? null : route;
  return switch (status) {
    AuthStatus.unknown => only(AppRoutes.splash),
    AuthStatus.unauthenticated =>
      AppRoutes.public.contains(location) ? null : AppRoutes.login,
    AuthStatus.pendingVerification => only(AppRoutes.verify),
    AuthStatus.deactivated => only(AppRoutes.deactivated),
    AuthStatus.termsPending =>
      {AppRoutes.login, AppRoutes.register, AppRoutes.home}.contains(location)
          ? null
          : AppRoutes.home,
    AuthStatus.authenticated => only(AppRoutes.home),
  };
}
