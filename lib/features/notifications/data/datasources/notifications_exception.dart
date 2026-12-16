/// Error del servidor de notificaciones; el repositorio lo traduce a
/// `NotificationFailure`.
class NotificationsException implements Exception {
  const NotificationsException(this.code);

  static const offline = 'offline';
  static const failed = 'failed';
  static const notFound = 'not_found';

  final String code;

  @override
  String toString() => 'NotificationsException($code)';
}
