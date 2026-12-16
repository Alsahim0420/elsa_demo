import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../challenges/domain/entities/challenge_activity.dart';
import '../../../challenges/domain/repositories/challenges_repository.dart';
import '../../../goals/domain/entities/goal.dart';
import '../entities/event.dart';
import '../entities/event_failure.dart';
import '../repositories/events_repository.dart';
import '../services/event_rules.dart';

/// «Registrar como actividad» tras el evento (propuesto): suma a mis retos
/// por el mismo camino que una actividad sincronizada (idempotente por el
/// id) y el evento queda marcado.
class RecordEventActivity extends UseCase<void, Event> {
  RecordEventActivity(
    this._events,
    this._challenges, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;
  final EventsRepository _events;
  final ChallengesRepository _challenges;
  final DateTime Function() _now;

  static String key(String eventId) => 'event-$eventId';

  /// Natación no cuenta en los retos (solo ciclismo y running).
  static ChallengeActivity? activityOf(Event e) {
    final sport = switch (e.sport) {
      EventSport.cycling || EventSport.mtb => GoalSport.cycling,
      EventSport.running => GoalSport.running,
      EventSport.swimming => null,
    };
    if (sport == null) return null;
    return ChallengeActivity(
      id: key(e.id),
      sport: sport,
      startedAt: e.startsAt,
      finishedAt: e.endsAt,
      minutes: e.endsAt.difference(e.startsAt).inMinutes,
      distanceKm: e.distanceKm ?? 0,
    );
  }

  @override
  Future<Result<void>> call(Event params) async {
    if (params.my.activityRecorded) return const Ok(null);
    if (!EventRules.canRecordActivity(params, _now())) {
      return const Err(EventFailure(EventFailureType.forbidden));
    }
    if (activityOf(params) case final a?) {
      if (await _challenges.record(a) case Err()) {
        return const Err(EventFailure(EventFailureType.saveFailed));
      }
    }
    return _events.markRecorded(params.id);
  }
}
