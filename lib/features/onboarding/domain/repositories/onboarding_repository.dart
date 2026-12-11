import '../../../../core/error/result.dart';
import '../entities/basic_profile.dart';
import '../entities/getting_started.dart';
import '../entities/integration.dart';
import '../entities/onboarding_progress.dart';
import '../entities/training.dart';

/// Progreso del onboarding y los primeros pasos de la persona con sesión.
///
/// Toda operación que lo cambia lo publica en [progressChanges] (la
/// redirección y la tarjeta de Inicio lo escuchan). Si guardar falla, el
/// progreso no cambia y se devuelve el fallo.
abstract interface class OnboardingRepository {
  Stream<OnboardingProgress?> get progressChanges;

  /// `null` sin persona cargada.
  OnboardingProgress? get current;

  /// Carga el progreso de [userId]: primero lo guardado en el equipo (para
  /// retomar tras cerrar la app), si no, lo del servidor. Cada carga cuenta
  /// como una apertura de la app: las páginas de primeros pasos vuelven a
  /// estar pendientes si queda algún paso.
  Future<Result<OnboardingProgress>> load(String userId, {String name = ''});

  /// Olvida el progreso en memoria (al salir).
  void clear();

  /// Páginas de primeros pasos terminadas o saltadas en esta apertura.
  Future<Result<OnboardingProgress>> completeEntry();

  /// Integraciones que se ofrecen en esta plataforma.
  List<Integration> get availableIntegrations;

  /// Conecta o desconecta. Apple Health pide antes el permiso del sistema;
  /// si se niega, queda en [ConnectionStatus.denied].
  Future<Result<OnboardingProgress>> setIntegration(
    Integration integration, {
    required bool connected,
  });

  /// Abre los ajustes del sistema para dar el permiso negado.
  Future<void> openPermissionSettings();

  /// Los guarda en el perfil (fuente única) y los refleja en el progreso.
  Future<Result<OnboardingProgress>> saveBasicProfile(BasicProfile profile);

  Future<Result<List<TrainingGoal>>> listGoals(
    Sport sport,
    TrainingIntent intent,
  );

  /// Guarda el borrador del asistente (paso actual y respuestas).
  Future<Result<OnboardingProgress>> saveDraft(TrainingDraft draft);

  /// Crea el plan con las respuestas; guarda el plan y borra el borrador.
  Future<Result<TrainingPlanSummary>> createPlan(TrainingDraft draft);

  Future<Result<OnboardingProgress>> updateGettingStarted(
    GettingStartedPrefs prefs,
  );
}
