import '../../../../core/error/failure.dart';

enum NotificationFailureType {
  offline,
  loadFailed,
  saveFailed,

  /// La notificación o lo que nombra ya no existe.
  notFound,

  /// La acción en línea no se pudo hacer (la respondió otra persona, se
  /// llenó el cupo, ya no administro el club…).
  actionFailed,

  /// Sin perfil cargado (sin sesión).
  notLoaded,
  unknown,
}

class NotificationFailure extends Failure {
  const NotificationFailure(this.type);

  final NotificationFailureType type;

  @override
  bool operator ==(Object other) =>
      other is NotificationFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'NotificationFailure($type)';
}
