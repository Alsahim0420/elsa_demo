/// Error de la API social.
class SocialException implements Exception {
  const SocialException(this.code);

  static const offline = 'offline';
  static const notFound = 'not_found';
  static const alreadyShared = 'already_shared';
  static const photoUnavailable = 'photo_unavailable';

  final String code;

  @override
  String toString() => 'SocialException($code)';
}
