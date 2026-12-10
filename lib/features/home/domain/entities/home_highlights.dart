/// Próximo evento con la comunidad de la persona.
class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.name,
    required this.date,
    this.inRaceWindow = false,
  });

  final String id;
  final String name;
  final DateTime date;

  /// La carrera ya está en la ventana del plan de carrera: la tarjeta sube
  /// arriba con «Quiero mi plan de carrera».
  final bool inRaceWindow;

  /// Días que faltan desde [today] (0 si es hoy).
  int daysUntil(DateTime today) => DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
}

/// Tarjetas de Inicio que vienen del servidor: el próximo evento y lo que
/// dice el coach.
class HomeHighlights {
  const HomeHighlights({required this.coachMessage, this.event});

  /// «Tu coach dice».
  final String coachMessage;

  /// `null` si no hay eventos próximos.
  final CommunityEvent? event;
}
