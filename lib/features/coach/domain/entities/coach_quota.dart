/// Cupo diario de mensajes: 1 en Free y 15 en Premium; vuelve a medianoche.
class CoachQuota {
  const CoachQuota({
    required this.used,
    required this.limit,
    required this.resetsAt,
  });

  static const freeLimit = 1;
  static const premiumLimit = 15;

  final int used;
  final int limit;
  final DateTime resetsAt;

  int get remaining => (limit - used).clamp(0, limit);
  bool get exhausted => used >= limit;

  /// Cupo de Premium (cambia el texto de COA-007).
  bool get isPremium => limit > freeLimit;
}
