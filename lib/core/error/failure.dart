/// Fallo de dominio: lo que salió mal, sin detalles de la capa de datos.
///
/// Cada feature define sus propios fallos extendiendo esta clase; la capa de
/// presentación los traduce a textos de `AppStrings`.
abstract class Failure {
  const Failure();
}
