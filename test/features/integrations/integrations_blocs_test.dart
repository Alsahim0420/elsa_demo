import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/fake_integrations_remote_data_source.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_connection.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_provider.dart';
import 'package:app_elsa_360/features/integrations/presentation/bloc/devices/devices_bloc.dart';
import 'package:app_elsa_360/features/integrations/presentation/bloc/health_permission/health_permission_bloc.dart';
import 'package:app_elsa_360/features/integrations/presentation/bloc/oauth_return/oauth_return_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'integrations_test_helpers.dart';

void main() {
  const strava = IntegrationProvider.strava;
  const polar = IntegrationProvider.polar;
  const health = IntegrationProvider.appleHealth;

  group('DevicesBloc', () {
    Future<DevicesBloc> started(IntegrationsWorld w) async {
      final bloc = w.devicesBloc();
      final ready = until(bloc.stream, (s) => s.status == DevicesStatus.ready);
      bloc.add(const DevicesStarted());
      await ready;
      return bloc;
    }

    test('lista los proveedores; si falla, error y reintentar', () async {
      final w = IntegrationsWorld(failLoads: true);
      final bloc = w.devicesBloc();
      final failed = until(
        bloc.stream,
        (s) => s.status == DevicesStatus.failure,
      );
      bloc.add(const DevicesStarted());
      await failed;

      w.remote.failLoads = false;
      final ready = until(bloc.stream, (s) => s.status == DevicesStatus.ready);
      bloc.add(const DevicesRetried());
      expect((await ready).connections, hasLength(6));
      await bloc.close();
    });

    test('conectar abre la vuelta de OAuth (éxito o cuenta ligada); '
        'cancelar no hace nada', () async {
      final w = IntegrationsWorld(
        initial: FakeIntegrationsRemoteDataSource.allDisconnected,
        linkedElsewhere: {IntegrationProvider.garmin},
        cancelFor: {IntegrationProvider.wahoo},
      );
      final bloc = await started(w);

      var next = until(bloc.stream, (s) => s.oauthId == 1);
      bloc.add(const DevicesConnectRequested(strava));
      var s = await next;
      expect(s.oauth!.provider, strava);
      expect(s.oauth!.linkedElsewhere, isFalse);
      s = await until(
        bloc.stream,
        (s) => statusOf(s.connections, strava) == IntegrationStatus.connected,
      );

      next = until(bloc.stream, (s) => s.oauthId == 2);
      bloc.add(const DevicesConnectRequested(IntegrationProvider.garmin));
      expect((await next).oauth!.linkedElsewhere, isTrue);

      final back = until(
        bloc.stream,
        (s) =>
            statusOf(s.connections, IntegrationProvider.wahoo) ==
            IntegrationStatus.disconnected,
      );
      bloc.add(const DevicesConnectRequested(IntegrationProvider.wahoo));
      await back;
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.oauthId, 2);
      expect(bloc.state.notice, DevicesNotice.none);
      await bloc.close();
    });

    test('sincronizar completa la sesión de hoy; si falla, aviso', () async {
      final w = IntegrationsWorld(failSync: {strava});
      final bloc = await started(w);

      var notice = until(bloc.stream, (s) => s.noticeId == 1);
      bloc.add(const DevicesSyncRequested(polar));
      var s = await notice;
      expect(s.notice, DevicesNotice.synced);
      expect(s.noticeProvider, polar);
      expect(s.completedSessions, 1);

      notice = until(bloc.stream, (s) => s.noticeId == 2);
      bloc.add(const DevicesSyncRequested(strava));
      s = await notice;
      expect(s.notice, DevicesNotice.syncFailed);
      // La lista llega por el flujo de conexiones.
      await until(
        bloc.stream,
        (s) => statusOf(s.connections, strava) == IntegrationStatus.error,
      );
      await bloc.close();
    });

    test('desconectar (tras confirmar)', () async {
      final w = IntegrationsWorld();
      final bloc = await started(w);
      final notice = until(bloc.stream, (s) => s.noticeId == 1);
      bloc.add(const DevicesDisconnectConfirmed(strava));
      final s = await notice;
      expect(s.notice, DevicesNotice.unlinked);
      await until(
        bloc.stream,
        (s) =>
            statusOf(s.connections, strava) == IntegrationStatus.disconnected,
      );
      await bloc.close();
    });

    test('permiso negado: «Reconectar» abre Ajustes y, con permiso, '
        'sincroniza', () async {
      final w = IntegrationsWorld(healthGranted: false);
      final bloc = await started(w);
      await w.connect(health);
      await until(
        bloc.stream,
        (s) =>
            statusOf(s.connections, health) ==
            IntegrationStatus.permissionDenied,
      );

      final notice = until(bloc.stream, (s) => s.noticeId == 1);
      bloc.add(const DevicesSettingsRequested(health));
      final s = await notice;
      expect(s.notice, DevicesNotice.synced);
      expect(statusOf(s.connections, health), IntegrationStatus.connected);
      await bloc.close();
    });

    test('permiso negado y sigue sin darlo en Ajustes', () async {
      final w = IntegrationsWorld(healthGranted: false, grantOnSettings: false);
      final bloc = await started(w);
      final notice = until(bloc.stream, (s) => s.noticeId == 1);
      bloc.add(const DevicesSettingsRequested(health));
      expect((await notice).notice, DevicesNotice.permissionDenied);
      await bloc.close();
    });
  });

  group('OAuthReturnBloc', () {
    test('éxito: sincroniza y termina con las sesiones completadas', () async {
      final w = IntegrationsWorld(
        initial: FakeIntegrationsRemoteDataSource.allDisconnected,
      );
      await w.connect(strava);
      final bloc = w.oauthBloc(strava);
      expect(bloc.state.isSuccess, isTrue);
      final done = until(
        bloc.stream,
        (s) => s.status == OAuthReturnStatus.synced,
      );
      bloc.add(const OAuthReturnStarted());
      expect((await done).completedSessions, 1);
      await bloc.close();
    });

    test('cuenta ligada a otro perfil: «Reintentar» sigue en error hasta '
        'que se libera', () async {
      final w = IntegrationsWorld(
        initial: FakeIntegrationsRemoteDataSource.allDisconnected,
        linkedElsewhere: {strava},
      );
      final bloc = w.oauthBloc(strava, linkedElsewhere: true);
      bloc.add(const OAuthReturnStarted());
      expect(bloc.state.status, OAuthReturnStatus.error);

      var next = until(bloc.stream, (s) => s.status == OAuthReturnStatus.error);
      bloc.add(const OAuthReturnRetried());
      expect((await next).linkedElsewhere, isTrue);

      w.remote.linkedElsewhere.clear();
      next = until(bloc.stream, (s) => s.status == OAuthReturnStatus.synced);
      bloc.add(const OAuthReturnRetried());
      await next;
      await bloc.close();
    });

    test('si la sincronización falla, termina igual (Dispositivos muestra '
        '«Error»)', () async {
      final w = IntegrationsWorld(failSync: {strava});
      final bloc = w.oauthBloc(strava);
      final done = until(
        bloc.stream,
        (s) => s.status == OAuthReturnStatus.syncFailed,
      );
      bloc.add(const OAuthReturnStarted());
      await done;
      await bloc.close();
    });
  });

  group('HealthPermissionBloc', () {
    test('con permiso: conecta y trae los entrenos', () async {
      final w = IntegrationsWorld();
      await w.getConnections(const NoParams());
      final bloc = w.healthBloc();
      final done = until(
        bloc.stream,
        (s) => s.status == HealthPermissionStatus.connected,
      );
      bloc.add(const HealthContinuePressed());
      expect((await done).completedSessions, 1);
      await bloc.close();
    });

    test('permiso negado', () async {
      final w = IntegrationsWorld(healthGranted: false);
      final bloc = w.healthBloc();
      final done = until(
        bloc.stream,
        (s) => s.status == HealthPermissionStatus.denied,
      );
      bloc.add(const HealthContinuePressed());
      expect((await done).attempt, 1);
      final list = await w.repository.getConnections();
      expect(
        list.fold((l) => statusOf(l, health), (_) => null),
        IntegrationStatus.permissionDenied,
      );
      await bloc.close();
    });
  });
}
