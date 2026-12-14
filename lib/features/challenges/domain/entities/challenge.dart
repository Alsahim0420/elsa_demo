import '../../../clubs/domain/entities/club.dart';
import '../../../goals/domain/entities/goal.dart';

/// Qué se suma en un reto: horas, kilómetros, metros de desnivel (CLUB-031)
/// o salidas con una distancia mínima (RET-013).
enum ChallengeMetric { time, distance, elevation, outings }

/// Meta de un reto.
class ChallengeGoal {
  const ChallengeGoal(this.metric, this.amount, {this.minKm});

  /// «5 salidas de 80 km o más».
  const ChallengeGoal.outings(this.amount, {required int this.minKm})
    : metric = ChallengeMetric.outings;

  final ChallengeMetric metric;

  /// Horas, kilómetros, metros o salidas, según [metric].
  final int amount;

  /// Distancia mínima de cada salida.
  final int? minKm;

  /// Con qué se ordena el ranking: las salidas, por sus kilómetros
  /// (RET-009).
  ChallengeMetric get scoreMetric =>
      metric == ChallengeMetric.outings ? ChallengeMetric.distance : metric;

  @override
  bool operator ==(Object other) =>
      other is ChallengeGoal &&
      other.metric == metric &&
      other.amount == amount &&
      other.minKm == minKm;

  @override
  int get hashCode => Object.hash(metric, amount, minKm);
}

/// Lo que llevo en un reto. [value] va en la unidad de la meta y [score] en
/// la del ranking.
class ChallengeProgress {
  const ChallengeProgress({this.value = 0, this.score = 0, this.reachedAt});

  final double value;
  final double score;

  /// Cuándo se cumplió la meta; `null` si aún no.
  final DateTime? reachedAt;
}

/// Mi participación: desde cuándo cuenta y lo que llevo.
class ChallengeParticipation {
  const ChallengeParticipation({
    required this.joinedAt,
    this.progress = const ChallengeProgress(),
  });

  final DateTime joinedAt;
  final ChallengeProgress progress;
}

/// Reto de ELSA (abierto a cualquiera) o de un club ([club]). Su nombre sale
/// de la meta («Rodar 16.000 km»).
class Challenge {
  const Challenge({
    required this.id,
    required this.goal,
    required this.start,
    required this.end,
    this.sport = GoalSport.cycling,
    this.description = '',
    this.club,
    this.imageUrl,
    this.participants = 0,
    this.capacity,
    this.closedAt,
    this.indoorCounts = true,
    this.participation,
    this.celebrated = false,
    this.groupGoal,
    this.groupProgress = 0,
  });

  final String id;

  /// Meta de cada persona.
  final ChallengeGoal goal;
  final DateTime start;

  /// Último día (incluido).
  final DateTime end;
  final GoalSport sport;
  final String description;
  final ClubRef? club;
  final String? imageUrl;
  final int participants;

  /// Cupo; `null` si no tiene.
  final int? capacity;

  /// Lo cerraron antes de terminar.
  final DateTime? closedAt;

  /// Valen el rodillo y la banda.
  final bool indoorCounts;

  /// `null` si no participo.
  final ChallengeParticipation? participation;

  /// Ya vi la celebración (no se repite, ni en otro teléfono).
  final bool celebrated;

  /// Meta de todo el club (RET-010), en la unidad de [goal].
  final int? groupGoal;
  final double groupProgress;

  bool get joined => participation != null;
  ChallengeProgress get progress =>
      participation?.progress ?? const ChallengeProgress();
  bool get isReached => joined && progress.value >= goal.amount;
  bool get isFull => capacity != null && participants >= capacity!;

  /// De 0 a 1 (o más).
  double get fraction => goal.amount <= 0 ? 0 : progress.value / goal.amount;
  double get groupFraction {
    final g = groupGoal ?? 0;
    return g <= 0 ? 0 : groupProgress / g;
  }

  Challenge copyWith({
    int? participants,
    DateTime? closedAt,
    ChallengeParticipation? Function()? participation,
    bool? celebrated,
  }) => Challenge(
    id: id,
    goal: goal,
    start: start,
    end: end,
    sport: sport,
    description: description,
    club: club,
    imageUrl: imageUrl,
    participants: participants ?? this.participants,
    capacity: capacity,
    closedAt: closedAt ?? this.closedAt,
    indoorCounts: indoorCounts,
    participation: participation != null ? participation() : this.participation,
    celebrated: celebrated ?? this.celebrated,
    groupGoal: groupGoal,
    groupProgress: groupProgress,
  );

  Challenge joinedOn(DateTime now) => joined
      ? this
      : copyWith(
          participants: participants + 1,
          participation: () => ChallengeParticipation(joinedAt: now),
        );

  /// Al salir se pierde lo acumulado.
  Challenge left() => joined
      ? copyWith(participants: participants - 1, participation: () => null)
      : this;
}

/// Crear o editar un reto de un club (CLUB-031).
class ChallengeDraft {
  const ChallengeDraft({
    required this.description,
    required this.start,
    required this.end,
    required this.metric,
    required this.amount,
  });

  final String description;
  final DateTime start;
  final DateTime end;
  final ChallengeMetric metric;
  final int amount;
}
