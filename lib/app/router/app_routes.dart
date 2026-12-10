/// Nombres de ruta de la app.
abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/registro';
  static const verify = '/verificar';
  static const resetPassword = '/recuperar';
  static const deactivated = '/cuenta-desactivada';
  static const home = '/inicio';

  /// Pantalla de dispositivo de la entrada a la app (onboarding).
  static const onboardingEntry = '/bienvenida';

  /// Pantalla de dispositivo desde «Sincroniza tus dispositivos».
  static const devices = '/dispositivos';
  static const designSystem = '/sistema-de-diseno';

  /// Objetivos y plan (Penpot · 03).
  static const goal = '/objetivo';
  static const racePlanEntry = '/plan-de-carrera/nuevo';
  static const ownRace = '/mi-propia-carrera';
  static const racePlanSetup = '/plan-de-carrera/datos';
  static const racePlan = '/plan-de-carrera';
  static const session = '/sesion';

  /// Pantallas que se ven sin sesión.
  static const public = {login, register, resetPassword};

  /// Pantallas con sesión y la entrada hecha.
  static const signedIn = {
    home,
    devices,
    goal,
    racePlanEntry,
    ownRace,
    racePlanSetup,
    racePlan,
    session,
  };

  /// Accesibles con cualquier estado (herramientas internas).
  static const open = {designSystem};
}

/// Argumentos de [AppRoutes.login].
class LoginArgs {
  const LoginArgs({this.passwordUpdated = false});

  /// Muestra «Contraseña actualizada con éxito».
  final bool passwordUpdated;
}

/// Argumentos de [AppRoutes.register].
class RegisterArgs {
  const RegisterArgs({this.referralCode});
  final String? referralCode;
}

/// Argumentos de [AppRoutes.resetPassword].
class ResetPasswordArgs {
  const ResetPasswordArgs({this.email = ''});

  /// Correo ya escrito en Entrada, para no repetirlo.
  final String email;
}

/// Pestañas de Inicio (navegación inferior), en orden.
enum HomeTab { home, training, coach, community, profile }

/// Argumentos de [AppRoutes.home]: la pestaña que se abre.
class HomeArgs {
  const HomeArgs({this.tab = HomeTab.home});
  final HomeTab tab;
}

/// Argumentos de [AppRoutes.goal].
class GoalArgs {
  const GoalArgs(this.goalId);
  final String goalId;
}

/// Argumentos de [AppRoutes.racePlanSetup] y [AppRoutes.racePlan].
class RacePlanArgs {
  const RacePlanArgs(this.goalId);
  final String goalId;
}

/// Argumentos de [AppRoutes.session].
class SessionArgs {
  const SessionArgs(this.sessionId);
  final String sessionId;
}
