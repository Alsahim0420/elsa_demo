import '../../../../core/domain/cursor_page.dart';
import '../../../../core/error/result.dart';
import '../entities/app_notification.dart';
import '../entities/notification_change.dart';
import '../entities/notification_destination.dart';
import '../entities/push_permission.dart';

/// Bandeja, contador, push y recordatorios. Marcar como leída, marcar
/// todas, borrar y responder se ven al instante en [changes] y en
/// [unreadCount], y se revierten si fallan.
abstract interface class NotificationsRepository {
  Stream<NotificationChange> get changes;

  /// Sin leer, cada vez que cambia (sin recargar la lista).
  Stream<int> get unreadCount;
  int get currentUnread;

  /// Llegó con la app abierta (push en primer plano o simulada).
  Stream<AppNotification> get incoming;

  /// Se tocó un push o un recordatorio en el teléfono.
  Stream<AppNotification> get opened;

  /// La última que se sabe de [id] (para revertir o responder).
  AppNotification? find(String id);

  Future<Result<CursorPage<AppNotification>>> getPage({String? cursor});
  Future<Result<int>> refreshUnread();

  Future<Result<void>> markRead(String id);
  Future<Result<void>> markAllRead();
  Future<Result<void>> delete(String id);

  /// «Deshacer» tras borrar.
  Future<Result<void>> restore(AppNotification n);

  /// Cambia la notificación solo en el teléfono (acción en curso o
  /// revertida): no va al servidor.
  void replaceLocal(AppNotification n);

  /// Avisa al servidor cómo se respondió (también la marca leída).
  Future<Result<void>> recordAnswer(String id, NotificationActionState state);

  // ── Push ──
  /// Si la app se abrió tocando una notificación, la publica en [opened].
  Future<void> checkInitialOpen();

  Future<Result<PushPermission>> getPermission();
  Future<Result<PushPermission>> requestPermission();

  /// Envía el token del teléfono al servidor.
  Future<Result<void>> registerDevice();

  /// La hoja «Activar notificaciones» ya salió para esta persona (no se
  /// insiste: se guarda en el teléfono).
  Future<bool> wasPermissionOffered();
  Future<void> markPermissionOffered();

  /// Destino tocado sin sesión, para después de entrar.
  NotificationDestination? takePendingDestination();
  void savePendingDestination(NotificationDestination d);

  // ── Recordatorios ──
  Future<Result<List<Reminder>>> getUpcomingReminders();

  /// Reemplaza todos los recordatorios programados por [reminders].
  Future<Result<void>> scheduleReminders(List<Reminder> reminders);
}
