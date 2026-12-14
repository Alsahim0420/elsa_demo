import '../../../goals/domain/entities/goal.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../integrations/domain/entities/synced_activity.dart';

/// Lo que puede sumar a un reto: una actividad sincronizada o una sesión del
/// plan marcada como hecha ([isManual]).
class ChallengeActivity {
  const ChallengeActivity({
    required this.id,
    required this.sport,
    required this.startedAt,
    required this.finishedAt,
    required this.minutes,
    this.distanceKm = 0,
    this.elevationM = 0,
    this.indoor = false,
    this.isManual = false,
  });

  factory ChallengeActivity.ofSynced(SyncedActivity a) => ChallengeActivity(
    id: a.id,
    sport: a.sport,
    startedAt: a.startedAt,
    finishedAt: a.startedAt.add(Duration(minutes: a.minutes)),
    minutes: a.minutes,
    distanceKm: a.distanceKm ?? 0,
    elevationM: a.elevationM ?? 0,
    indoor: a.indoor,
  );

  /// Con los datos del plan: la sesión no trae desnivel.
  factory ChallengeActivity.ofSession(PlannedSession s) => ChallengeActivity(
    id: sessionKey(s.id),
    sport: s.sport,
    startedAt: s.date,
    finishedAt: s.doneAt ?? s.date,
    minutes: s.minutes,
    distanceKm: s.distanceKm ?? 0,
    isManual: true,
  );

  static String sessionKey(String sessionId) => 'session-$sessionId';

  final String id;
  final GoalSport sport;

  /// Hora local de inicio: decide el día al que pertenece.
  final DateTime startedAt;
  final DateTime finishedAt;
  final int minutes;
  final double distanceKm;
  final int elevationM;

  /// Rodillo o banda.
  final bool indoor;
  final bool isManual;
}
