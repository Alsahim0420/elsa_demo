import 'staff.dart';

/// Cambio que deben ver a la vez Staff, el detalle de una persona, la hoja
/// de staff de puerta, el club y Editar perfil.
sealed class StaffChange {
  const StaffChange();
}

/// Mis roles (al aceptar una invitación o si el backend los cambió).
final class StaffAssignmentsChanged extends StaffChange {
  const StaffAssignmentsChanged(this.assignments);
  final List<StaffAssignment> assignments;
}

/// Conteos del ámbito (miembros y administradores).
final class StaffScopeUpdated extends StaffChange {
  const StaffScopeUpdated(this.scope);
  final StaffScope scope;
}

/// Entró o cambió de rol (también al revertir una salida).
final class StaffMemberUpdated extends StaffChange {
  const StaffMemberUpdated(this.scopeId, this.member);
  final String scopeId;
  final StaffMember member;
}

final class StaffMemberRemoved extends StaffChange {
  const StaffMemberRemoved(this.scopeId, this.personId);
  final String scopeId;
  final String personId;
}

/// Enviada, reenviada, revocada, aceptada o rechazada.
final class StaffInviteUpdated extends StaffChange {
  const StaffInviteUpdated(this.invite);
  final StaffInvite invite;
}

/// Cambió a quién entrena cada coach.
final class StaffAthletesChanged extends StaffChange {
  const StaffAthletesChanged(this.scopeId, this.athlete);
  final String scopeId;
  final StaffAthlete athlete;
}

/// Staff de puerta de un evento.
final class StaffDoorChanged extends StaffChange {
  const StaffDoorChanged(this.eventId, this.members);
  final String eventId;
  final List<StaffMember> members;
}
