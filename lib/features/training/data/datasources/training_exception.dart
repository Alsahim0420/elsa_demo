/// Error de la API de Entreno.
class TrainingException implements Exception {
  const TrainingException(this.code);

  static const network = 'network';

  final String code;

  @override
  String toString() => 'TrainingException($code)';
}
