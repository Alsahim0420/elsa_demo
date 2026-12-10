/// Respuesta al pedir el permiso de salud del sistema (Apple Health).
enum HealthPermissionStatus {
  granted,
  denied,

  /// Negado antes: el sistema ya no pregunta; solo desde Ajustes.
  permanentlyDenied,
}
