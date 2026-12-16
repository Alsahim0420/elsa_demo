import '../../../../core/domain/person_ref.dart';
import '../../domain/entities/app_notification.dart';
import '../models/notification_models.dart';

/// Servidor de notificaciones (contrato en docs/arquitectura.md ·
/// «Notificaciones»). Lanza `NotificationsException`. La persona viaja solo
/// para el simulador: el backend la toma de la sesión.
abstract interface class NotificationsRemoteDataSource {
  Future<NotificationPageModel> fetchPage(PersonRef me, {String? cursor});
  Future<int> fetchUnreadCount(PersonRef me);
  Future<void> markRead(String id, PersonRef me);
  Future<void> markAllRead(PersonRef me);
  Future<void> delete(String id, PersonRef me);
  Future<void> restore(String id, PersonRef me);
  Future<void> recordAnswer(
    String id,
    NotificationActionState state,
    PersonRef me,
  );
  Future<void> registerDevice(DeviceRegistrationModel device, PersonRef me);

  /// Recordatorios que el teléfono debe programar (próximos 7 días).
  Future<List<ReminderModel>> fetchReminders(PersonRef me);
}
