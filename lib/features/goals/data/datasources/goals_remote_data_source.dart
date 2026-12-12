import '../../domain/entities/goal.dart';
import '../../domain/entities/ranking.dart';
import '../../domain/entities/session.dart';
import '../../domain/entities/subscription.dart';
import '../models/active_goal_model.dart';
import '../models/goal_model.dart';
import '../models/goal_ranking_model.dart';
import '../models/planned_session_model.dart';
import '../models/race_plan_model.dart';
import '../models/race_route_model.dart';
import '../models/saved_race_model.dart';

/// API de objetivos, planes de carrera, sesiones y suscripción. Lanza
/// `GoalsException`.
abstract interface class GoalsRemoteDataSource {
  Future<List<GoalModel>> searchGoals(String query);

  Future<GoalModel> fetchGoal(String id);

  Future<GoalRankingModel> fetchRanking(String goalId, RankingMetric metric);

  /// Objetivo al que la persona se unió; `null` si ninguno.
  Future<GoalModel?> fetchJoinedGoal();

  /// Objetivo al que la persona se unió, con el inicio de su plan; `null`
  /// si ninguno.
  Future<ActiveGoalModel?> fetchActiveGoal();

  Future<GoalModel> joinGoal(String id);

  Future<List<GoalModel>> findSimilar(String name);

  Future<GoalModel> createGoal({
    required String name,
    required DateTime date,
    required double distanceKm,
    required String city,
    required GoalSport sport,
    RaceRouteModel? route,
  });

  Future<List<RaceRouteModel>> searchRoutes(String raceName);

  Future<SavedRaceModel> saveOwnRace({
    required String name,
    required DateTime date,
    required GoalSport sport,
    required double distanceKm,
    required int startHour,
    required int startMinute,
    RaceRouteModel? route,
    int? elevationGainM,
  });

  Future<RacePlanModel> generatePlan({
    required String goalId,
    required double weightKg,
    RaceRouteModel? route,
  });

  /// Lanza `notFound` si el objetivo aún no tiene plan.
  Future<RacePlanModel> fetchPlan(String goalId);

  Future<RacePlanModel> regeneratePlan(String goalId);

  Future<RacePlanModel> changeRaceDate(String goalId, DateTime date);

  /// Sesiones de esta semana (de lunes a domingo).
  Future<List<PlannedSessionModel>> fetchWeekSessions();

  /// Sesiones con fecha en [[from], [to]), en orden.
  Future<List<PlannedSessionModel>> fetchSessionsBetween(
    DateTime from,
    DateTime to,
  );

  /// Omite la sesión (queda saltada).
  Future<PlannedSessionModel> skip(String id);

  Future<PlannedSessionModel> fetchSession(String id);

  Future<PlannedSessionModel> markDone(String id);

  Future<PlannedSessionModel> undoDone(String id);

  Future<PlannedSessionModel> reschedule(String id, DateTime date);

  /// Ajusta carga, duración o día (propuesta del coach aceptada).
  Future<PlannedSessionModel> adjust(
    String id, {
    int? tss,
    int? minutes,
    DateTime? date,
  });

  Future<void> sendToDevice(String id, SessionMode mode);

  Future<SubscriptionTier> fetchTier();

  Future<SubscriptionTier> startPremium();
}
