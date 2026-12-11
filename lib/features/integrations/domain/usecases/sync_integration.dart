import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/domain/usecases/get_sessions_between.dart';
import '../../../goals/domain/usecases/mark_session_done.dart';
import '../entities/integration_provider.dart';
import '../entities/synced_activity.dart';
import '../repositories/integrations_repository.dart';

/// Sincroniza un proveedor y completa las sesiones del plan que coinciden
/// con una actividad (mismo día y deporte, sesión planeada). Las completa
/// con el caso de uso de objetivos: Hoy, Semana e Inicio se enteran por
/// `sessionChanges`. Si una sesión no se puede marcar, la sincronización
/// igual cuenta como hecha.
class SyncIntegration extends UseCase<SyncResult, IntegrationProvider> {
  const SyncIntegration(
    this._repository,
    this._getSessionsBetween,
    this._markSessionDone,
  );

  final IntegrationsRepository _repository;
  final GetSessionsBetween _getSessionsBetween;
  final MarkSessionDone _markSessionDone;

  @override
  Future<Result<SyncResult>> call(IntegrationProvider provider) async {
    final synced = await _repository.sync(provider);
    final List<SyncedActivity> activities;
    switch (synced) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        activities = value;
    }
    if (activities.isEmpty) {
      return Ok(SyncResult(provider: provider, activities: activities));
    }

    final days = activities.map((a) => _day(a.startedAt)).toList()..sort();
    final range = SessionRange(
      days.first,
      days.last.add(const Duration(days: 1)),
    );
    final sessions = switch (await _getSessionsBetween(range)) {
      Ok(:final value) => value,
      Err() => const <PlannedSession>[],
    };

    final completed = <String>[];
    for (final a in activities) {
      final match = sessions
          .where(
            (s) =>
                s.status == SessionStatus.planned &&
                s.sport == a.sport &&
                _day(s.date) == _day(a.startedAt) &&
                !completed.contains(s.id),
          )
          .firstOrNull;
      if (match == null) continue;
      if (await _markSessionDone(match.id) case Ok()) completed.add(match.id);
    }
    return Ok(
      SyncResult(
        provider: provider,
        activities: activities,
        completedSessionIds: completed,
      ),
    );
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}
