/// Da el token de acceso (`Bearer`) para las llamadas protegidas. Lo
/// implementa la capa de datos de auth; `ApiClient` solo lo usa.
abstract interface class AccessTokenProvider {
  /// Token vigente (lo refresca si está por vencer), o `null` sin sesión.
  /// Lanza una excepción si hace falta refrescar y no hay conexión.
  Future<String?> accessToken();

  /// Fuerza un refresh tras un 401. `null` si la sesión ya no sirve.
  Future<String?> refreshAccessToken();
}
