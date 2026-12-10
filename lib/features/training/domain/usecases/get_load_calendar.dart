import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/domain/usecases/get_active_goal.dart';
import '../../../goals/domain/usecases/get_sessions_between.dart';
import '../entities/load_week.dart';
import '../entities/week_volume.dart';
import 'training_context.dart';

/// «Calendario de carga» alrededor de [today]: 4 semanas atrás, la actual
/// y la siguiente. Sin plan, solo la actual y vacía.
class GetLoadCalendar extends UseCase<List<LoadWeek>, DateTime> {
  const GetLoadCalendar(this._getActiveGoal, this._getSessionsBetween);

  final GetActiveGoal _getActiveGoal;
  final GetSessionsBetween _getSessionsBetween;

  static const weeksBack = 4, weeksAhead = 1;

  @override
  Future<Result<List<LoadWeek>>> call(DateTime today) async {
    final monday = weekStartOf(today);
    DateTime week(int offset) =>
        DateTime(monday.year, monday.month, monday.day + 7 * offset);
    final plan = await loadPlanSessions(
      _getActiveGoal,
      _getSessionsBetween,
      SessionRange(week(-weeksBack), week(weeksAhead + 1)),
    );
    return switch (plan) {
      Err(:final failure) => Err(failure),
      Ok(value: (false, _)) => Ok([
        LoadWeek(
          weekStart: monday,
          minutes: 0,
          tss: 0,
          planned: false,
          current: true,
        ),
      ]),
      Ok(value: (true, final sessions)) => Ok([
        for (var w = -weeksBack; w <= weeksAhead; w++)
          _week(week(w), sessions, offset: w),
      ]),
    };
  }

  LoadWeek _week(
    DateTime start,
    List<PlannedSession> all, {
    required int offset,
  }) {
    final future = offset > 0;
    final end = DateTime(start.year, start.month, start.day + 7);
    final sessions = [
      for (final s in all)
        if (!s.date.isBefore(start) && s.date.isBefore(end)) s,
    ];
    final counted = future
        ? sessions
        : sessions.where((s) => s.status == SessionStatus.done);
    return LoadWeek(
      weekStart: start,
      minutes: counted.fold(0, (sum, s) => sum + s.minutes),
      tss: counted.fold(0, (sum, s) => sum + s.tss),
      planned: future,
      current: offset == 0,
      sessions: sessions,
    );
  }
}
