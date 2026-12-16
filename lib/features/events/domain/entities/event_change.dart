import 'event.dart';

/// Cambio que deben reflejar a la vez Descubrir, Mis eventos, el detalle, el
/// club e Inicio.
sealed class EventChange {
  const EventChange();
}

/// Nuevo, editado, cancelado, o cambió mi inscripción.
final class EventUpdated extends EventChange {
  const EventUpdated(this.event);
  final Event event;
}

/// Cambió la lista de inscritos (alguien entró, salió o lo quitaron).
final class EventParticipantsChanged extends EventChange {
  const EventParticipantsChanged(this.eventId);
  final String eventId;
}

/// Cambiaron mis entradas (me inscribí, cancelé, me validaron).
final class EventTicketsChanged extends EventChange {
  const EventTicketsChanged();
}
