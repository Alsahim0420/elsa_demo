import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_file_source.dart';
import 'package:app_elsa_360/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:app_elsa_360/features/goals/domain/entities/subscription.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_sessions_between.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/mark_session_done.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/watch_session_changes.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/fake_integrations_remote_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/health_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/provider_auth_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/repositories/integrations_repository_impl.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_connection.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_provider.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/connect_integration.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/disconnect_integration.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/get_connections.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/open_integration_settings.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/sync_integration.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/watch_connections.dart';
import 'package:app_elsa_360/features/integrations/presentation/bloc/devices/devices_bloc.dart';
import 'package:app_elsa_360/features/integrations/presentation/bloc/health_permission/health_permission_bloc.dart';
import 'package:app_elsa_360/features/integrations/presentation/bloc/oauth_return/oauth_return_bloc.dart';

import '../goals/goals_test_helpers.dart';

export '../goals/goals_test_helpers.dart' show testNow, until;

/// Repositorios reales con fuentes simuladas sin latencia; hoy es
/// [testNow] (jueves: «Tempo en bici» planeada).
class IntegrationsWorld {
  IntegrationsWorld({
    Map<IntegrationProvider, IntegrationStatus>? initial,
    Set<IntegrationProvider>? linkedElsewhere,
    Set<IntegrationProvider>? failSync,
    Set<IntegrationProvider>? cancelFor,
    bool healthGranted = true,
    bool grantOnSettings = true,
    bool failLoads = false,
  }) : goals = FakeGoalsRemoteDataSource(
         latency: Duration.zero,
         tier: SubscriptionTier.premium,
         activeGoalId: 'g-medellin',
         now: () => testNow,
       ),
       remote = FakeIntegrationsRemoteDataSource(
         latency: Duration.zero,
         initial: initial,
         linkedElsewhere: linkedElsewhere,
         failSync: failSync,
         failLoads: failLoads,
         now: () => testNow,
       ),
       auth = FakeProviderAuthDataSource(
         latency: Duration.zero,
         cancelFor: cancelFor,
       ),
       health = FakeHealthDataSource(
         latency: Duration.zero,
         granted: healthGranted,
         grantOnSettings: grantOnSettings,
         now: () => testNow,
       );

  final FakeGoalsRemoteDataSource goals;
  final FakeIntegrationsRemoteDataSource remote;
  final FakeProviderAuthDataSource auth;
  final FakeHealthDataSource health;

  late final goalsRepository = GoalsRepositoryImpl(
    remote: goals,
    gpxFiles: FakeGpxFileSource(),
    athlete: StubAthlete(),
  );
  late final repository = IntegrationsRepositoryImpl(
    remote: remote,
    auth: auth,
    health: health,
    now: () => testNow,
  );

  late final getConnections = GetConnections(repository);
  late final watchConnections = WatchConnections(repository);
  late final connect = ConnectIntegration(repository);
  late final disconnect = DisconnectIntegration(repository);
  late final openSettings = OpenIntegrationSettings(repository);
  late final watchSessionChanges = WatchSessionChanges(goalsRepository);
  late final getSessionsBetween = GetSessionsBetween(goalsRepository);
  late final sync = SyncIntegration(
    repository,
    getSessionsBetween,
    MarkSessionDone(goalsRepository),
  );

  DevicesBloc devicesBloc() => DevicesBloc(
    getConnections: getConnections,
    connect: connect,
    disconnect: disconnect,
    sync: sync,
    openSettings: openSettings,
    watchConnections: watchConnections,
  );

  OAuthReturnBloc oauthBloc(
    IntegrationProvider provider, {
    bool linkedElsewhere = false,
  }) => OAuthReturnBloc(
    connect: connect,
    sync: sync,
    provider: provider,
    linkedElsewhere: linkedElsewhere,
  );

  HealthPermissionBloc healthBloc() =>
      HealthPermissionBloc(connect: connect, sync: sync);
}

/// Estado de [provider] en la lista.
IntegrationStatus statusOf(
  List<IntegrationConnection> list,
  IntegrationProvider provider,
) => list.firstWhere((c) => c.provider == provider).status;
