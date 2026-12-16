part of 'events_bloc.dart';

enum EventsStatus { loading, ready, failure }

final class EventsState {
  const EventsState({
    this.status = EventsStatus.loading,
    this.filter = const EventFilter(),
    this.all = const [],
    this.cursor,
    this.more = ClubMore.idle,
    this.total = 0,
    this.sportCounts = const {},
    this.cities = const [],
    this.refreshing = false,
    this.refreshFailedId = 0,
  });

  final EventsStatus status;
  final EventFilter filter;

  /// Con los que ya no cumplen la lista (ver [visible]).
  final List<Event> all;
  final String? cursor;
  final ClubMore more;

  /// «4 eventos».
  final int total;
  final Map<EventSport, int> sportCounts;
  final List<String> cities;
  final bool refreshing;

  /// Sube cada vez que un refresco falla.
  final int refreshFailedId;

  /// Lo mismo que pide el servidor, para los cambios que llegan.
  bool fits(Event e, DateTime now) {
    final f = filter;
    final past = e.isPast(now);
    final inScope = switch (f.scope) {
      EventScope.discover => !past,
      EventScope.mine => !past && (e.my.isIn || e.isOrganizer),
      EventScope.past => past && (e.my.isRegistered || e.isOrganizer),
    };
    final day = e.localStart;
    final d = DateTime(day.year, day.month, day.day);
    final text = f.text.trim().toLowerCase();
    return inScope &&
        (f.clubId == null || e.club?.id == f.clubId) &&
        (text.isEmpty ||
            e.name.toLowerCase().contains(text) ||
            e.place.city.toLowerCase().contains(text)) &&
        (f.sports.isEmpty || f.sports.contains(e.sport)) &&
        (f.cities.isEmpty || f.cities.contains(e.place.city)) &&
        (f.from == null || !d.isBefore(f.from!)) &&
        (f.to == null || !d.isAfter(f.to!));
  }

  List<Event> visible(DateTime now) => [...all.where((e) => fits(e, now))];

  EventsState copyWith({
    EventsStatus? status,
    EventFilter? filter,
    List<Event>? all,
    String? Function()? cursor,
    ClubMore? more,
    int? total,
    Map<EventSport, int>? sportCounts,
    List<String>? cities,
    bool? refreshing,
    int? refreshFailedId,
  }) => EventsState(
    status: status ?? this.status,
    filter: filter ?? this.filter,
    all: all ?? this.all,
    cursor: cursor != null ? cursor() : this.cursor,
    more: more ?? this.more,
    total: total ?? this.total,
    sportCounts: sportCounts ?? this.sportCounts,
    cities: cities ?? this.cities,
    refreshing: refreshing ?? this.refreshing,
    refreshFailedId: refreshFailedId ?? this.refreshFailedId,
  );
}
