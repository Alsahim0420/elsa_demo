import '../../domain/entities/integration.dart';
import '../../domain/entities/training.dart';
import '../models/onboarding_progress_model.dart';
import '../models/training_draft_model.dart';
import '../models/training_goal_model.dart';
import '../models/training_plan_summary_model.dart';
import '../models/basic_profile_model.dart';

/// API del onboarding. Lanza `OnboardingException`.
abstract interface class OnboardingRemoteDataSource {
  /// Progreso guardado en el servidor, o `null` si la cuenta es nueva.
  Future<OnboardingProgressModel?> fetch(String userId);

  Future<void> save(String userId, OnboardingProgressModel progress);

  /// Vincula la cuenta de la integración (OAuth del proveedor).
  Future<void> connect(String userId, Integration integration);

  Future<void> disconnect(String userId, Integration integration);

  Future<List<TrainingGoalModel>> listGoals(Sport sport, TrainingIntent intent);

  Future<TrainingPlanSummaryModel> createPlan(
    String userId,
    TrainingDraftModel draft,
    BasicProfileModel profile,
  );
}
