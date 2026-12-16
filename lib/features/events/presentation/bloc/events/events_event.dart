part of 'events_bloc.dart';

sealed class EventsEvent {
  const EventsEvent();
}

/// Abrir (con la lista que se quiere), o «Reintentar».
final class EventsStarted extends EventsEvent {
  const EventsStarted([this.filter]);
  final EventFilter? filter;
}

/// Deslizar para refrescar: deja a la vista lo que hay.
final class EventsRefreshed extends EventsEvent {
  const EventsRefreshed();
}

/// Pestaña, búsqueda, un chip, «Aplicar» o «Limpiar filtros».
final class EventsFilterChanged extends EventsEvent {
  const EventsFilterChanged(this.filter);
  final EventFilter filter;
}

final class EventsMoreRequested extends EventsEvent {
  const EventsMoreRequested();
}

final class _EventsChanged extends EventsEvent {
  const _EventsChanged(this.event);
  final Event event;
}
