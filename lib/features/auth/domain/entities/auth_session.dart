import 'auth_user.dart';

/// En qué punto del acceso está la persona. Decide la redirección.
enum AuthStatus {
  /// Aún no se sabe (arranque).
  unknown,

  /// Sin sesión: solo puede ver las pantallas de acceso.
  unauthenticated,

  /// Se registró pero falta confirmar el código del correo.
  pendingVerification,

  /// Entró, pero debe aceptar Términos y Privacidad para seguir.
  termsPending,

  /// La cuenta está desactivada; puede reactivarla hasta [AuthSession.reactivableUntil].
  deactivated,

  /// Con sesión completa: va a Inicio.
  authenticated,
}

/// Estado de la sesión que expone el repositorio.
class AuthSession {
  const AuthSession({
    required this.status,
    this.user,
    this.pendingEmail,
    this.reactivableUntil,
  });

  const AuthSession.unknown() : this(status: AuthStatus.unknown);

  const AuthSession.unauthenticated()
    : this(status: AuthStatus.unauthenticated);

  final AuthStatus status;
  final AuthUser? user;

  /// Correo al que se envió el código de verificación.
  final String? pendingEmail;

  /// Fecha límite para reactivar una cuenta desactivada.
  final DateTime? reactivableUntil;
}
