/// Error de las fuentes del perfil.
class ProfileException implements Exception {
  const ProfileException(this.code);

  static const network = 'network';
  static const photoUnsupported = 'photo_unsupported';
  static const photoUnavailable = 'photo_unavailable';
  static const cancelled = 'cancelled';

  final String code;

  @override
  String toString() => 'ProfileException($code)';
}
