/// Error de la API de Inicio.
class HomeException implements Exception {
  const HomeException(this.code);

  static const network = 'network';

  final String code;

  @override
  String toString() => 'HomeException($code)';
}
