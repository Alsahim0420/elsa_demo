import '../models/coach_models.dart';

/// Error de la fuente del coach (también llega dentro del flujo de la
/// respuesta).
class CoachException implements Exception {
  const CoachException(this.code, {this.quota});

  static const offline = 'offline';
  static const rejected = 'rejected';
  static const interrupted = 'interrupted';
  static const quotaExceeded = 'quota_exceeded';
  static const notFound = 'not_found';
  static const server = 'server';

  final String code;

  /// Con [quotaExceeded]: el cupo de hoy.
  final CoachQuotaModel? quota;

  @override
  String toString() => 'CoachException($code)';
}
