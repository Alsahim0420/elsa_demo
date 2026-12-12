import '../../../../core/error/result.dart';
import '../entities/goal.dart';
import '../entities/own_race.dart';
import '../entities/race_plan.dart';
import '../entities/race_route.dart';
import '../entities/ranking.dart';
import '../entities/session.dart';
import '../entities/subscription.dart';

/// Objetivos del catálogo, carreras propias, planes de carrera y sesiones.
abstract interface class GoalsRepository {
  /// Objetivos cuyo nombre contiene [query] (sin tildes); todos si está
  /// vacío.
  Future<Result<List<Goal>>> searchGoals(String query);

  Future<Result<Goal>> getGoal(String id);

  Future<Result<GoalRanking>> getRanking(String goalId, RankingMetric metric);

  /// Plan con que entrena hoy la persona; `null` si no tiene.
  Future<Result<CurrentPlan?>> getCurrentPlan();

  /// Objetivo al que la persona está unida; `null` si ninguno.
  Future<Result<ActiveGoal?>> getActiveGoal();

  /// Se une al objetivo: reemplaza el plan actual.
  Future<Result<Goal>> joinGoal(String goalId);

  /// Objetivos parecidos a [name], para no duplicar el catálogo.
  Future<Result<List<Goal>>> findSimilarGoals(String name);

  /// Crea el objetivo (como propuesta del atleta). Falla con
  /// `alreadyInCatalog` si ya existe para ese año.
  Future<Result<Goal>> createGoal(NewGoal goal);

  /// Abre el selector de archivos y lee el GPX elegido.
  Future<Result<GpxImport>> importGpx();

  /// Rutas propuestas para una carrera por su nombre.
  Future<Result<List<RaceRoute>>> searchRaceRoutes(String raceName);

  Future<Result<SavedRace>> saveOwnRace(OwnRace race);

  Future<Result<RacePlan>> generateRacePlan(RacePlanRequest request);

  Future<Result<RacePlan>> getRacePlan(String goalId);

  /// Arma el plan otra vez (gasta una de las regeneraciones).
  Future<Result<RacePlan>> regenerateRacePlan(String goalId);

  /// Cambia la fecha de la carrera y recalcula el plan.
  Future<Result<RacePlan>> changeRaceDate(String goalId, DateTime date);

  /// Sesiones de esta semana (de lunes a domingo), en orden.
  Future<Result<List<PlannedSession>>> getWeekSessions();

  /// Sesiones con fecha en [[from], [to]), en orden.
  Future<Result<List<PlannedSession>>> getSessionsBetween(
    DateTime from,
    DateTime to,
  );

  /// Omite la sesión (queda saltada). Propuesto: no está en Penpot.
  Future<Result<PlannedSession>> skipSession(String id);

  /// Cada sesión que cambia (hecha, deshecha, omitida o movida), para que
  /// Hoy, Semana e Inicio se actualicen sin recargar.
  Stream<PlannedSession> get sessionChanges;

  Future<Result<PlannedSession>> getSession(String id);

  Future<Result<PlannedSession>> markSessionDone(String id);

  Future<Result<PlannedSession>> undoSessionDone(String id);

  /// Mueve la sesión a [date] (solo Premium).
  Future<Result<PlannedSession>> rescheduleSession(String id, DateTime date);

  /// Ajusta carga, duración o día de la sesión (propuesta del coach
  /// aceptada). No pide Premium.
  Future<Result<PlannedSession>> adjustSession(
    String id,
    SessionAdjustment adjustment,
  );

  Future<Result<void>> sendSessionToDevice(String id, SessionMode mode);

  Future<Result<SubscriptionTier>> getSubscriptionTier();

  /// Activa Premium (simulado: no hay pagos todavía).
  Future<Result<SubscriptionTier>> startPremium();

  /// Peso de la persona (de sus datos básicos), si ya lo dio.
  Future<Result<double?>> getAthleteWeight();
}
