import '../../../../core/domain/person_ref.dart';

/// «Voy | No voy» (CLUB-024).
enum ClubAttendance { none, going, notGoing }

/// Evento de un club, en su versión sencilla (CLUB-024 y 030). La sección
/// «12 · Eventos y salidas» lo amplía.
class ClubEvent {
  const ClubEvent({
    required this.id,
    required this.clubId,
    required this.name,
    required this.startsAt,
    required this.place,
    this.description = '',
    this.attendees = const [],
    this.attendeeCount = 0,
    this.attendance = ClubAttendance.none,
  });

  final String id;
  final String clubId;
  final String name;
  final DateTime startsAt;
  final String place;
  final String description;

  /// Los primeros, para los avatares.
  final List<PersonRef> attendees;
  final int attendeeCount;
  final ClubAttendance attendance;

  bool isOver(DateTime now) => startsAt.isBefore(now);

  /// Cambia mi respuesta y el conteo (a [me] se le ve en los avatares).
  ClubEvent answered(ClubAttendance value, PersonRef? me) {
    final was = attendance == ClubAttendance.going;
    final goes = value == ClubAttendance.going;
    return ClubEvent(
      id: id,
      clubId: clubId,
      name: name,
      startsAt: startsAt,
      place: place,
      description: description,
      attendees: was == goes || me == null
          ? attendees
          : [
              for (final p in attendees)
                if (p.id != me.id) p,
              if (goes) me,
            ],
      attendeeCount: attendeeCount + (goes ? 1 : 0) - (was ? 1 : 0),
      attendance: value,
    );
  }
}

/// Qué se suma en un reto (CLUB-031): minutos, kilómetros o metros.
enum ClubChallengeMetric { time, distance, elevation }

/// Reto de un club (RET-010 y 014). La sección «11 · Retos» lo amplía. Su
/// nombre sale de la métrica y la meta («Rodar 16.000 km»).
class ClubChallenge {
  const ClubChallenge({
    required this.id,
    required this.clubId,
    required this.metric,
    required this.groupGoal,
    required this.start,
    required this.end,
    this.description = '',
    this.personalGoal,
    this.myProgress = 0,
    this.groupProgress = 0,
    this.joined = false,
    this.running = false,
  });

  final String id;
  final String clubId;
  final ClubChallengeMetric metric;

  /// Horas, kilómetros o metros, según [metric].
  final int groupGoal;

  /// Meta de cada persona; sin ella, la del grupo.
  final int? personalGoal;
  final DateTime start;

  /// Último día (incluido).
  final DateTime end;
  final String description;
  final int myProgress;
  final int groupProgress;
  final bool joined;

  /// El club es de running: «Correr» en vez de «Rodar».
  final bool running;

  int get goal => personalGoal ?? groupGoal;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  bool isOver(DateTime now) => _day(now).isAfter(_day(end));

  int daysLeft(DateTime now) =>
      (_day(end).difference(_day(now)).inHours / 24).round().clamp(0, 1 << 31);

  /// De 0 a 1.
  double elapsed(DateTime now) {
    final total = end.difference(start).inHours;
    if (total <= 0) return 1;
    return (now.difference(start).inHours / total).clamp(0.0, 1.0);
  }

  double get myFraction => goal <= 0 ? 0 : myProgress / goal;
  double get groupFraction => groupGoal <= 0 ? 0 : groupProgress / groupGoal;

  ClubChallenge withJoined(bool value) => ClubChallenge(
    id: id,
    clubId: clubId,
    metric: metric,
    groupGoal: groupGoal,
    personalGoal: personalGoal,
    start: start,
    end: end,
    description: description,
    myProgress: myProgress,
    groupProgress: groupProgress,
    joined: value,
    running: running,
  );
}

enum ClubHighlightKind { text, photo, route }

/// Publicación del club en «Destacados» (CLUB-023 y 032).
class ClubHighlight {
  const ClubHighlight({
    required this.id,
    required this.clubId,
    required this.kind,
    required this.text,
    required this.createdAt,
    this.photoUrl,
    this.pinned = false,
  });

  final String id;
  final String clubId;
  final ClubHighlightKind kind;
  final String text;
  final DateTime createdAt;
  final String? photoUrl;
  final bool pinned;

  /// Los fijos primero y, entre ellos, el más reciente arriba.
  static int compare(ClubHighlight a, ClubHighlight b) => a.pinned == b.pinned
      ? b.createdAt.compareTo(a.createdAt)
      : (a.pinned ? -1 : 1);
}

/// Mensaje del chat del club (CLUB-029).
class ClubMessage {
  const ClubMessage({
    required this.id,
    required this.author,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final PersonRef author;
  final String text;
  final DateTime sentAt;
}

enum ClubBenefitStatus { locked, unlocked, redeemed, soldOut }

/// Beneficio por participar en eventos del club (CLUB-034 y 035).
class ClubBenefit {
  const ClubBenefit({
    required this.title,
    required this.eventsRequired,
    required this.expiresAt,
    required this.status,
  });

  /// «20% en tienda» (lo escribe el club).
  final String title;
  final int eventsRequired;
  final DateTime expiresAt;
  final ClubBenefitStatus status;
}

/// «Has participado en 3 eventos…» y el beneficio, si el club tiene uno.
class ClubParticipation {
  const ClubParticipation({this.events = const [], this.benefit});

  final List<ClubEvent> events;
  final ClubBenefit? benefit;
}

class ClubEventDraft {
  const ClubEventDraft({
    required this.name,
    required this.startsAt,
    required this.place,
    this.description = '',
  });

  final String name;
  final DateTime startsAt;
  final String place;
  final String description;
}

class ClubChallengeDraft {
  const ClubChallengeDraft({
    required this.description,
    required this.start,
    required this.end,
    required this.metric,
    required this.goal,
  });

  final String description;
  final DateTime start;
  final DateTime end;
  final ClubChallengeMetric metric;
  final int goal;
}

class ClubHighlightDraft {
  const ClubHighlightDraft({
    required this.text,
    this.kind = ClubHighlightKind.text,
    this.pinned = false,
    this.mediaUrl,
  });

  final ClubHighlightKind kind;
  final String text;
  final bool pinned;
  final String? mediaUrl;
}
