/// Error de las fuentes de datos de objetivos. El repositorio lo traduce a
/// `GoalFailure`.
class GoalsException implements Exception {
  const GoalsException(this.code);

  final String code;

  static const alreadyInCatalog = 'already_in_catalog';
  static const gpxInvalid = 'gpx_invalid';
  static const raceNotFound = 'race_not_found';
  static const unsupportedFormat = 'unsupported_format';
  static const quotaExhausted = 'quota_exhausted';
  static const premiumRequired = 'premium_required';
  static const notFound = 'not_found';
  static const network = 'network';

  @override
  String toString() => 'GoalsException($code)';
}
