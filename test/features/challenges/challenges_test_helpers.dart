import 'package:app_elsa_360/features/challenges/data/datasources/fake_challenges_remote_data_source.dart';
import 'package:app_elsa_360/features/challenges/domain/entities/challenge.dart';
import 'package:app_elsa_360/features/challenges/domain/entities/challenge_activity.dart';
import 'package:app_elsa_360/features/challenges/domain/entities/challenge_change.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/close_challenge.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/enroll_club.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/get_challenge.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/get_challenge_clubs.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/get_challenge_ranking.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/get_challenges.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/join_challenge.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/leave_challenge.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/mark_celebrated.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/record_activity.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/save_challenge.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_actions/challenge_actions_bloc.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_detail/challenge_detail_bloc.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_form/challenge_form_bloc.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_list/challenge_list_bloc.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_progress/challenge_progress_bloc.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_ranking/challenge_ranking_bloc.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/get_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/get_my_clubs.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_event/club_event_bloc.dart'
    show ClubItemStatus;
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/domain/entities/goal.dart';
import 'package:app_elsa_360/features/goals/domain/entities/session.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_sessions_between.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_subscription_tier.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/mark_session_done.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/start_premium.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/watch_session_changes.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/fake_integrations_remote_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/health_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/provider_auth_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/repositories/integrations_repository_impl.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_connection.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_provider.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/get_connections.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/sync_integration.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/watch_new_activities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../clubs/clubs_test_helpers.dart';

export '../clubs/clubs_test_helpers.dart';

typedef RetosFake = FakeChallengesRemoteDataSource;

/// Reto de ciclismo del 1 al 31 de diciembre de 2026 ([testNow] es el 10).
Challenge challenge({
  ChallengeGoal goal = const ChallengeGoal(ChallengeMetric.distance, 100),
  DateTime? start,
  DateTime? end,
  GoalSport sport = GoalSport.cycling,
  bool indoor = true,
  DateTime? closedAt,
  DateTime? joinedAt,
  ChallengeProgress progress = const ChallengeProgress(),
  int participants = 5,
  int? capacity,
}) => Challenge(
  id: 'r',
  goal: goal,
  start: start ?? DateTime(2026, 12),
  end: end ?? DateTime(2026, 12, 31),
  sport: sport,
  indoorCounts: indoor,
  closedAt: closedAt,
  participants: participants,
  capacity: capacity,
  participation: joinedAt == null
      ? null
      : ChallengeParticipation(joinedAt: joinedAt, progress: progress),
);

/// Actividad de ciclismo que empieza en [at] y dura [minutes].
ChallengeActivity ride(
  DateTime at, {
  String? id,
  double km = 30,
  int elevation = 0,
  int minutes = 60,
  GoalSport sport = GoalSport.cycling,
  bool indoor = false,
  bool manual = false,
}) => ChallengeActivity(
  id: id ?? 'a-${at.toIso8601String()}',
  sport: sport,
  startedAt: at,
  finishedAt: at.add(Duration(minutes: minutes)),
  minutes: minutes,
  distanceKm: km,
  elevationM: elevation,
  indoor: indoor,
  isManual: manual,
);

/// Retos con repositorios reales y fuentes simuladas sin latencia. Garmin
/// está conectado y su próxima sincronización trae una salida de hoy.
class ChallengesWorld {
  ChallengesWorld({bool emptyWorld = false, bool connected = true})
    : clubs = ClubsWorld(
        emptyWorld: emptyWorld,
        goalsRemote: FakeGoalsRemoteDataSource(
          latency: Duration.zero,
          activeGoalId: 'g-medellin',
          now: () => testNow,
        ),
      ),
      integrations = IntegrationsRepositoryImpl(
        remote: FakeIntegrationsRemoteDataSource(
          latency: Duration.zero,
          initial: {
            if (connected) IntegrationProvider.garmin: IntegrationStatus.error,
          },
          now: () => testNow,
        ),
        auth: FakeProviderAuthDataSource(latency: Duration.zero),
        health: FakeHealthDataSource(
          latency: Duration.zero,
          now: () => testNow,
        ),
        now: () => testNow,
      ) {
    final sub = repository.changes.listen(changes.add);
    addTearDown(sub.cancel);
  }

  final ClubsWorld clubs;
  final IntegrationsRepositoryImpl integrations;
  final List<ChallengeChange> changes = [];

  late final repository = clubs.challenges;
  late final RetosFake remote = clubs.challengesRemote;
  late final goals = clubs.goals;
  late final watch = clubs.watchChallenges;
  late final getClub = GetClub(clubs.repository);
  late final markDone = MarkSessionDone(goals);
  late final sync = SyncIntegration(
    integrations,
    GetSessionsBetween(goals),
    markDone,
  );

  static Future<void> flush() async {
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<Challenge> load(String id) async {
    final c = (await repository.getChallenge(id)).ok;
    await flush();
    return c;
  }

  /// La sesión planeada de hoy («Tempo en bici»).
  Future<PlannedSession> today() async => (await GetSessionsBetween(goals)(
    SessionRange(DateTime(2026, 12, 10), DateTime(2026, 12, 11)),
  )).ok.firstWhere((x) => x.status == SessionStatus.planned);

  T _closing<T extends dynamic>(T bloc) {
    addTearDown(() => (bloc as dynamic).close());
    return bloc;
  }

  ChallengeListBloc list() => _closing(
    ChallengeListBloc(
      getChallenges: GetChallenges(repository),
      watchChallenges: watch,
      now: () => testNow,
    ),
  );
  ChallengeDetailBloc detail() => _closing(
    ChallengeDetailBloc(
      getChallenge: GetChallenge(repository, getClub),
      getClubs: GetChallengeClubs(
        repository,
        GetMyClubs(clubs.repository),
        now: () => testNow,
      ),
      getConnections: GetConnections(integrations),
      sync: sync,
      watchChallenges: watch,
      watchClubs: clubs.watch,
    ),
  );
  ChallengeRankingBloc ranking() => _closing(
    ChallengeRankingBloc(
      getRanking: GetChallengeRanking(repository, GetSubscriptionTier(goals)),
      startPremium: StartPremium(goals),
      watchChallenges: watch,
    ),
  );
  ChallengeActionsBloc actions() => _closing(
    ChallengeActionsBloc(
      join: JoinChallenge(repository, now: () => testNow),
      leave: LeaveChallenge(repository, now: () => testNow),
      enroll: EnrollClub(repository, now: () => testNow),
      close: CloseChallenge(repository, now: () => testNow),
    ),
  );
  ChallengeFormBloc form() => _closing(
    ChallengeFormBloc(
      save: SaveChallenge(repository, getClub, now: () => testNow),
      now: () => testNow,
    ),
  );
  ChallengeProgressBloc progress() => _closing(
    ChallengeProgressBloc(
      recordActivity: RecordSyncedActivity(repository),
      recordSession: RecordSessionChange(repository),
      markCelebrated: MarkCelebrated(repository),
      watchActivities: WatchNewActivities(integrations),
      watchSessions: WatchSessionChanges(goals),
      watchChallenges: watch,
    ),
  );

  Future<ChallengeListState> openList(ChallengeListBloc bloc) {
    final wait = until(
      bloc.stream,
      (s) => s.status != ChallengeListStatus.loading,
    );
    bloc.add(const ChallengeListStarted());
    return wait;
  }

  Future<ChallengeDetailState> openDetail(
    ChallengeDetailBloc bloc,
    String id, {
    ChallengeTab? tab,
  }) {
    final wait = until(bloc.stream, (s) => s.status != ClubItemStatus.loading);
    bloc.add(ChallengeDetailStarted(id, tab: tab));
    return wait;
  }

  Future<ChallengeRankingState> openRanking(
    ChallengeRankingBloc bloc,
    String id,
  ) {
    final wait = until(
      bloc.stream,
      (s) => s.status != ChallengeRankingStatus.loading,
    );
    bloc.add(ChallengeRankingStarted(id));
    return wait;
  }

  /// Pide una acción y espera su aviso.
  Future<ChallengeNotice?> act(
    ChallengeActionsBloc bloc,
    ChallengeActionsEvent event,
  ) async {
    final wait = bloc.stream.first;
    bloc.add(event);
    final state = await wait;
    await flush();
    return state.notice;
  }
}
