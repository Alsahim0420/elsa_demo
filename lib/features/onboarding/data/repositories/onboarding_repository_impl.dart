import 'dart:async';

import '../../../../core/error/result.dart';
import '../../domain/entities/basic_profile.dart';
import '../../domain/entities/getting_started.dart';
import '../../domain/entities/health_permission.dart';
import '../../domain/entities/integration.dart';
import '../../domain/entities/onboarding_failure.dart';
import '../../domain/entities/onboarding_progress.dart';
import '../../domain/entities/training.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../../domain/services/health_permission_service.dart';
import '../datasources/onboarding_exception.dart';
import '../datasources/onboarding_local_data_source.dart';
import '../datasources/onboarding_remote_data_source.dart';
import '../models/basic_profile_model.dart';
import '../models/onboarding_progress_model.dart';
import '../models/training_draft_model.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl({
    required this._remote,
    required this._local,
    required this._health,
  });

  final OnboardingRemoteDataSource _remote;
  final OnboardingLocalDataSource _local;
  final HealthPermissionService _health;
  final _controller = StreamController<OnboardingProgress?>.broadcast();

  String? _userId;
  OnboardingProgress? _progress;

  @override
  Stream<OnboardingProgress?> get progressChanges => _controller.stream;

  @override
  OnboardingProgress? get current => _progress;

  void _publish(OnboardingProgress? progress) {
    _progress = progress;
    _controller.add(progress);
  }

  static OnboardingFailure _toFailure(Object e) =>
      OnboardingFailure(switch (e) {
        OnboardingException(code: OnboardingException.connectFailed) =>
          OnboardingFailureType.connectFailed,
        OnboardingException() => OnboardingFailureType.saveFailed,
        _ => OnboardingFailureType.unknown,
      });

  /// Guarda [next] en el servidor y en el equipo, y lo publica. Si falla,
  /// el progreso no cambia.
  Future<Result<OnboardingProgress>> _persist(OnboardingProgress next) async {
    final userId = _userId;
    if (userId == null) {
      return const Err(OnboardingFailure(OnboardingFailureType.unknown));
    }
    try {
      final model = OnboardingProgressModel.fromEntity(next);
      await _remote.save(userId, model);
      await _local.write(userId, model);
      _publish(next);
      return Ok(next);
    } catch (e) {
      return Err(_toFailure(e));
    }
  }

  Future<Result<OnboardingProgress>> _update(
    OnboardingProgress Function(OnboardingProgress p) change,
  ) async {
    final p = _progress;
    if (p == null) {
      return const Err(OnboardingFailure(OnboardingFailureType.unknown));
    }
    return _persist(change(p));
  }

  @override
  Future<Result<OnboardingProgress>> load(String userId) async {
    try {
      final saved = await _local.read(userId) ?? await _remote.fetch(userId);
      // Cada carga es una nueva apertura de la app: si quedan pasos, las
      // páginas de primeros pasos se vuelven a mostrar.
      final progress = (saved?.toEntity() ?? const OnboardingProgress())
          .copyWith(entryCompleted: false);
      await _local.write(userId, OnboardingProgressModel.fromEntity(progress));
      _userId = userId;
      _publish(progress);
      return Ok(progress);
    } catch (_) {
      return const Err(OnboardingFailure(OnboardingFailureType.loadFailed));
    }
  }

  @override
  void clear() {
    _userId = null;
    _publish(null);
  }

  @override
  Future<Result<OnboardingProgress>> completeEntry() =>
      _update((p) => p.copyWith(entryCompleted: true));

  @override
  List<Integration> get availableIntegrations => [
    for (final i in Integration.values)
      if (i != Integration.appleHealth || _health.isAvailable) i,
  ];

  @override
  Future<Result<OnboardingProgress>> setIntegration(
    Integration integration, {
    required bool connected,
  }) async {
    final userId = _userId;
    if (userId == null || _progress == null) {
      return const Err(OnboardingFailure(OnboardingFailureType.unknown));
    }
    var status = connected
        ? ConnectionStatus.connected
        : ConnectionStatus.disconnected;
    try {
      if (connected && integration == Integration.appleHealth) {
        final permission = await _health.request();
        if (permission != HealthPermissionStatus.granted) {
          status = ConnectionStatus.denied;
        }
      }
      if (status == ConnectionStatus.connected) {
        await _remote.connect(userId, integration);
      } else if (!connected) {
        await _remote.disconnect(userId, integration);
      }
    } catch (e) {
      return Err(_toFailure(e));
    }
    return _update(
      (p) => p.copyWith(integrations: {...p.integrations, integration: status}),
    );
  }

  @override
  Future<void> openPermissionSettings() => _health.openSettings();

  @override
  Future<Result<OnboardingProgress>> saveBasicProfile(BasicProfile profile) =>
      _update((p) => p.copyWith(basicProfile: profile));

  @override
  Future<Result<List<TrainingGoal>>> listGoals(
    Sport sport,
    TrainingIntent intent,
  ) async {
    try {
      final goals = await _remote.listGoals(sport, intent);
      return Ok([for (final g in goals) g.toEntity()]);
    } catch (_) {
      return const Err(OnboardingFailure(OnboardingFailureType.loadFailed));
    }
  }

  @override
  Future<Result<OnboardingProgress>> saveDraft(TrainingDraft draft) =>
      _update((p) => p.copyWith(draft: () => draft));

  @override
  Future<Result<TrainingPlanSummary>> createPlan(TrainingDraft draft) async {
    final userId = _userId;
    final p = _progress;
    if (userId == null || p == null) {
      return const Err(OnboardingFailure(OnboardingFailureType.unknown));
    }
    try {
      final plan = (await _remote.createPlan(
        userId,
        TrainingDraftModel.fromEntity(draft),
        BasicProfileModel.fromEntity(p.basicProfile),
      )).toEntity();
      final saved = await _persist(
        p.copyWith(plan: () => plan, draft: () => null),
      );
      return switch (saved) {
        Ok() => Ok(plan),
        Err(:final failure) => Err(failure),
      };
    } catch (e) {
      return Err(_toFailure(e));
    }
  }

  @override
  Future<Result<OnboardingProgress>> updateGettingStarted(
    GettingStartedPrefs prefs,
  ) => _update((p) => p.copyWith(gettingStarted: prefs));
}
