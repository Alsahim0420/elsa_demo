import '../entities/event.dart';

/// Reglas de tiempo de un evento (propuestas: Penpot no las fija).
abstract final class EventRules {
  /// Sin hora de fin: dura 4 horas.
  static const defaultLength = Duration(hours: 4);

  /// La puerta abre 2 horas antes.
  static const checkInBefore = Duration(hours: 2);

  /// Con Free: un evento propio por venir (EVT-MOV-02).
  static const freeOwnEvents = 1;

  static const maxRules = 10;
  static const maxSponsors = 5;
  static const maxNameLength = 80;
  static const maxDescriptionLength = 1000;

  /// Fin por defecto.
  static DateTime endFor(DateTime startsAt, [DateTime? endsAt]) =>
      endsAt ?? startsAt.add(defaultLength);

  /// Cancelar mi inscripción: hasta que empieza.
  static bool canCancelRegistration(Event e, DateTime now) =>
      e.my.isIn && !e.cancelled && now.isBefore(e.startsAt);

  /// Inscribirse: hasta la fecha límite o, sin ella, hasta que empieza.
  static bool registrationOpen(Event e, DateTime now) =>
      !e.cancelled && now.isBefore(e.registrationDeadline ?? e.startsAt);

  /// Validar entradas: desde 2 h antes hasta que termina.
  static bool doorOpen(Event e, DateTime now) =>
      !e.cancelled &&
      !now.isBefore(e.startsAt.subtract(checkInBefore)) &&
      now.isBefore(e.endsAt);

  /// Registrar como actividad: ya terminó y yo estaba inscrita.
  static bool canRecordActivity(Event e, DateTime now) =>
      e.my.isRegistered &&
      !e.cancelled &&
      !now.isBefore(e.endsAt) &&
      !e.my.activityRecorded;

  /// Fechas de cada salida de una serie semanal (la primera incluida).
  static List<DateTime> occurrences(DateTime first, EventRecurrence r) {
    final n = r.weeks.clamp(1, EventRecurrence.maxWeeks);
    return [for (var i = 0; i < n; i++) first.add(Duration(days: 7 * i))];
  }
}

/// En qué momento está (EVT-002: «Hoy», «En curso», «Finalizado»,
/// «Cancelado»).
enum EventPhase { upcoming, today, live, finished, cancelled }

extension EventPhaseOf on Event {
  EventPhase phase(DateTime now) {
    if (cancelled) return EventPhase.cancelled;
    if (!now.isBefore(endsAt)) return EventPhase.finished;
    if (!now.isBefore(startsAt)) return EventPhase.live;
    final local = startsAt.add(Duration(minutes: utcOffsetMinutes));
    final today = now.toUtc().add(Duration(minutes: utcOffsetMinutes));
    return local.year == today.year &&
            local.month == today.month &&
            local.day == today.day
        ? EventPhase.today
        : EventPhase.upcoming;
  }

  bool isPast(DateTime now) =>
      cancelled ? now.isAfter(startsAt) : !now.isBefore(endsAt);

  /// «En 3 días» (0 = hoy), contando días del lugar del evento.
  int daysUntil(DateTime now) {
    final offset = Duration(minutes: utcOffsetMinutes);
    final a = startsAt.toUtc().add(offset);
    final b = now.toUtc().add(offset);
    return DateTime.utc(
      a.year,
      a.month,
      a.day,
    ).difference(DateTime.utc(b.year, b.month, b.day)).inDays;
  }

  /// La hora del teléfono no es la del lugar: se muestra la zona.
  bool otherZone(DateTime now) =>
      now.timeZoneOffset.inMinutes != utcOffsetMinutes;

  /// Hora del lugar del evento (para mostrar).
  DateTime get localStart =>
      startsAt.toUtc().add(Duration(minutes: utcOffsetMinutes));
}
