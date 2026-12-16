import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_change.dart';
import '../../domain/entities/notification_destination.dart';
import '../../domain/entities/notification_failure.dart';
import '../../domain/entities/push_permission.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/local_reminders_data_source.dart';
import '../datasources/notifications_exception.dart';
import '../datasources/notifications_local_data_source.dart';
import '../datasources/notifications_remote_data_source.dart';
import '../datasources/push_notifications_data_source.dart';
import '../models/notification_models.dart';

/// Guarda lo último de cada notificación y el contador para que la bandeja,
/// la campana y los avisos partan del mismo dato. Los cambios se ven antes
/// de que responda el servidor y se revierten si falla. Al cambiar de
/// cuenta se olvida lo de memoria.
class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl({
    required this._remote,
    required this._push,
    required this._reminders,
    required this._local,
    required this._viewer,
    String? platform,
  }) : _platform = platform ?? _platformName() {
    _subscriptions = [
      _push.received.listen(_onReceived),
      _push.tapped.listen(_onTapped),
      _reminders.tapped.listen(_onTapped),
    ];
  }

  final NotificationsRemoteDataSource _remote;
  final PushNotificationsDataSource _push;
  final LocalRemindersDataSource _reminders;
  final NotificationsLocalDataSource _local;
  final PersonRef? Function() _viewer;
  final String _platform;
  late final List<StreamSubscription<Object?>> _subscriptions;

  final _changes = StreamController<NotificationChange>.broadcast();
  final _unread = StreamController<int>.broadcast();
  final _incoming = StreamController<AppNotification>.broadcast();
  final _opened = StreamController<AppNotification>.broadcast();

  String? _owner;
  int _count = 0;
  final Map<String, AppNotification> _cache = {};
  NotificationDestination? _pending;

  static String _platformName() =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  @override
  Stream<NotificationChange> get changes => _changes.stream;

  @override
  Stream<int> get unreadCount => _unread.stream;

  @override
  int get currentUnread => _count;

  @override
  Stream<AppNotification> get incoming => _incoming.stream;

  @override
  Stream<AppNotification> get opened => _opened.stream;

  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
  }

  PersonRef _me() {
    final me = _viewer();
    if (me == null) {
      throw const NotificationFailure(NotificationFailureType.notLoaded);
    }
    if (_owner != me.id) {
      _owner = me.id;
      _cache.clear();
      _setCount(0);
    }
    return me;
  }

  void _setCount(int value) {
    final v = value < 0 ? 0 : value;
    if (v == _count) return;
    _count = v;
    _unread.add(v);
  }

  static NotificationFailure _failure(
    Object e,
    NotificationFailureType fallback,
  ) => switch (e) {
    NotificationFailure() => e,
    NotificationsException(:final code) => NotificationFailure(switch (code) {
      NotificationsException.offline => NotificationFailureType.offline,
      NotificationsException.notFound => NotificationFailureType.notFound,
      _ => fallback,
    }),
    _ => const NotificationFailure(NotificationFailureType.unknown),
  };

  Future<Result<T>> _run<T>(
    Future<T> Function(PersonRef me) action, [
    NotificationFailureType fallback = NotificationFailureType.loadFailed,
  ]) async {
    try {
      return Ok(await action(_me()));
    } catch (e) {
      return Err(_failure(e, fallback));
    }
  }

  Future<Result<T>> _save<T>(Future<T> Function(PersonRef me) action) =>
      _run(action, NotificationFailureType.saveFailed);

  static AppNotification? _parse(Map<String, dynamic> json) {
    try {
      return NotificationModel.fromJson(json).toEntity();
    } catch (_) {
      return null; // Un push mal formado se ignora.
    }
  }

  void _onReceived(Map<String, dynamic> json) {
    final n = _parse(json);
    if (n == null || _viewer() == null) return;
    try {
      _me();
    } catch (_) {
      return;
    }
    final known = _cache.containsKey(n.id);
    _cache[n.id] = n;
    if (!known && !n.read) _setCount(_count + 1);
    _changes.add(NotificationArrived(n));
    _incoming.add(n);
  }

  void _onTapped(Map<String, dynamic> json) {
    final n = _parse(json);
    if (n != null) _opened.add(n);
  }

  /// Cambia [n] en memoria y ajusta el contador.
  void _put(AppNotification n) {
    final before = _cache[n.id];
    _cache[n.id] = n;
    final was = before != null && !before.read ? 1 : 0;
    final now = n.read ? 0 : 1;
    _setCount(_count - was + now);
    _changes.add(NotificationUpdated(n));
  }

  @override
  AppNotification? find(String id) => _cache[id];

  @override
  Future<Result<CursorPage<AppNotification>>> getPage({String? cursor}) =>
      _run((me) async {
        final page = await _remote.fetchPage(me, cursor: cursor);
        final items = <AppNotification>[];
        for (final m in page.items) {
          final n = m.toEntity();
          if (n == null) continue;
          _cache[n.id] = n;
          items.add(n);
        }
        if (cursor == null) _setCount(page.unreadCount);
        return CursorPage(items: items, nextCursor: page.nextCursor);
      });

  @override
  Future<Result<int>> refreshUnread() => _run((me) async {
    _setCount(await _remote.fetchUnreadCount(me));
    return _count;
  });

  @override
  Future<Result<void>> markRead(String id) async {
    final before = _cache[id];
    if (before == null || before.read) return const Ok(null);
    _put(before.copyWith(read: true));
    final r = await _save((me) => _remote.markRead(id, me));
    if (r is Err<void>) _put(before);
    return r;
  }

  @override
  Future<Result<void>> markAllRead() async {
    final unread = [
      for (final n in _cache.values)
        if (!n.read) n,
    ];
    final count = _count;
    for (final n in unread) {
      _cache[n.id] = n.copyWith(read: true);
    }
    _setCount(0);
    _changes.add(const NotificationsAllRead());
    final r = await _save(_remote.markAllRead);
    if (r is Err<void>) {
      for (final n in unread) {
        _cache[n.id] = n;
      }
      _setCount(count);
      _changes.add(NotificationsAllRead(restored: unread));
    }
    return r;
  }

  @override
  Future<Result<void>> delete(String id) async {
    final before = _cache.remove(id);
    if (before == null) {
      return const Err(NotificationFailure(NotificationFailureType.notFound));
    }
    if (!before.read) _setCount(_count - 1);
    _changes.add(NotificationRemoved(id));
    final r = await _save((me) => _remote.delete(id, me));
    if (r is Err<void>) _put(before);
    return r;
  }

  @override
  Future<Result<void>> restore(AppNotification n) async {
    _put(n);
    final r = await _save((me) => _remote.restore(n.id, me));
    if (r is Err<void>) {
      _cache.remove(n.id);
      if (!n.read) _setCount(_count - 1);
      _changes.add(NotificationRemoved(n.id));
    }
    return r;
  }

  @override
  void replaceLocal(AppNotification n) => _put(n);

  @override
  Future<Result<void>> recordAnswer(String id, NotificationActionState state) =>
      _save((me) => _remote.recordAnswer(id, state, me));

  @override
  Future<void> checkInitialOpen() async {
    final json = await _push.initialTap();
    if (json != null) _onTapped(json);
  }

  @override
  Future<Result<PushPermission>> getPermission() async {
    try {
      return Ok(await _push.permission());
    } catch (_) {
      return const Err(NotificationFailure(NotificationFailureType.unknown));
    }
  }

  @override
  Future<Result<PushPermission>> requestPermission() async {
    try {
      return Ok(await _push.requestPermission());
    } catch (_) {
      return const Err(NotificationFailure(NotificationFailureType.unknown));
    }
  }

  @override
  Future<Result<void>> registerDevice() => _save((me) async {
    final token = await _push.deviceToken();
    if (token == null) return;
    await _remote.registerDevice(
      DeviceRegistrationModel(
        token: token,
        platform: _platform,
        timeZone: DateTime.now().timeZoneName,
      ),
      me,
    );
  });

  @override
  Future<bool> wasPermissionOffered() async {
    final me = _viewer();
    return me != null && await _local.permissionOffered(me.id);
  }

  @override
  Future<void> markPermissionOffered() async {
    final me = _viewer();
    if (me != null) await _local.markPermissionOffered(me.id);
  }

  @override
  void savePendingDestination(NotificationDestination d) => _pending = d;

  @override
  NotificationDestination? takePendingDestination() {
    final d = _pending;
    _pending = null;
    return d;
  }

  @override
  Future<Result<List<Reminder>>> getUpcomingReminders() => _run(
    (me) async => [
      for (final m in await _remote.fetchReminders(me)) ?m.toEntity(),
    ],
  );

  @override
  Future<Result<void>> scheduleReminders(List<Reminder> reminders) async {
    try {
      await _reminders.cancelAll();
      for (final r in reminders) {
        await _reminders.schedule(
          r.id,
          r.at,
          NotificationModel.fromEntity(r.notification).toJson(),
        );
      }
      return const Ok(null);
    } catch (_) {
      return const Err(NotificationFailure(NotificationFailureType.saveFailed));
    }
  }
}
