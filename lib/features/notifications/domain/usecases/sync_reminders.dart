import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/profile.dart';
import '../repositories/notifications_repository.dart';
import '../services/notification_rules.dart';

/// Programa en el teléfono los recordatorios que vienen (sesión de hoy,
/// eventos, retos por terminar) según las preferencias: las categorías
/// apagadas se cancelan y los que caen en silencio se corren.
class SyncReminders extends UseCase<int, NotificationPrefs> {
  SyncReminders(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final NotificationsRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<int>> call(NotificationPrefs prefs) async {
    switch (await _repository.getUpcomingReminders()) {
      case Ok(:final value):
        final plan = NotificationRules.plan(value, prefs, _now());
        return switch (await _repository.scheduleReminders(plan)) {
          Ok() => Ok(plan.length),
          Err(:final failure) => Err(failure),
        };
      case Err(:final failure):
        return Err(failure);
    }
  }
}
