import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../profile/domain/entities/profile.dart';
import '../../../domain/entities/app_notification.dart';
import '../../../domain/entities/push_permission.dart';
import '../../../domain/services/notification_rules.dart';
import '../../../domain/usecases/inbox.dart';
import '../../../domain/usecases/notification_prefs.dart';
import '../../../domain/usecases/push.dart';
import '../../../domain/usecases/sync_reminders.dart';
import '../../../domain/usecases/watch_first_activity.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// Único para toda la app (vive mientras la app está abierta): el contador
/// de la campana, el aviso al llegar una notificación con la app abierta,
/// la notificación tocada en el teléfono y la hoja «Activar
/// notificaciones» con la primera actividad. No carga la bandeja: el
/// contador llega solo por [WatchNotifications.unread].
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc({
    required WatchNotifications watch,
    required WatchActivityDone watchActivity,
    required this._refreshUnread,
    required this._syncReminders,
    required this._registerDevice,
    required this._getPermission,
    required this._offer,
    required this._checkInitialOpen,
    required this._watchPrefs,
    required this._markRead,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(NotificationsState(unread: watch.currentUnread)) {
    on<NotificationsLaunched>((e, emit) => _checkInitialOpen());
    on<NotificationsStarted>(_onStarted);
    on<_UnreadChanged>((e, emit) => emit(state.copyWith(unread: e.count)));
    on<_Arrived>(_onArrived);
    on<_Opened>(
      (e, emit) => emit(
        state.copyWith(opened: e.notification, openedId: state.openedId + 1),
      ),
    );
    on<NotificationOpened>((e, emit) => _markRead(e.id));
    on<_PrefsChanged>(_onPrefs);
    on<_ActivityDone>(_onActivity);
    _subscriptions = [
      watch.unread().listen((c) => add(_UnreadChanged(c))),
      watch.incoming().listen((n) => add(_Arrived(n))),
      watch.opened().listen((n) => add(_Opened(n))),
      _watchPrefs().listen((p) => add(_PrefsChanged(p))),
      watchActivity().listen((_) => add(const _ActivityDone())),
    ];
  }

  final RefreshUnreadCount _refreshUnread;
  final SyncReminders _syncReminders;
  final RegisterDevice _registerDevice;
  final GetPushPermission _getPermission;
  final PermissionOffer _offer;
  final CheckInitialOpen _checkInitialOpen;
  final WatchNotificationPrefs _watchPrefs;
  final MarkNotificationRead _markRead;
  final DateTime Function() _now;
  late final List<StreamSubscription<Object?>> _subscriptions;
  bool _offering = false;

  /// Con sesión (al abrir Inicio): contador, permiso y recordatorios.
  Future<void> _onStarted(
    NotificationsStarted e,
    Emitter<NotificationsState> emit,
  ) async {
    final prefs = _watchPrefs.current;
    emit(state.copyWith(prefs: prefs));
    await _refreshUnread(const NoParams());
    if (await _getPermission(const NoParams()) case Ok(
      value: PushPermission.granted,
    )) {
      await _registerDevice(const NoParams());
    }
    await _syncReminders(prefs);
  }

  void _onArrived(_Arrived e, Emitter<NotificationsState> emit) {
    if (!NotificationRules.shouldAlert(e.notification, state.prefs, _now())) {
      return;
    }
    emit(state.copyWith(alert: e.notification, alertId: state.alertId + 1));
  }

  /// Al apagar una categoría o cambiar el silencio se reprograman los
  /// recordatorios (los de esa categoría se cancelan).
  Future<void> _onPrefs(
    _PrefsChanged e,
    Emitter<NotificationsState> emit,
  ) async {
    if (e.prefs == state.prefs) return;
    emit(state.copyWith(prefs: e.prefs));
    await _syncReminders(e.prefs);
  }

  Future<void> _onActivity(
    _ActivityDone e,
    Emitter<NotificationsState> emit,
  ) async {
    if (_offering) return;
    _offering = true;
    if (await _offer.shouldOffer()) {
      await _offer.markOffered();
      emit(state.copyWith(offerId: state.offerId + 1));
    }
    _offering = false;
  }

  @override
  Future<void> close() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    return super.close();
  }
}
