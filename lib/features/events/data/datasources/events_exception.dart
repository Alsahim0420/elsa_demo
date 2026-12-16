/// Error del servidor de eventos; el repositorio lo traduce a
/// `EventFailure`.
class EventsException implements Exception {
  const EventsException(this.code);

  static const offline = 'offline';
  static const failed = 'failed';
  static const notFound = 'not_found';
  static const forbidden = 'forbidden';
  static const full = 'full';
  static const closed = 'closed';
  static const planLimit = 'plan_limit';

  final String code;

  @override
  String toString() => 'EventsException($code)';
}
