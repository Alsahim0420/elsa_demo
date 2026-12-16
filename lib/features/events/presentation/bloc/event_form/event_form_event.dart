part of 'event_form_bloc.dart';

sealed class EventFormEvent {
  const EventFormEvent();
}

/// Crear (con [clubId] si es del club) o editar [eventId].
final class EventFormStarted extends EventFormEvent {
  const EventFormStarted({this.eventId, this.clubId});
  final String? eventId;
  final String? clubId;
}

final class EventFieldsChanged extends EventFormEvent {
  const EventFieldsChanged(this.fields);
  final EventFields fields;
}

/// «Siguiente», o tocar un paso.
final class EventStepRequested extends EventFormEvent {
  const EventStepRequested(this.step);
  final EventFormStep step;
}

/// «Agregar patrocinador» con su nombre.
final class EventSponsorRequested extends EventFormEvent {
  const EventSponsorRequested(this.name);
  final String name;
}

/// «Buscar deportista...».
final class EventInviteSearched extends EventFormEvent {
  const EventInviteSearched(this.query);
  final String query;
}

final class EventInviteToggled extends EventFormEvent {
  const EventInviteToggled(this.athleteId);
  final String athleteId;
}

/// «INVITAR (3)» ([invite]), «OMITIR» o «Guardar cambios».
final class EventFormSubmitted extends EventFormEvent {
  const EventFormSubmitted({this.invite = true});
  final bool invite;
}
