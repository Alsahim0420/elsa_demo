part of 'event_form_bloc.dart';

/// «Datos | Patrocinio | Invitar» (EVT-005).
enum EventFormStep { data, sponsors, invite }

enum EventFormStatus { loading, editing, saving, saved, failure }

/// Lo que se escribe, tal cual (los números como texto).
class EventFields {
  const EventFields({
    this.name = '',
    this.sport = EventSport.cycling,
    this.level = EventLevel.intermediate,
    this.date = '',
    this.time = '',
    this.place = '',
    this.distance = '',
    this.capacity = '',
    this.description = '',
    this.rules = const [],
    this.allies = const {},
    this.repeat = false,
    this.weeks = 4,
    this.isPrivate = false,
    this.price = '',
    this.discount = '',
    this.url = '',
    this.qrEntry = false,
    this.participantsPrivate = false,
    this.sponsors = const [],
  });

  /// Para editar: en la hora del lugar.
  factory EventFields.of(Event e) {
    final l = e.startsAt.toUtc().add(Duration(minutes: e.utcOffsetMinutes));
    String two(int n) => n.toString().padLeft(2, '0');
    return EventFields(
      name: e.name,
      sport: e.sport,
      level: e.level,
      date: '${two(l.day)}/${two(l.month)}/${l.year}',
      time: '${two(l.hour)}:${two(l.minute)}',
      place: [
        e.place.name,
        if (e.place.city.isNotEmpty) e.place.city,
      ].where((x) => x.isNotEmpty).join(', '),
      distance: e.distanceKm == null
          ? ''
          : e.distanceKm!
                .toStringAsFixed(e.distanceKm! % 1 == 0 ? 0 : 1)
                .replaceAll('.', ','),
      capacity: e.capacity?.toString() ?? '',
      description: e.description,
      rules: e.rules,
      allies: {for (final c in e.alliedClubs) c.id},
      isPrivate: e.isPrivate,
      price: e.price == 0 ? '' : '${e.price}',
      discount: e.proDiscount == 0 ? '' : '${e.proDiscount}',
      url: e.externalUrl ?? '',
      qrEntry: e.qrEntry,
      participantsPrivate: e.participantsPrivate,
      sponsors: e.sponsors,
    );
  }

  final String name;
  final EventSport sport;
  final EventLevel level;
  final String date;
  final String time;
  final String place;
  final String distance;
  final String capacity;
  final String description;
  final List<String> rules;
  final Set<String> allies;
  final bool repeat;
  final int weeks;
  final bool isPrivate;
  final String price;
  final String discount;
  final String url;
  final bool qrEntry;
  final bool participantsPrivate;
  final List<EventSponsor> sponsors;

  EventFields copyWith({
    String? name,
    EventSport? sport,
    EventLevel? level,
    String? date,
    String? time,
    String? place,
    String? distance,
    String? capacity,
    String? description,
    List<String>? rules,
    Set<String>? allies,
    bool? repeat,
    int? weeks,
    bool? isPrivate,
    String? price,
    String? discount,
    String? url,
    bool? qrEntry,
    bool? participantsPrivate,
    List<EventSponsor>? sponsors,
  }) => EventFields(
    name: name ?? this.name,
    sport: sport ?? this.sport,
    level: level ?? this.level,
    date: date ?? this.date,
    time: time ?? this.time,
    place: place ?? this.place,
    distance: distance ?? this.distance,
    capacity: capacity ?? this.capacity,
    description: description ?? this.description,
    rules: rules ?? this.rules,
    allies: allies ?? this.allies,
    repeat: repeat ?? this.repeat,
    weeks: weeks ?? this.weeks,
    isPrivate: isPrivate ?? this.isPrivate,
    price: price ?? this.price,
    discount: discount ?? this.discount,
    url: url ?? this.url,
    qrEntry: qrEntry ?? this.qrEntry,
    participantsPrivate: participantsPrivate ?? this.participantsPrivate,
    sponsors: sponsors ?? this.sponsors,
  );

  @override
  bool operator ==(Object other) =>
      other is EventFields &&
      other.name == name &&
      other.sport == sport &&
      other.level == level &&
      other.date == date &&
      other.time == time &&
      other.place == place &&
      other.distance == distance &&
      other.capacity == capacity &&
      other.description == description &&
      _sameList(other.rules, rules) &&
      _sameSet(other.allies, allies) &&
      other.repeat == repeat &&
      other.weeks == weeks &&
      other.isPrivate == isPrivate &&
      other.price == price &&
      other.discount == discount &&
      other.url == url &&
      other.qrEntry == qrEntry &&
      other.participantsPrivate == participantsPrivate &&
      _sameList(
        [for (final s in other.sponsors) s.id],
        [for (final s in sponsors) s.id],
      );

  static bool _sameList<T>(List<T> a, List<T> b) =>
      a.length == b.length &&
      [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);
  static bool _sameSet<T>(Set<T> a, Set<T> b) =>
      a.length == b.length && a.containsAll(b);

  @override
  int get hashCode => Object.hash(name, date, time, place, sport, level);
}

final class EventFormState {
  const EventFormState({
    this.status = EventFormStatus.loading,
    this.step = EventFormStep.data,
    this.clubId,
    this.editing,
    this.viewer = const EventViewer(),
    this.fields = const EventFields(),
    this.initial = const EventFields(),
    this.errors = const {},
    this.showErrors = false,
    this.failure,
    this.sponsorFailure,
    this.sponsorFailedId = 0,
    this.query = '',
    this.searching = false,
    this.athletes = const [],
    this.invited = const {},
    this.saved,
    this.inviteFailed = false,
  });

  final EventFormStatus status;
  final EventFormStep step;
  final String? clubId;
  final Event? editing;
  final EventViewer viewer;
  final EventFields fields;
  final EventFields initial;
  final Map<EventField, EventFieldError> errors;
  final bool showErrors;
  final EventFailure? failure;
  final EventFailure? sponsorFailure;
  final int sponsorFailedId;
  final String query;
  final bool searching;
  final List<Athlete> athletes;
  final Set<String> invited;

  /// El evento guardado (para abrirlo).
  final Event? saved;
  final bool inviteFailed;

  bool get dirty =>
      status != EventFormStatus.saved &&
      (fields != initial || invited.isNotEmpty);

  /// Salidas que se van a crear (con «Repetir salida»).
  List<DateTime> occurrences(DateTime Function() now) {
    final start = EventValidators.startUtc(
      fields.date,
      fields.time,
      now().timeZoneOffset.inMinutes,
    );
    if (start == null || !fields.repeat) return const [];
    return EventRules.occurrences(start, EventRecurrence(weeks: fields.weeks));
  }

  EventFormState copyWith({
    EventFormStatus? status,
    EventFormStep? step,
    String? clubId,
    Event? Function()? editing,
    EventViewer? viewer,
    EventFields? fields,
    EventFields? initial,
    Map<EventField, EventFieldError>? errors,
    bool? showErrors,
    EventFailure? Function()? failure,
    EventFailure? Function()? sponsorFailure,
    int? sponsorFailedId,
    String? query,
    bool? searching,
    List<Athlete>? athletes,
    Set<String>? invited,
    Event? Function()? saved,
    bool? inviteFailed,
  }) => EventFormState(
    status: status ?? this.status,
    step: step ?? this.step,
    clubId: clubId ?? this.clubId,
    editing: editing != null ? editing() : this.editing,
    viewer: viewer ?? this.viewer,
    fields: fields ?? this.fields,
    initial: initial ?? this.initial,
    errors: errors ?? this.errors,
    showErrors: showErrors ?? this.showErrors,
    failure: failure != null ? failure() : this.failure,
    sponsorFailure: sponsorFailure != null
        ? sponsorFailure()
        : this.sponsorFailure,
    sponsorFailedId: sponsorFailedId ?? this.sponsorFailedId,
    query: query ?? this.query,
    searching: searching ?? this.searching,
    athletes: athletes ?? this.athletes,
    invited: invited ?? this.invited,
    saved: saved != null ? saved() : this.saved,
    inviteFailed: inviteFailed ?? this.inviteFailed,
  );
}
