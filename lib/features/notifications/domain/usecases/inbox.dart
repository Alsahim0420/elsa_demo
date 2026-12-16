import '../../../../core/domain/cursor_page.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_notification.dart';
import '../entities/notification_change.dart';
import '../repositories/notifications_repository.dart';

/// Una página de la bandeja (más nuevas primero).
class GetNotifications extends UseCase<CursorPage<AppNotification>, String?> {
  const GetNotifications(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Result<CursorPage<AppNotification>>> call(String? cursor) =>
      _repository.getPage(cursor: cursor);
}

/// Pide al servidor cuántas hay sin leer (sin cargar la lista).
class RefreshUnreadCount extends UseCase<int, NoParams> {
  const RefreshUnreadCount(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Result<int>> call(NoParams params) => _repository.refreshUnread();
}

class MarkNotificationRead extends UseCase<void, String> {
  const MarkNotificationRead(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Result<void>> call(String id) => _repository.markRead(id);
}

/// «Marcar todas» (NOT-005).
class MarkAllNotificationsRead extends UseCase<void, NoParams> {
  const MarkAllNotificationsRead(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.markAllRead();
}

class DeleteNotification extends UseCase<void, String> {
  const DeleteNotification(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Result<void>> call(String id) => _repository.delete(id);
}

/// «Deshacer» tras borrar.
class RestoreNotification extends UseCase<void, AppNotification> {
  const RestoreNotification(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Result<void>> call(AppNotification n) => _repository.restore(n);
}

/// Lo que cambia en la bandeja, el contador, lo que llega con la app
/// abierta y lo que se toca en el teléfono.
class WatchNotifications {
  const WatchNotifications(this._repository);
  final NotificationsRepository _repository;

  Stream<NotificationChange> changes() => _repository.changes;
  Stream<int> unread() => _repository.unreadCount;
  Stream<AppNotification> incoming() => _repository.incoming;
  Stream<AppNotification> opened() => _repository.opened;
  int get currentUnread => _repository.currentUnread;
}
