/// Error de la capa de datos. El repositorio lo convierte en `AuthFailure`.
class AuthException implements Exception {
  const AuthException(this.code, {this.retryAfterSeconds});

  /// Códigos: `invalid-credentials`, `expired`, `network`, `forbidden`,
  /// `email-in-use`, `invalid-code`, `too-many-requests`, `cancelled`,
  /// `link-required`, `password-reset-required`.
  final String code;
  final int? retryAfterSeconds;

  static const invalidCredentials = 'invalid-credentials';
  static const expired = 'expired';
  static const network = 'network';
  static const forbidden = 'forbidden';
  static const emailInUse = 'email-in-use';
  static const invalidCode = 'invalid-code';
  static const tooManyRequests = 'too-many-requests';
  static const cancelled = 'cancelled';

  /// El correo ya tiene una cuenta que este método de entrar no prueba.
  static const linkRequired = 'link-required';

  /// La contraseña era correcta, pero hay que crear una nueva.
  static const passwordResetRequired = 'password-reset-required';

  @override
  String toString() => 'AuthException($code)';
}
