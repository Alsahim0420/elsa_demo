import '../../domain/entities/basic_profile.dart';
import '../../domain/entities/integration.dart';
import '../../domain/entities/training.dart';
import '../models/basic_profile_model.dart';
import '../models/onboarding_progress_model.dart';
import '../models/training_draft_model.dart';
import '../models/training_goal_model.dart';
import '../models/training_plan_summary_model.dart';
import 'onboarding_exception.dart';
import 'onboarding_remote_data_source.dart';

/// Servidor simulado.
///
/// Datos de prueba:
/// - `u-laura` (laura.gomez@ejemplo.co): cuenta existente sin plan ni
///   dispositivo y le faltan sexo y nivel; al entrar ve las páginas de
///   primeros pasos.
/// - `u-terms` y `u-off` (cuentas existentes de los estados de acceso) ya
///   hicieron todos los pasos con pantalla: van directo a Inicio.
/// - Cualquier otra cuenta es nueva: empieza en el asistente.
/// - [failSaves] hace fallar los guardados («No pudimos guardar tu avance»).
/// - Conectar una integración en [failingIntegrations] falla.
class FakeOnboardingRemoteDataSource implements OnboardingRemoteDataSource {
  FakeOnboardingRemoteDataSource({
    this.latency = const Duration(milliseconds: 500),
    this.failSaves = false,
    this.failingIntegrations = const {},
  });

  final Duration latency;
  bool failSaves;
  Set<Integration> failingIntegrations;

  final Map<String, OnboardingProgressModel> _saved = {
    'u-laura': OnboardingProgressModel(
      entryCompleted: true,
      gettingStartedSeen: true,
      basicProfile: BasicProfileModel(
        birthDate: DateTime(1990, 3, 14),
        weightKg: 62,
        heightCm: 168,
      ),
    ),
    'u-terms': _allDone,
    'u-off': _allDone,
  };

  /// Plan creado, reloj conectado y datos básicos completos.
  static final _allDone = OnboardingProgressModel(
    entryCompleted: true,
    gettingStartedSeen: true,
    integrations: const {Integration.garmin: ConnectionStatus.connected},
    basicProfile: BasicProfileModel(
      birthDate: DateTime(1988, 7, 2),
      sex: Sex.female,
      weightKg: 58,
      heightCm: 164,
      level: SportLevel.intermediate,
    ),
    plan: const TrainingPlanSummaryModel(
      goalName: 'Mantener la forma',
      daysPerWeek: 4,
      weeklyHours: 6,
      initialFtpWatts: 190,
    ),
  );

  static const _goals = [
    TrainingGoalModel(
      id: 'keep-fit-cycling',
      name: 'Mantener la forma',
      description: 'Ciclo de 12 semanas para mantener tu forma.',
      sport: Sport.cycling,
      intent: TrainingIntent.keepFit,
    ),
    TrainingGoalModel(
      id: 'gran-fondo-bogota-2027',
      name: 'Gran Fondo Bogotá 2027',
      sport: Sport.cycling,
      intent: TrainingIntent.race,
    ),
    TrainingGoalModel(
      id: 'alto-de-letras',
      name: 'Alto de Letras',
      sport: Sport.cycling,
      intent: TrainingIntent.iconicClimb,
    ),
    TrainingGoalModel(
      id: 'climbing-skill',
      name: 'Mejorar en subida',
      description: 'Ocho semanas de fuerza y ritmo en puerto.',
      sport: Sport.cycling,
      intent: TrainingIntent.improveSkill,
    ),
    TrainingGoalModel(
      id: 'keep-fit-running',
      name: 'Mantener la forma',
      description: 'Ciclo de 12 semanas para mantener tu forma.',
      sport: Sport.running,
      intent: TrainingIntent.keepFit,
    ),
    TrainingGoalModel(
      id: 'media-maraton-bogota',
      name: 'Media Maratón de Bogotá',
      sport: Sport.running,
      intent: TrainingIntent.race,
    ),
    TrainingGoalModel(
      id: 'running-pace',
      name: 'Mejorar tu ritmo de 10 K',
      description: 'Ocho semanas de series y tempo.',
      sport: Sport.running,
      intent: TrainingIntent.improveSkill,
    ),
  ];

  Future<void> _delay() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);

  @override
  Future<OnboardingProgressModel?> fetch(String userId) async {
    await _delay();
    return _saved[userId];
  }

  @override
  Future<void> save(String userId, OnboardingProgressModel progress) async {
    await _delay();
    if (failSaves) {
      throw const OnboardingException(OnboardingException.saveFailed);
    }
    _saved[userId] = progress;
  }

  @override
  Future<void> connect(String userId, Integration integration) async {
    await _delay();
    if (failingIntegrations.contains(integration)) {
      throw const OnboardingException(OnboardingException.connectFailed);
    }
  }

  @override
  Future<void> disconnect(String userId, Integration integration) => _delay();

  /// Primero los de la intención elegida; después, los destacados del
  /// deporte (como en Penpot: «Mantener la forma», «Gran Fondo Bogotá 2027»
  /// y «Alto de Letras»).
  @override
  Future<List<TrainingGoalModel>> listGoals(
    Sport sport,
    TrainingIntent intent,
  ) async {
    await _delay();
    final ofSport = _goals.where((g) => g.sport == sport);
    return [
      ...ofSport.where((g) => g.intent == intent),
      ...ofSport.where(
        (g) =>
            g.intent != intent &&
            (g.intent == TrainingIntent.race ||
                g.intent == TrainingIntent.iconicClimb),
      ),
    ];
  }

  /// FTP inicial estimado con el nivel y el peso (W/kg), redondeado a 5 W.
  @override
  Future<TrainingPlanSummaryModel> createPlan(
    String userId,
    TrainingDraftModel draft,
    BasicProfileModel profile,
  ) async {
    await _delay();
    if (failSaves) {
      throw const OnboardingException(OnboardingException.saveFailed);
    }
    final wattsPerKg = switch (profile.level) {
      SportLevel.beginner => 2.2,
      SportLevel.advanced => 3.8,
      _ => 3.1,
    };
    final ftp = ((profile.weightKg ?? 68) * wattsPerKg / 5).round() * 5;
    return TrainingPlanSummaryModel(
      goalName: draft.goalName ?? '',
      daysPerWeek: draft.days.length,
      weeklyHours: draft.days.length * defaultHoursPerDay,
      initialFtpWatts: ftp,
    );
  }
}
