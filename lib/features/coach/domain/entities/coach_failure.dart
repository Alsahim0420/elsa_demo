import '../../../../core/error/failure.dart';
import 'coach_quota.dart';

enum CoachFailureType {
  /// Sin conexión o servicio caído: «El coach no está disponible ahora.»
  offline,

  /// El mensaje no se aceptó (moderación): sin «Reenviar».
  rejected,

  /// La respuesta se cortó o no se pudo enviar: con «Reenviar».
  interrupted,

  /// Se acabó el cupo de mensajes de hoy (COA-007).
  quotaExceeded,

  /// Mensaje vacío o demasiado largo (no sale de la app).
  invalidMessage,

  /// No se pudo aplicar una propuesta (COA-006 · Error).
  applyFailed,

  /// No se pudo borrar el historial (COA-008 · Error).
  deleteFailed,

  loadFailed,
  unknown,
}

/// Fallo del coach. Con [CoachFailureType.quotaExceeded] trae el [quota].
class CoachFailure extends Failure {
  const CoachFailure(this.type, {this.quota});

  final CoachFailureType type;
  final CoachQuota? quota;

  /// Se puede reenviar el mismo mensaje.
  bool get canRetry =>
      type == CoachFailureType.interrupted || type == CoachFailureType.unknown;

  @override
  bool operator ==(Object other) => other is CoachFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'CoachFailure($type)';
}
