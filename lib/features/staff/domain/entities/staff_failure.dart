import '../../../../core/error/failure.dart';

enum StaffFailureType {
  offline,
  loadFailed,
  saveFailed,

  /// El ámbito, la persona o la invitación ya no existe.
  notFound,

  /// El backend dice que mi rol no permite esa acción (puede que me lo
  /// hayan cambiado): se recargan mis roles.
  noPermission,

  /// Es el último administrador del ámbito.
  lastAdmin,

  /// Nadie cambia su propio rol ni se saca a sí mismo.
  self,

  /// El correo ya es del equipo.
  alreadyMember,

  /// Ya hay una invitación vigente para ese correo.
  alreadyInvited,

  /// Formulario no válido (no sale de la app).
  invalid,
  inviteExpired,
  inviteUsed,
  inviteDeclined,
  inviteRevoked,

  /// Compartir fuera de la app aún no está disponible.
  shareUnavailable,

  /// Sin perfil cargado (sin sesión).
  notLoaded,
  unknown,
}

class StaffFailure extends Failure {
  const StaffFailure(this.type);

  final StaffFailureType type;

  @override
  bool operator ==(Object other) =>
      other is StaffFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'StaffFailure($type)';
}
