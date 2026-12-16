import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/fake_notifications_remote_data_source.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/push_notifications_data_source.dart';
import 'package:app_elsa_360/features/notifications/domain/entities/app_notification.dart';
import 'package:app_elsa_360/features/notifications/domain/entities/notification_destination.dart';
import 'package:app_elsa_360/features/notifications/domain/entities/push_permission.dart';
import 'package:app_elsa_360/features/notifications/domain/usecases/notification_prefs.dart';
import 'package:app_elsa_360/features/notifications/domain/usecases/push.dart';
import 'package:app_elsa_360/features/notifications/presentation/bloc/notification_permission/notification_permission_bloc.dart';
import 'package:app_elsa_360/features/notifications/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:app_elsa_360/features/notifications/presentation/bloc/notifications_inbox/notifications_inbox_bloc.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notifications_test_helpers.dart';

void main() {
  late NotificationsWorld w;

  setUp(() async {
    w = NotificationsWorld();
    await w.start();
  });

  Future<NotificationsInboxState> open(NotificationsInboxBloc bloc) {
    final done = until(bloc.stream, (s) => s.status != InboxStatus.loading);
    bloc.add(const InboxStarted());
    return done;
  }

  group('Repositorio', () {
    test('el contador sale del servidor y no repite el mismo número', () async {
      final counts = <int>[];
      final sub = w.repository.unreadCount.listen(counts.add);
      addTearDown(sub.cancel);
      await w.repository.refreshUnread();
      await w.repository.refreshUnread();
      await flush();
      expect(counts, [NotificationsWorld.seedUnread]);
      expect(w.repository.currentUnread, NotificationsWorld.seedUnread);
    });

    test('al cambiar de cuenta se olvida lo de memoria', () async {
      await w.repository.getPage();
      expect(
        w.repository.find(FakeNotificationsRemoteDataSource.inviteId),
        isNotNull,
      );
      await sl<ProfileRepository>().load('u-otra', name: 'Otra Persona');
      await w.repository.refreshUnread();
      expect(
        w.repository.find(FakeNotificationsRemoteDataSource.inviteId),
        isNull,
      );
    });

    test(
      'un push tocado se publica una vez; el destino guardado también',
      () async {
        final opened = w.repository.opened.first;
        w.push.simulateTap(w.remote.simulateArrival(w.me));
        expect((await opened).type, NotificationType.postLiked);

        w.repository.savePendingDestination(const OpenEvent('ev-calera'));
        expect(w.repository.takePendingDestination(), isA<OpenEvent>());
        expect(w.repository.takePendingDestination(), isNull);
      },
    );

    test('al abrir la app tocando una, la publica', () async {
      w.push.launchPayload = w.remote.simulateArrival(
        w.me,
        type: NotificationType.newFollower,
      );
      final opened = w.repository.opened.first;
      await sl<CheckInitialOpen>()();
      expect((await opened).type, NotificationType.newFollower);
    });

    test('registra el teléfono solo con permiso', () async {
      await sl<RegisterDevice>()(const NoParams());
      expect(w.remote.devices, isEmpty);
      w.push.status = PushPermission.granted;
      await sl<RegisterDevice>()(const NoParams());
      expect(w.remote.devices.single.token, 'token-simulado');
    });
  });

  group('NotificationsInboxBloc', () {
    test('carga 10, pagina sin repetir hasta el final', () async {
      final bloc = w.inbox();
      final s = await open(bloc);
      expect(s.status, InboxStatus.ready);
      expect(s.items, hasLength(10));
      expect(s.hasMore, isTrue);
      var next = s;
      while (next.hasMore) {
        final count = next.items.length;
        final more = until(bloc.stream, (s) => s.items.length > count);
        bloc.add(const InboxMoreRequested());
        next = await more;
      }
      expect(next.items, hasLength(NotificationsWorld.seedTotal));
      expect({for (final n in next.items) n.id}, hasLength(next.items.length));
    });

    test('error, sin señal y error al cargar más', () async {
      w.remote.failLoads = true;
      final failed = await open(w.inbox());
      expect(failed.status, InboxStatus.failure);
      expect(failed.offline, isFalse);

      w.remote
        ..failLoads = false
        ..offline = true;
      expect((await open(w.inbox())).offline, isTrue);

      w.remote
        ..offline = false
        ..failMore = true;
      final bloc = w.inbox();
      await open(bloc);
      final more = until(bloc.stream, (s) => s.moreFailed);
      bloc.add(const InboxMoreRequested());
      expect((await more).items, hasLength(10));
    });

    test('abrir una la marca leída y baja la insignia', () async {
      final bloc = w.inbox();
      final s = await open(bloc);
      final unread = s.items.firstWhere((n) => !n.read);
      final read = until(bloc.stream, (s) => s.find(unread.id)?.read ?? false);
      bloc.add(InboxOpened(unread.id));
      await read;
      expect(w.repository.currentUnread, NotificationsWorld.seedUnread - 1);
    });

    test('marcar todas: insignia en 0; si falla vuelve como estaba', () async {
      final bloc = w.inbox();
      await open(bloc);
      w.remote.failSaves = true;
      final failed = until(
        bloc.stream,
        (s) => s.notice == InboxNotice.markAllFailed,
      );
      bloc.add(const InboxMarkAllPressed());
      final back = await failed;
      expect(back.anyUnread, isTrue);
      expect(w.repository.currentUnread, NotificationsWorld.seedUnread);

      w.remote.failSaves = false;
      final all = until(bloc.stream, (s) => !s.anyUnread);
      bloc.add(const InboxMarkAllPressed());
      await all;
      expect(w.repository.currentUnread, 0);
    });

    test('borrar con «Deshacer» vuelve a su lugar', () async {
      final bloc = w.inbox();
      final s = await open(bloc);
      final second = s.items[1];
      final gone = until(
        bloc.stream,
        (s) => s.notice == InboxNotice.deleted && s.find(second.id) == null,
      );
      bloc.add(InboxDeletePressed(second.id));
      final after = await gone;
      expect(after.find(second.id), isNull);
      expect(after.deleted?.id, second.id);

      final back = until(bloc.stream, (s) => s.find(second.id) != null);
      bloc.add(const InboxUndoPressed());
      expect((await back).items[1].id, second.id);
    });

    test('borrar falla: sigue en la lista y avisa', () async {
      final bloc = w.inbox();
      final s = await open(bloc);
      w.remote.failSaves = true;
      final failed = until(
        bloc.stream,
        (s) => s.notice == InboxNotice.deleteFailed,
      );
      bloc.add(InboxDeletePressed(s.items.first.id));
      expect((await failed).find(s.items.first.id), isNotNull);
    });

    test('aprobar una solicitud la responde en clubes', () async {
      final bloc = w.inbox();
      await open(bloc);
      const id = FakeNotificationsRemoteDataSource.requestNotificationId;
      final done = until(
        bloc.stream,
        (s) =>
            s.find(id)?.action?.state == NotificationActionState.accepted &&
            s.answering.isEmpty,
      );
      bloc.add(const InboxActionPressed(id, accept: true));
      final s = await done;
      expect(s.find(id)!.read, isTrue);
      final pending = await w.clubs.fetchRequests(
        FakeNotificationsRemoteDataSource.caleraClubId,
      );
      expect(
        pending.map((r) => r.id),
        isNot(contains(FakeNotificationsRemoteDataSource.requestId)),
      );
    });

    test('si la acción falla se revierte y avisa', () async {
      final bloc = w.inbox();
      await open(bloc);
      const id = FakeNotificationsRemoteDataSource.failRequestNotificationId;
      final states = <NotificationActionState?>[];
      final sub = bloc.stream.listen(
        (s) => states.add(s.find(id)?.action?.state),
      );
      addTearDown(sub.cancel);
      final failed = until(
        bloc.stream,
        (s) =>
            s.notice == InboxNotice.actionFailed &&
            (s.find(id)?.action?.isPending ?? false),
      );
      bloc.add(const InboxActionPressed(id, accept: true));
      final s = await failed;
      expect(states, contains(NotificationActionState.accepted));
      expect(s.find(id)!.action!.state, NotificationActionState.pending);
      expect(s.find(id)!.canAct, isTrue);
    });

    test('rechazar una invitación la rechaza en eventos', () async {
      final bloc = w.inbox();
      await open(bloc);
      const id = FakeNotificationsRemoteDataSource.inviteId;
      final done = until(
        bloc.stream,
        (s) =>
            s.find(id)?.action?.state == NotificationActionState.declined &&
            s.answering.isEmpty,
      );
      bloc.add(const InboxActionPressed(id, accept: false));
      await done;
      expect(
        w.events.declined[FakeNotificationsRemoteDataSource.inviteEventId],
        contains(w.me.id),
      );
    });

    test('una nueva llega arriba de la lista abierta', () async {
      final bloc = w.inbox();
      await open(bloc);
      final arrived = until(
        bloc.stream,
        (s) => s.items.first.id.startsWith('n-new'),
      );
      w.remote.simulateArrival(w.me);
      expect((await arrived).items, hasLength(11));
    });
  });

  group('NotificationsBloc', () {
    test('al llegar una sube la insignia y avisa', () async {
      final bloc = w.global();
      bloc.add(const NotificationsStarted());
      await until(
        bloc.stream,
        (s) => s.unread == NotificationsWorld.seedUnread,
      );
      final alerted = until(bloc.stream, (s) => s.alertId == 1);
      w.remote.simulateArrival(w.me);
      final s = await alerted;
      expect(s.unread, NotificationsWorld.seedUnread + 1);
      expect(s.alert!.type, NotificationType.postLiked);
    });

    test('un tipo apagado no avisa (la insignia sí cuenta) y cancela sus '
        'recordatorios', () async {
      final bloc = w.global();
      bloc.add(const NotificationsStarted());
      await until(
        bloc.stream,
        (s) => s.unread == NotificationsWorld.seedUnread,
      );
      await flush();
      expect(w.reminders.scheduled.keys, contains('rem-sesion-hoy'));

      final saved = until(bloc.stream, (s) => !s.prefs.social);
      await sl<SaveNotificationPrefs>()(
        const NotificationPrefs(social: false, trainingReminders: false),
      );
      await saved;
      await flush();
      expect(w.reminders.scheduled.keys, isNot(contains('rem-sesion-hoy')));
      expect(w.reminders.scheduled, isNotEmpty);

      final counted = until(
        bloc.stream,
        (s) => s.unread == NotificationsWorld.seedUnread + 1,
      );
      w.remote.simulateArrival(w.me);
      final s = await counted;
      await flush();
      expect(bloc.state.alertId, 0);
      expect(s.alert, isNull);
    });

    test('en horario de silencio no avisa', () async {
      final bloc = w.global(now: () => DateTime(2026, 12, 16, 23));
      await sl<SaveNotificationPrefs>()(
        const NotificationPrefs(quietHours: QuietHours(enabled: true)),
      );
      await until(bloc.stream, (s) => s.prefs.quietHours.enabled);
      final counted = until(bloc.stream, (s) => s.unread > 0);
      w.remote.simulateArrival(w.me);
      await counted;
      await flush();
      expect(bloc.state.alertId, 0);
    });

    test('abrir una la marca leída', () async {
      final bloc = w.global();
      bloc.add(const NotificationsStarted());
      await until(
        bloc.stream,
        (s) => s.unread == NotificationsWorld.seedUnread,
      );
      await w.repository.getPage();
      final read = until(
        bloc.stream,
        (s) => s.unread == NotificationsWorld.seedUnread - 1,
      );
      bloc.add(
        const NotificationOpened(
          FakeNotificationsRemoteDataSource.requestNotificationId,
        ),
      );
      await read;
    });

    test('un push tocado se publica para abrirlo', () async {
      final bloc = w.global();
      final opened = until(bloc.stream, (s) => s.openedId == 1);
      w.push.simulateTap(w.remote.simulateArrival(w.me));
      expect((await opened).opened, isNotNull);
    });
  });

  group('Permiso', () {
    test('«Activar notificaciones»: concedido registra el teléfono', () async {
      final bloc = w.permission();
      bloc.add(const PermissionStarted());
      await until(bloc.stream, (s) => !s.granted);
      final done = until(bloc.stream, (s) => s.resultId == 1);
      bloc.add(const PermissionRequested());
      final s = await done;
      expect(s.granted, isTrue);
      expect(s.failed, isFalse);
      expect(w.remote.devices, hasLength(1));
    });

    test('negado: avisa el error y no se vuelve a pedir', () async {
      w.push.grant = false;
      final bloc = w.permission();
      final done = until(bloc.stream, (s) => s.resultId == 1);
      bloc.add(const PermissionRequested());
      final s = await done;
      expect(s.denied, isTrue);
      expect(s.failed, isTrue);
      expect(w.remote.devices, isEmpty);
    });

    test('la hoja se ofrece una sola vez y solo si no se ha pedido', () async {
      final offer = sl<PermissionOffer>();
      expect(await offer.shouldOffer(), isTrue);
      await offer.markOffered();
      expect(await offer.shouldOffer(), isFalse);

      final other = NotificationsWorld(
        push: FakePushNotificationsDataSource(status: PushPermission.denied),
      );
      await other.start();
      expect(await sl<PermissionOffer>().shouldOffer(), isFalse);
    });
  });

  test('los recordatorios se programan con el JSON que abren', () async {
    final bloc = w.global();
    bloc.add(const NotificationsStarted());
    await until(bloc.stream, (s) => s.unread > 0);
    await flush();
    expect(w.reminders.scheduled, isNotEmpty);
    final opened = w.repository.opened.first;
    w.reminders.simulateTap('rem-sesion-hoy');
    expect((await opened).type, NotificationType.sessionToday);
  });
}
