import '../../../goals/domain/entities/session.dart';

/// Pestañas del feed de Inicio.
enum HomeFeedTab { social, mine }

/// Publicación del feed social (el contenido llega con «09 · Feed social»).
class SocialPost {
  const SocialPost({required this.id, required this.author});

  final String id;
  final String author;
}

/// «MI FEED»: actividades planeadas desde hoy y las ya realizadas.
class MyFeed {
  const MyFeed({this.planned = const [], this.done = const []});

  final List<PlannedSession> planned;
  final List<PlannedSession> done;

  bool get isEmpty => planned.isEmpty && done.isEmpty;

  /// Arma el feed con las sesiones de la semana: planeadas desde [today] y
  /// hechas (las saltadas no salen).
  factory MyFeed.fromWeek(List<PlannedSession> week, DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    return MyFeed(
      planned: [
        for (final s in week)
          if (s.status == SessionStatus.planned && !s.date.isBefore(day)) s,
      ],
      done: [
        for (final s in week.reversed)
          if (s.status == SessionStatus.done) s,
      ],
    );
  }
}
