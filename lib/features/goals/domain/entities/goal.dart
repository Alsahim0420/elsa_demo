import 'race_route.dart';

/// Deporte de un objetivo o una carrera.
enum GoalSport { cycling, running }

/// Quién propuso el objetivo: ELSA (oficial) o un atleta (propuesta).
enum GoalOrigin { official, athlete }

/// Objetivo del catálogo (una carrera con fecha).
class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.sport,
    required this.date,
    required this.city,
    required this.distanceKm,
    this.elevationGainM,
    this.origin = GoalOrigin.official,
    this.proposedBy,
    this.route,
    this.joined = false,
  });

  final String id;
  final String name;
  final GoalSport sport;
  final DateTime date;
  final String city;
  final double distanceKm;

  /// Desnivel positivo en metros, si se conoce.
  final int? elevationGainM;
  final GoalOrigin origin;

  /// Nombre del atleta que lo propuso; `null` si lo propuso ELSA.
  final String? proposedBy;

  /// Recorrido (GPX) del catálogo; `null` si el objetivo no trae GPX y el
  /// plan usa el patrón del catálogo.
  final RaceRoute? route;

  /// La persona ya se unió a este objetivo.
  final bool joined;

  bool get hasGpx => route != null;

  /// Días que faltan desde [today] (0 si es hoy, negativo si ya pasó).
  int daysUntil(DateTime today) => DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

  Goal copyWith({bool? joined, DateTime? date}) => Goal(
    id: id,
    name: name,
    sport: sport,
    date: date ?? this.date,
    city: city,
    distanceKm: distanceKm,
    elevationGainM: elevationGainM,
    origin: origin,
    proposedBy: proposedBy,
    route: route,
    joined: joined ?? this.joined,
  );
}

/// Datos de «Carrera nueva» para crear un objetivo que no está en el
/// catálogo.
class NewGoal {
  const NewGoal({
    required this.name,
    required this.date,
    required this.distanceKm,
    required this.city,
    this.sport = GoalSport.running,
    this.route,
  });

  final String name;
  final DateTime date;
  final double distanceKm;
  final String city;
  final GoalSport sport;
  final RaceRoute? route;
}

/// Plan con el que entrena hoy la persona (p. ej. «Mantener la forma»). Al
/// unirse a otro objetivo se reemplaza.
class CurrentPlan {
  const CurrentPlan(this.name);
  final String name;
}
