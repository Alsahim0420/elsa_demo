import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/domain/person_ref.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/fake_clubs_remote_data_source.dart';
import 'package:app_elsa_360/features/events/data/datasources/fake_events_remote_data_source.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/fake_notifications_remote_data_source.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/local_reminders_data_source.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/push_notifications_data_source.dart';
import 'package:app_elsa_360/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:app_elsa_360/features/notifications/presentation/bloc/notification_permission/notification_permission_bloc.dart';
import 'package:app_elsa_360/features/notifications/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:app_elsa_360/features/notifications/presentation/bloc/notifications_inbox/notifications_inbox_bloc.dart';
import 'package:app_elsa_360/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/auth_test_helpers.dart';

export '../goals/goals_test_helpers.dart' show until;

/// Deja que los cambios ya publicados lleguen a quien escucha.
Future<void> flush() => Future<void>.delayed(Duration.zero);

/// Las dependencias de la app (`sl`) con los simuladores sin latencia y el
/// perfil de Laura cargado (el repositorio toma de ahí a quién pide).
/// El permiso parte sin pedir.
class NotificationsWorld {
  NotificationsWorld({FakePushNotificationsDataSource? push})
    : push = push ?? FakePushNotificationsDataSource();

  /// La bandeja simulada: 23, 7 sin leer.
  static const seedTotal = 23;
  static const seedUnread = 7;

  final FakePushNotificationsDataSource push;
  late final remote = FakeNotificationsRemoteDataSource(
    latency: Duration.zero,
    push: push,
  );
  final reminders = FakeLocalRemindersDataSource();
  final clubs = FakeClubsRemoteDataSource(latency: Duration.zero);
  late final events = FakeEventsRemoteDataSource(
    latency: Duration.zero,
    adminClubs: () => clubs.adminIds,
  );
  final me = const PersonRef(id: 'u-google', name: 'Laura Gómez');

  NotificationsRepository get repository => sl();

  /// Hoy a las 9:00: la sesión de las 6 p. m. siempre está por venir (sin
  /// esto, las pruebas fallan si se corren en la noche).
  static DateTime morning() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day, 9);
  }

  Future<void> start() async {
    await initTestDependencies(
      goalsRemote: FakeGoalsRemoteDataSource(
        latency: Duration.zero,
        now: morning,
      ),
      billingNow: morning,
      clubsRemote: clubs,
      eventsRemote: events,
      notificationsRemote: remote,
      pushNotifications: push,
      localReminders: reminders,
    );
    await sl<ProfileRepository>().load(me.id, name: me.name);
  }

  T _closing<T extends dynamic>(T bloc) {
    addTearDown(() => (bloc as dynamic).close());
    return bloc;
  }

  NotificationsInboxBloc inbox() => _closing(sl<NotificationsInboxBloc>());

  NotificationPermissionBloc permission() =>
      _closing(sl<NotificationPermissionBloc>());

  /// Uno nuevo (no el de la app) para poder fijar el reloj.
  NotificationsBloc global({DateTime Function()? now}) => _closing(
    NotificationsBloc(
      watch: sl(),
      watchActivity: sl(),
      refreshUnread: sl(),
      syncReminders: sl(),
      registerDevice: sl(),
      getPermission: sl(),
      offer: sl(),
      checkInitialOpen: sl(),
      watchPrefs: sl(),
      markRead: sl(),
      now: now ?? () => DateTime(2026, 12, 16, 12),
    ),
  );
}
