/// Error de las fuentes de integraciones.
class IntegrationException implements Exception {
  const IntegrationException(this.code);

  static const network = 'network';
  static const cancelled = 'cancelled';
  static const linkedElsewhere = 'linked_elsewhere';
  static const syncFailed = 'sync_failed';

  final String code;

  @override
  String toString() => 'IntegrationException($code)';
}
