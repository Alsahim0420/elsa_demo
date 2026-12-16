import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/app_notification.dart';
import '../../../domain/entities/notification_change.dart';
import '../../../domain/entities/notification_failure.dart';
import '../../../domain/usecases/inbox.dart';
import '../../../domain/usecases/run_notification_action.dart';

part 'notifications_inbox_event.dart';
part 'notifications_inbox_state.dart';

/// Bandeja (NOT-005): páginas de 10, marcar una o todas, borrar con
/// «Deshacer» y Aceptar / Rechazar. Todo se ve al instante (lo publica el
/// repositorio en `changes`) y vuelve con un aviso si falla.
class NotificationsInboxBloc
    extends Bloc<NotificationsInboxEvent, NotificationsInboxState> {
  NotificationsInboxBloc({
    required this._getPage,
    required this._markRead,
    required this._markAll,
    required this._delete,
    required this._restore,
    required this._runAction,
    required WatchNotifications watch,
  }) : super(const NotificationsInboxState()) {
    on<InboxStarted>(_onStarted);
    on<InboxMoreRequested>(_onMore);
    on<InboxOpened>(_onOpened);
    on<InboxMarkAllPressed>(_onMarkAll);
    on<InboxDeletePressed>(_onDelete);
    on<InboxUndoPressed>(_onUndo);
    on<InboxActionPressed>(_onAction);
    on<_InboxChanged>(_onChanged);
    _subscription = watch.changes().listen((c) => add(_InboxChanged(c)));
  }

  final GetNotifications _getPage;
  final MarkNotificationRead _markRead;
  final MarkAllNotificationsRead _markAll;
  final DeleteNotification _delete;
  final RestoreNotification _restore;
  final RunNotificationAction _runAction;
  late final StreamSubscription<NotificationChange> _subscription;

  void _notice(Emitter<NotificationsInboxState> emit, InboxNotice n) =>
      emit(state.copyWith(notice: n, noticeId: state.noticeId + 1));

  Future<void> _onStarted(
    InboxStarted e,
    Emitter<NotificationsInboxState> emit,
  ) async {
    emit(state.copyWith(status: InboxStatus.loading));
    switch (await _getPage(null)) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: InboxStatus.ready,
            items: value.items,
            cursor: () => value.nextCursor,
            moreFailed: false,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: InboxStatus.failure,
            offline:
                failure is NotificationFailure &&
                failure.type == NotificationFailureType.offline,
          ),
        );
    }
  }

  Future<void> _onMore(
    InboxMoreRequested e,
    Emitter<NotificationsInboxState> emit,
  ) async {
    final cursor = state.cursor;
    if (cursor == null || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true, moreFailed: false));
    switch (await _getPage(cursor)) {
      case Ok(:final value):
        final known = {for (final n in state.items) n.id};
        emit(
          state.copyWith(
            loadingMore: false,
            items: [
              ...state.items,
              for (final n in value.items)
                if (!known.contains(n.id)) n,
            ],
            cursor: () => value.nextCursor,
          ),
        );
      case Err():
        emit(state.copyWith(loadingMore: false, moreFailed: true));
    }
  }

  Future<void> _onOpened(
    InboxOpened e,
    Emitter<NotificationsInboxState> emit,
  ) async {
    if (await _markRead(e.id) is Err<void>) {
      _notice(emit, InboxNotice.readFailed);
    }
  }

  Future<void> _onMarkAll(
    InboxMarkAllPressed e,
    Emitter<NotificationsInboxState> emit,
  ) async {
    if (await _markAll(const NoParams()) is Err<void>) {
      _notice(emit, InboxNotice.markAllFailed);
    }
  }

  Future<void> _onDelete(
    InboxDeletePressed e,
    Emitter<NotificationsInboxState> emit,
  ) async {
    final n = state.find(e.id);
    if (n == null) return;
    switch (await _delete(e.id)) {
      case Ok():
        emit(state.copyWith(deleted: () => n));
        _notice(emit, InboxNotice.deleted);
      case Err():
        _notice(emit, InboxNotice.deleteFailed);
    }
  }

  Future<void> _onUndo(
    InboxUndoPressed e,
    Emitter<NotificationsInboxState> emit,
  ) async {
    final n = state.deleted;
    if (n == null) return;
    emit(state.copyWith(deleted: () => null));
    if (await _restore(n) is Err<void>) {
      _notice(emit, InboxNotice.deleteFailed);
    }
  }

  Future<void> _onAction(
    InboxActionPressed e,
    Emitter<NotificationsInboxState> emit,
  ) async {
    if (state.answering.contains(e.id)) return;
    emit(state.copyWith(answering: {...state.answering, e.id}));
    final r = await _runAction(
      NotificationActionParams(e.id, accept: e.accept),
    );
    emit(state.copyWith(answering: {...state.answering}..remove(e.id)));
    if (r is Err<void>) _notice(emit, InboxNotice.actionFailed);
  }

  void _onChanged(_InboxChanged e, Emitter<NotificationsInboxState> emit) {
    final items = [...state.items];
    switch (e.change) {
      case NotificationArrived(:final notification):
        items.removeWhere((n) => n.id == notification.id);
        items.insert(0, notification);
      case NotificationUpdated(:final notification):
        final i = items.indexWhere((n) => n.id == notification.id);
        if (i >= 0) {
          items[i] = notification;
        } else {
          // Vuelve tras «Deshacer» o un fallo: en su lugar por fecha.
          final at = items.indexWhere(
            (n) => n.createdAt.isBefore(notification.createdAt),
          );
          items.insert(at < 0 ? items.length : at, notification);
        }
      case NotificationRemoved(:final id):
        items.removeWhere((n) => n.id == id);
      case NotificationsAllRead(:final restored):
        if (restored.isEmpty) {
          for (var i = 0; i < items.length; i++) {
            items[i] = items[i].copyWith(read: true);
          }
        } else {
          final back = {for (final n in restored) n.id: n};
          for (var i = 0; i < items.length; i++) {
            items[i] = back[items[i].id] ?? items[i];
          }
        }
    }
    emit(state.copyWith(items: items));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
