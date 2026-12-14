import '../../../goals/domain/entities/goal.dart';
import 'challenge.dart';

/// Chips de la lista (RET-007). Sin ninguno, los que están en curso o por
/// empezar.
enum ChallengeView { mine, available, finished }

/// Hoja «Ordenar» (RET-008).
enum ChallengeSort { forYou, endingSoon, mostPopular }

class ChallengeFilter {
  const ChallengeFilter({
    this.view,
    this.sports = const {},
    this.metrics = const {},
    this.sort = ChallengeSort.forYou,
  });

  final ChallengeView? view;
  final Set<GoalSport> sports;
  final Set<ChallengeMetric> metrics;
  final ChallengeSort sort;

  /// Hay algo que «Limpiar filtros» pueda quitar.
  bool get isActive => view != null || sports.isNotEmpty || metrics.isNotEmpty;

  ChallengeFilter copyWith({
    ChallengeView? Function()? view,
    Set<GoalSport>? sports,
    Set<ChallengeMetric>? metrics,
    ChallengeSort? sort,
  }) => ChallengeFilter(
    view: view != null ? view() : this.view,
    sports: sports ?? this.sports,
    metrics: metrics ?? this.metrics,
    sort: sort ?? this.sort,
  );
}

/// Una página de retos y cuántos hay de cada deporte (hoja «Deporte»).
class ChallengePage {
  const ChallengePage({
    this.items = const [],
    this.nextCursor,
    this.sportCounts = const {},
  });

  final List<Challenge> items;
  final String? nextCursor;
  final Map<GoalSport, int> sportCounts;
}
