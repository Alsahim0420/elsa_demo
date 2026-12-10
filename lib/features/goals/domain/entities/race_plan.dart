import 'goal.dart';
import 'race_route.dart';

/// Tramo táctico: del km [fromKm] al [toKm] a [paceSeconds] por km.
class RaceSegment {
  const RaceSegment({
    required this.fromKm,
    required this.toKm,
    required this.paceSeconds,
  });

  final int fromKm;
  final int toKm;
  final int paceSeconds;
}

/// Lo que se toma en un hito.
enum RaceFuel { gel, caffeineGel }

/// «Hitos que deciden la prueba».
class RaceMilestone {
  const RaceMilestone({required this.km, required this.fuel, this.waterMl});

  final int km;
  final RaceFuel fuel;

  /// Agua que acompaña (p. ej. 250 ml); `null` si no se indica.
  final int? waterMl;
}

/// Hidratación de una hora de carrera.
class HydrationHour {
  const HydrationHour({
    required this.hour,
    required this.ml,
    this.electrolytes = false,
  });

  final int hour;
  final int ml;
  final bool electrolytes;
}

/// Nutrición de una hora de carrera.
class NutritionHour {
  const NutritionHour({
    required this.hour,
    required this.gels,
    required this.gramsPerGel,
  });

  final int hour;
  final int gels;
  final int gramsPerGel;
}

/// Datos con los que se pide el plan de carrera.
class RacePlanRequest {
  const RacePlanRequest({
    required this.goalId,
    required this.weightKg,
    this.route,
  });

  final String goalId;
  final double weightKg;

  /// GPX subido para este plan; `null` usa el del objetivo o el patrón del
  /// catálogo.
  final RaceRoute? route;
}

/// Plan de carrera: táctica, hidratación y nutrición.
class RacePlan {
  const RacePlan({
    required this.goalId,
    required this.goalName,
    required this.sport,
    required this.raceDate,
    required this.distanceKm,
    required this.targetTime,
    required this.paceSeconds,
    required this.segments,
    this.milestones = const [],
    this.hydration = const [],
    this.nutrition = const [],
    this.regenerationsLeft = maxRegenerations,
  });

  /// Veces que se puede regenerar un plan.
  static const maxRegenerations = 3;

  final String goalId;
  final String goalName;
  final GoalSport sport;
  final DateTime raceDate;
  final double distanceKm;
  final Duration targetTime;

  /// Ritmo medio en segundos por km.
  final int paceSeconds;
  final List<RaceSegment> segments;
  final List<RaceMilestone> milestones;
  final List<HydrationHour> hydration;
  final List<NutritionHour> nutrition;
  final int regenerationsLeft;

  bool get canRegenerate => regenerationsLeft > 0;

  /// Ritmo de cada km (1 … último), según su tramo.
  List<int> get kmPaces => [
    for (var km = 1; km <= distanceKm.ceil(); km++)
      segments
          .firstWhere(
            (s) => km >= s.fromKm && km <= s.toKm,
            orElse: () => segments.last,
          )
          .paceSeconds,
  ];

  /// La carrera es mañana respecto de [today].
  bool isTomorrow(DateTime today) {
    final t = DateTime(today.year, today.month, today.day + 1);
    return raceDate.year == t.year &&
        raceDate.month == t.month &&
        raceDate.day == t.day;
  }
}
