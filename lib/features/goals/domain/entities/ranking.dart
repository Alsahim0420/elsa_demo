/// Métrica del ranking de un objetivo (últimas 4 semanas).
enum RankingMetric { distance, elevation }

/// Fila del ranking. [name] es `null` en la fila de la persona («Tú»).
class RankingEntry {
  const RankingEntry({required this.position, required this.value, this.name});

  final int position;
  final String? name;

  /// Kilómetros o metros de desnivel, según la métrica.
  final double value;

  bool get isMe => name == null;
}

/// Ranking de los inscritos en un objetivo.
class GoalRanking {
  const GoalRanking({required this.entries, this.statsHidden = false});

  final List<RankingEntry> entries;

  /// La persona tiene las estadísticas apagadas: solo ve su fila y no
  /// aparece para los demás.
  final bool statsHidden;

  bool get isEmpty => entries.isEmpty;
}
