import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_file_source.dart';
import 'package:app_elsa_360/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_active_goal.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_week_sessions.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/watch_session_changes.dart';
import 'package:app_elsa_360/features/home/data/datasources/fake_home_remote_data_source.dart';
import 'package:app_elsa_360/features/home/data/repositories/home_repository_impl.dart';
import 'package:app_elsa_360/features/home/domain/usecases/get_home_highlights.dart';
import 'package:app_elsa_360/features/home/domain/usecases/get_training_snapshot.dart';
import 'package:app_elsa_360/features/home/presentation/bloc/home/home_bloc.dart';

import '../goals/goals_test_helpers.dart';

export '../goals/goals_test_helpers.dart' show testNow, until, StubAthlete;

/// Repositorios reales con fuentes simuladas sin latencia (hoy es
/// [testNow]). Con [activeGoalId] la persona ya tiene objetivo.
class HomeWorld {
  HomeWorld({
    String? activeGoalId = 'g-medellin',
    bool restToday = false,
    bool pro = true,
    Duration homeLatency = Duration.zero,
  }) : goals = FakeGoalsRemoteDataSource(
         latency: Duration.zero,
         isPro: () => pro,
         activeGoalId: activeGoalId,
         restToday: restToday,
         now: () => testNow,
       ),
       home = FakeHomeRemoteDataSource(
         latency: homeLatency,
         now: () => testNow,
       );

  final FakeGoalsRemoteDataSource goals;
  final FakeHomeRemoteDataSource home;

  late final goalsRepository = GoalsRepositoryImpl(
    remote: goals,
    gpxFiles: FakeGpxFileSource(),
    athlete: StubAthlete(),
  );
  late final homeRepository = HomeRepositoryImpl(remote: home);

  late final getWeekSessions = GetWeekSessions(goalsRepository);
  late final getTrainingSnapshot = GetTrainingSnapshot(
    GetActiveGoal(goalsRepository),
    getWeekSessions,
  );
  late final getHomeHighlights = GetHomeHighlights(homeRepository);

  HomeBloc homeBloc({Duration slowAfter = Duration.zero}) => HomeBloc(
    getTrainingSnapshot: getTrainingSnapshot,
    getHomeHighlights: getHomeHighlights,
    watchSessionChanges: WatchSessionChanges(goalsRepository),
    slowAfter: slowAfter,
    now: () => testNow,
  );
}
