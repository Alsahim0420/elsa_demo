import '../../../../core/domain/cursor_page.dart';
import 'event.dart';

/// «Más próximo · Más inscritos» (EVT-003).
enum EventSort { soonest, popular }

/// Rangos rápidos de la hoja «Fecha» (EVT-003).
enum EventRange { days30, months3, months6 }

/// Qué lista se pide: «Descubrir», «Mis eventos» (inscrita, en espera o
/// pendiente, y los que organizo) o «Eventos pasados».
enum EventScope { discover, mine, past }

/// Filtros de la lista (EVT-002 y 003). Las fechas son días (sin hora).
class EventFilter {
  const EventFilter({
    this.scope = EventScope.discover,
    this.text = '',
    this.sports = const {},
    this.cities = const {},
    this.from,
    this.to,
    this.sort = EventSort.soonest,
    this.clubId,
  });

  final EventScope scope;
  final String text;
  final Set<EventSport> sports;
  final Set<String> cities;
  final DateTime? from;
  final DateTime? to;
  final EventSort sort;

  /// Solo los de un club.
  final String? clubId;

  /// Algún filtro que se pueda limpiar (el orden no cuenta).
  bool get isActive =>
      text.trim().isNotEmpty ||
      sports.isNotEmpty ||
      cities.isNotEmpty ||
      from != null ||
      to != null;

  /// Lo que deja «Limpiar filtros».
  EventFilter cleared() =>
      EventFilter(scope: scope, sort: sort, clubId: clubId);

  EventFilter copyWith({
    EventScope? scope,
    String? text,
    Set<EventSport>? sports,
    Set<String>? cities,
    DateTime? Function()? from,
    DateTime? Function()? to,
    EventSort? sort,
  }) => EventFilter(
    scope: scope ?? this.scope,
    text: text ?? this.text,
    sports: sports ?? this.sports,
    cities: cities ?? this.cities,
    from: from != null ? from() : this.from,
    to: to != null ? to() : this.to,
    sort: sort ?? this.sort,
    clubId: clubId,
  );
}

/// Una página de eventos con los conteos de las hojas de filtros
/// («Ciclismo · 2», «Medellín»).
class EventPage extends CursorPage<Event> {
  const EventPage({
    super.items,
    super.nextCursor,
    this.total = 0,
    this.sportCounts = const {},
    this.cities = const [],
  });

  /// «4 eventos».
  final int total;
  final Map<EventSport, int> sportCounts;
  final List<String> cities;
}
