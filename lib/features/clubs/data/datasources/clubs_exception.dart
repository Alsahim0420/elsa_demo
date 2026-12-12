/// Error del servidor de clubes; el repositorio lo traduce a `ClubFailure`.
class ClubsException implements Exception {
  const ClubsException(this.code);

  static const offline = 'offline';
  static const failed = 'failed';
  static const notFound = 'not_found';
  static const forbidden = 'forbidden';
  static const soleAdmin = 'sole_admin';
  static const planLimit = 'plan_limit';
  static const nameTaken = 'name_taken';
  static const mediaUnavailable = 'media_unavailable';

  final String code;

  @override
  String toString() => 'ClubsException($code)';
}
