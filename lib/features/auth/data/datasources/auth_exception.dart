/// Error de la capa de datos. El repositorio lo convierte en `AuthFailure`.
class AuthException implements Exception {
  const AuthException(this.code, {this.retryAfterSeconds});

  /// Códigos: `invalid-credentials`, `expired`, `network`, `forbidden`,
  /// `email-in-use`, `invalid-code`, `too-many-requests`, `cancelled`.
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

  @override
  String toString() => 'AuthException($code)';
}
