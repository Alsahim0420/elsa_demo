/// Error de las fuentes del seguimiento en vivo.
class TrackingException implements Exception {
  const TrackingException(this.code);

  static const network = 'network';
  static const alreadyActive = 'already_active';

  final String code;

  @override
  String toString() => 'TrackingException($code)';
}
