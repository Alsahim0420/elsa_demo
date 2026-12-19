import '../../../../core/error/failure.dart';

enum AuthFailureType {
  /// Correo o contraseña incorrectos.
  invalidCredentials,

  /// El intento de entrar venció (p. ej. sesión del proveedor caducada).
  expired,

  /// Sin conexión o el servidor no respondió.
  network,

  /// La cuenta no tiene acceso a esta sección.
  forbidden,

  /// Ya hay una cuenta con ese correo.
  emailInUse,

  /// El código de verificación o recuperación no es válido o venció.
  invalidCode,

  /// Hay que esperar antes de pedir otro código.
  tooManyRequests,

  /// La persona cerró el flujo del proveedor: no se muestra error.
  cancelled,

  /// El correo ya tiene una cuenta con otro método de entrar: hay que
  /// entrar con ese y vincular este desde la cuenta.
  linkRequired,

  /// La contraseña era correcta, pero hay que crear una nueva (cuenta
  /// creada por un administrador).
  passwordResetRequired,

  /// Cualquier otro error.
  unknown,
}

/// Fallo del flujo de acceso.
class AuthFailure extends Failure {
  const AuthFailure(this.type, {this.retryAfter});

  final AuthFailureType type;

  /// Para [AuthFailureType.tooManyRequests]: cuánto falta para reintentar.
  final Duration? retryAfter;

  @override
  bool operator ==(Object other) =>
      other is AuthFailure &&
      other.type == type &&
      other.retryAfter == retryAfter;

  @override
  int get hashCode => Object.hash(type, retryAfter);

  @override
  String toString() => 'AuthFailure($type)';
}
