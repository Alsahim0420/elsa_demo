/// Nombres de ruta de la app.
abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/registro';
  static const verify = '/verificar';
  static const resetPassword = '/recuperar';
  static const deactivated = '/cuenta-desactivada';
  static const home = '/inicio';
  static const designSystem = '/sistema-de-diseno';

  /// Pantallas que se ven sin sesión.
  static const public = {login, register, resetPassword};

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
