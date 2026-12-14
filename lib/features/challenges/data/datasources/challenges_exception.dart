/// Error del servidor de retos; el repositorio lo traduce a
/// `ChallengeFailure`.
class ChallengesException implements Exception {
  const ChallengesException(this.code);

  static const offline = 'offline';
  static const failed = 'failed';
  static const notFound = 'not_found';
  static const forbidden = 'forbidden';
  static const full = 'full';
  static const closed = 'closed';

  final String code;

  @override
  String toString() => 'ChallengesException($code)';
}
