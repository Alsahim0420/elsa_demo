import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_file_source.dart';
import 'package:app_elsa_360/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:app_elsa_360/features/goals/domain/entities/subscription.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_active_goal.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/get_sessions_between.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/mark_session_done.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/skip_session.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/watch_session_changes.dart';
import 'package:app_elsa_360/features/training/data/datasources/fake_training_remote_data_source.dart';
import 'package:app_elsa_360/features/training/data/repositories/training_repository_impl.dart';
import 'package:app_elsa_360/features/training/domain/usecases/get_load_calendar.dart';
import 'package:app_elsa_360/features/training/domain/usecases/get_performance_trend.dart';
import 'package:app_elsa_360/features/training/domain/usecases/get_today_overview.dart';
import 'package:app_elsa_360/features/training/domain/usecases/get_week_analysis.dart';
import 'package:app_elsa_360/features/training/domain/usecases/save_recovery_metrics.dart';
import 'package:app_elsa_360/features/training/presentation/bloc/training_today/training_today_bloc.dart';
import 'package:app_elsa_360/features/training/presentation/bloc/training_week/training_week_bloc.dart';

import '../goals/goals_test_helpers.dart';

export '../goals/goals_test_helpers.dart' show testNow, until, StubAthlete;

/// Lunes de la semana de [testNow] (jueves 10 de diciembre de 2026).
final testMonday = DateTime(2026, 12, 7);

/// Repositorios reales con fuentes simuladas sin latencia (hoy es
/// [testNow]). Con [activeGoalId] la persona tiene plan.
class TrainingWorld {
  TrainingWorld({
    String? activeGoalId = 'g-medellin',
    bool restToday = false,
    bool hasDevice = true,
  }) : goals = FakeGoalsRemoteDataSource(
         latency: Duration.zero,
         tier: SubscriptionTier.premium,
         activeGoalId: activeGoalId,
         restToday: restToday,
         now: () => testNow,
       ),
       training = FakeTrainingRemoteDataSource(
         latency: Duration.zero,
         hasDevice: hasDevice,
         now: () => testNow,
       );

  final FakeGoalsRemoteDataSource goals;
  final FakeTrainingRemoteDataSource training;

  late final goalsRepository = GoalsRepositoryImpl(
    remote: goals,
    gpxFiles: FakeGpxFileSource(),
    athlete: StubAthlete(),
  );
  late final trainingRepository = TrainingRepositoryImpl(remote: training);

  late final getActiveGoal = GetActiveGoal(goalsRepository);
  late final getSessionsBetween = GetSessionsBetween(goalsRepository);
  late final watchSessionChanges = WatchSessionChanges(goalsRepository);
  late final markSessionDone = MarkSessionDone(goalsRepository);
  late final skipSession = SkipSession(goalsRepository);

  late final getTodayOverview = GetTodayOverview(
    trainingRepository,
    getActiveGoal,
    getSessionsBetween,
  );
  late final getLoadCalendar = GetLoadCalendar(
    getActiveGoal,
    getSessionsBetween,
  );
  late final getWeekAnalysis = GetWeekAnalysis(
    trainingRepository,
    getActiveGoal,
    getSessionsBetween,
  );
  late final getPerformanceTrend = GetPerformanceTrend(trainingRepository);
  late final saveRecoveryMetrics = SaveRecoveryMetrics(trainingRepository);

  TrainingTodayBloc todayBloc() => TrainingTodayBloc(
    getTodayOverview: getTodayOverview,
    getLoadCalendar: getLoadCalendar,
    saveRecoveryMetrics: saveRecoveryMetrics,
    watchSessionChanges: watchSessionChanges,
    now: () => testNow,
  );

  TrainingWeekBloc weekBloc() => TrainingWeekBloc(
    getWeekAnalysis: getWeekAnalysis,
    getPerformanceTrend: getPerformanceTrend,
    watchSessionChanges: watchSessionChanges,
    now: () => testNow,
  );
}
