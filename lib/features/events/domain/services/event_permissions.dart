import '../../../clubs/domain/entities/club.dart';
import '../../../clubs/domain/services/club_permissions.dart';
import '../entities/event.dart';
import '../entities/event_viewer.dart';
import 'event_rules.dart';

/// Lo que se puede hacer con un evento.
enum EventAction {
  edit,
  cancel,

  /// Inscribir a mano, quitar inscritos, ver pagos y recordatorios.
  manage,

  /// Validar entradas en la puerta (EVT-026).
  checkIn,

  /// Ver la lista de inscritos.
  viewParticipants,
}

/// Por qué no me puedo inscribir.
enum JoinBlock {
  alreadyIn,
  cancelled,

  /// Ya empezó o pasó la fecha límite.
  closed,

  /// La inscripción es en otra página.
  external,

  /// Soy quien lo organiza.
  organizer,
}

/// Reglas puras de permisos (el backend aplica las mismas).
abstract final class EventPermissions {
  static bool can(
    Event e,
    EventAction action, {
    EventViewer viewer = const EventViewer(),
    DateTime? now,
  }) {
    final at = now ?? DateTime.now();
    return switch (action) {
      EventAction.edit =>
        e.isOrganizer && !e.cancelled && at.isBefore(e.startsAt),
      EventAction.cancel =>
        e.isOrganizer && !e.cancelled && at.isBefore(e.endsAt),
      EventAction.manage => e.isOrganizer || viewer.elsaStaff,
      // El organizador también valida (propuesto); el staff, si lo
      // asignaron a la puerta.
      EventAction.checkIn =>
        (e.role != EventRole.none || viewer.elsaStaff) &&
            EventRules.doorOpen(e, at),
      EventAction.viewParticipants =>
        !e.participantsPrivate || e.my.isRegistered || e.isOrganizer,
    };
  }

  static JoinBlock? joinBlock(Event e, DateTime now) {
    if (e.isOrganizer) return JoinBlock.organizer;
    if (e.my.isIn) return JoinBlock.alreadyIn;
    if (e.cancelled) return JoinBlock.cancelled;
    if (!EventRules.registrationOpen(e, now)) return JoinBlock.closed;
    if (e.isExternal) return JoinBlock.external;
    return null;
  }

  /// Crear un evento propio lo puede cualquiera; uno del club, quien puede
  /// crear eventos en él.
  static bool canCreateFor(Club? club) =>
      club == null || ClubPermissions.can(club, ClubAction.createEvent);

  /// Precio, descuento, enlace externo y QR: solo staff de ELSA (EVT-004).
  static bool canUseElsaFields(EventViewer viewer) => viewer.elsaStaff;
}
