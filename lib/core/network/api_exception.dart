/// Error de una llamada a la API de ELSA 360. Lo lanza `ApiClient`; cada
/// fuente de datos lo traduce a su propia excepción (p. ej. `AuthException`).
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    this.code,
    this.retryAfterSeconds,
  });

  /// Sin conexión, tiempo agotado o el servidor no respondió.
  const ApiException.network() : this(statusCode: 0, code: networkCode);

  /// Código HTTP; `0` cuando no hubo respuesta.
  final int statusCode;

  /// `ErrorCode` del contrato (`AUTH_INVALID_CREDENTIALS`,
  /// `LIM_RATE_LIMITED`…), o `null` si la respuesta no lo trae.
  final String? code;

  /// Segundos de `Retry-After` (429 y algunos 409).
  final int? retryAfterSeconds;

  static const networkCode = 'NETWORK';

  bool get isNetwork => statusCode == 0;

  @override
  String toString() => 'ApiException($statusCode, $code)';
}
