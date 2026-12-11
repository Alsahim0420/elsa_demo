import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/goals/domain/entities/goal.dart';
import 'package:app_elsa_360/features/goals/domain/entities/session.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_sessions_between.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/fake_integrations_remote_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/models/integration_models.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_connection.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_failure.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_provider.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/synced_activity.dart';
import 'package:flutter_test/flutter_test.dart';

import 'integrations_test_helpers.dart';

const s = AppStringsEs();

T ok<T>(Result<T> r) => (r as Ok<T>).value;
IntegrationFailureType? failure(Result<Object?> r) => switch (r) {
  Err(failure: IntegrationFailure(:final type)) => type,
  _ => null,
};

void main() {
  const strava = IntegrationProvider.strava;
  const health = IntegrationProvider.appleHealth;

  group('conexiones', () {
    test('estados iniciales de ACT-003', () async {
      final w = IntegrationsWorld();
      final list = ok(await w.getConnections(const NoParams()));
      expect(list.map((c) => c.provider), IntegrationProvider.values);
      expect(statusOf(list, strava), IntegrationStatus.connected);
      expect(
        statusOf(list, IntegrationProvider.garmin),
        IntegrationStatus.reconnectRequired,
      );
      expect(
        statusOf(list, IntegrationProvider.polar),
        IntegrationStatus.error,
      );
      expect(statusOf(list, health), IntegrationStatus.disconnected);
      expect(list.first.copyWith().status, IntegrationStatus.reconnectRequired);
      final lastSync = list.firstWhere((c) => c.provider == strava).lastSyncAt;
      expect(lastSync, DateTime(2026, 12, 10, 6, 12));
    });

    test('si falla la carga devuelve loadFailed', () async {
      final w = IntegrationsWorld(failLoads: true);
      expect(
        failure(await w.getConnections(const NoParams())),
        IntegrationFailureType.loadFailed,
      );
    });

    test('conectar pasa por «Conectando» y queda conectado', () async {
      final w = IntegrationsWorld(
        initial: FakeIntegrationsRemoteDataSource.allDisconnected,
      );
      await w.getConnections(const NoParams());
      final seen = <IntegrationStatus>[];
      final sub = w.watchConnections().listen(
        (l) => seen.add(statusOf(l, strava)),
      );
      final r = await w.connect(strava);
      expect(ok(r).status, IntegrationStatus.connected);
      await Future<void>.delayed(Duration.zero);
      expect(seen, [IntegrationStatus.connecting, IntegrationStatus.connected]);
      await sub.cancel();
    });

    test(
      'cuenta ligada a otro perfil o cancelada: vuelve como estaba',
      () async {
        final w = IntegrationsWorld(
          initial: FakeIntegrationsRemoteDataSource.allDisconnected,
          linkedElsewhere: {strava},
          cancelFor: {IntegrationProvider.wahoo},
        );
        final list = ok(await w.getConnections(const NoParams()));
        expect(statusOf(list, strava), IntegrationStatus.disconnected);
        expect(
          failure(await w.connect(strava)),
          IntegrationFailureType.accountLinkedElsewhere,
        );
        expect(
          failure(await w.connect(IntegrationProvider.wahoo)),
          IntegrationFailureType.cancelled,
        );
        final after = ok(await w.getConnections(const NoParams()));
        expect(statusOf(after, strava), IntegrationStatus.disconnected);
        expect(
          statusOf(after, IntegrationProvider.wahoo),
          IntegrationStatus.disconnected,
        );
      },
    );

    test('salud: permiso negado y luego concedido en Ajustes', () async {
      final w = IntegrationsWorld(healthGranted: false);
      await w.getConnections(const NoParams());
      expect(
        failure(await w.connect(health)),
        IntegrationFailureType.permissionDenied,
      );
      var list = ok(await w.getConnections(const NoParams()));
      expect(statusOf(list, health), IntegrationStatus.permissionDenied);

      await w.openSettings();
      expect(ok(await w.connect(health)).status, IntegrationStatus.connected);
      list = ok(await w.getConnections(const NoParams()));
      expect(statusOf(list, health), IntegrationStatus.connected);
    });

    test('desconectar borra la última sincronización', () async {
      final w = IntegrationsWorld();
      await w.getConnections(const NoParams());
      final c = ok(await w.disconnect(strava));
      expect(c.status, IntegrationStatus.disconnected);
      expect(c.lastSyncAt, isNull);
    });
  });

  group('sincronizar', () {
    Future<PlannedSession> todaySession(IntegrationsWorld w) async {
      final today = DateTime(2026, 12, 10);
      final r = await w.getSessionsBetween(
        SessionRange(today, today.add(const Duration(days: 1))),
      );
      return ok(r).single;
    }

    test(
      'completa la sesión del plan del mismo día y deporte, una vez',
      () async {
        final w = IntegrationsWorld();
        await w.getConnections(const NoParams());
        final session = await todaySession(w);
        expect(session.status, SessionStatus.planned);
        final changed = until(
          w.watchSessionChanges(),
          (x) => x.id == session.id,
        );

        final r = ok(await w.sync(IntegrationProvider.polar));
        expect(r.activities, hasLength(2));
        expect(r.completedSessionIds, [session.id]);
        expect((await changed).status, SessionStatus.done);
        expect((await todaySession(w)).status, SessionStatus.done);
        final list = ok(await w.getConnections(const NoParams()));
        expect(
          statusOf(list, IntegrationProvider.polar),
          IntegrationStatus.connected,
        );

        // La segunda vez no trae nada nuevo.
        final again = ok(await w.sync(IntegrationProvider.polar));
        expect(again.activities, isEmpty);
        expect(again.completedSessionIds, isEmpty);
      },
    );

    test('pasa por «Sincronizando»; si falla queda en error', () async {
      final w = IntegrationsWorld(failSync: {strava});
      await w.getConnections(const NoParams());
      final seen = <IntegrationStatus>[];
      final sub = w.watchConnections().listen(
        (l) => seen.add(statusOf(l, strava)),
      );
      expect(failure(await w.sync(strava)), IntegrationFailureType.syncFailed);
      await Future<void>.delayed(Duration.zero);
      expect(seen, [IntegrationStatus.syncing, IntegrationStatus.error]);
      await sub.cancel();
    });

    test('Apple Health lee los entrenos y completa la sesión', () async {
      final w = IntegrationsWorld();
      await w.getConnections(const NoParams());
      await w.connect(health);
      final r = ok(await w.sync(health));
      expect(r.activities.single.provider, health);
      expect(r.completedSessionIds, hasLength(1));
    });
  });

  test('modelos: JSON de ida y vuelta', () {
    final m = SyncResponseModel(
      connection: IntegrationConnectionModel(
        provider: strava,
        status: IntegrationStatus.connected,
        lastSyncAt: testNow,
      ),
      activities: [
        SyncedActivityModel(
          id: 'a',
          provider: strava,
          sport: GoalSport.cycling,
          startedAt: testNow,
          minutes: 60,
          distanceKm: 20,
        ),
      ],
    );
    final back = SyncResponseModel.fromJson(m.toJson());
    expect(back.connection.toEntity().status, IntegrationStatus.connected);
    final a = back.activities.single.toEntity();
    expect(a, isA<SyncedActivity>());
    expect(a.minutes, 60);
    expect(
      m.toJson()['connection'],
      containsPair('last_sync_at', isA<String>()),
    );
  });

  test('textos: última sincronización', () {
    final now = DateTime(2026, 12, 10, 9);
    expect(
      s.integrationLastSync(DateTime(2026, 12, 10, 6, 12), now),
      'Última sincronización: hoy, 6:12 a. m.',
    );
    expect(
      s.integrationLastSync(DateTime(2026, 12, 9, 18, 5), now),
      'Última sincronización: ayer, 6:05 p. m.',
    );
    expect(
      s.integrationLastSync(DateTime(2026, 12, 1, 0, 30), now),
      'Última sincronización: 1 de diciembre, 12:30 a. m.',
    );
    expect(s.oauthSuccessTitle('Strava'), 'STRAVA CONECTADO!');
    expect(
      s.integrationSynced('Polar', 1),
      'Polar sincronizado · completamos 1 sesión de tu plan',
    );
  });
}
