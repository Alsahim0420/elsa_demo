import 'dart:async';

import '../../../../core/error/result.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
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

/// Progreso del onboarding. Los datos básicos (fecha de nacimiento, sexo,
/// peso, estatura y nivel) son del perfil: se leen y guardan con el
/// [ProfileRepository], y cualquier cambio del perfil se refleja aquí. Lo
/// que una versión anterior guardó en el equipo se sube al perfil una vez.
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl({
    required this._remote,
    required this._local,
    required this._health,
    required this._profile,
  }) {
    _profile.profileChanges.listen(_onProfileChanged);
  }

  final OnboardingRemoteDataSource _remote;
  final OnboardingLocalDataSource _local;
  final HealthPermissionService _health;
  final ProfileRepository _profile;
  final _controller = StreamController<OnboardingProgress?>.broadcast();

  void _onProfileChanged(Profile profile) {
    final p = _progress;
    if (p == null || profile.userId != _userId) return;
    _publish(p.copyWith(basicProfile: profile.basic));
  }

  /// Sin los datos básicos: ya no se guardan con el progreso.
  static OnboardingProgressModel _model(OnboardingProgress p) =>
      OnboardingProgressModel.fromEntity(
        p.copyWith(basicProfile: const BasicProfile()),
      );

  /// Lo de [legacy] que le falta a [current] (el resto, `null`).
  static BasicProfile _missing(BasicProfile legacy, BasicProfile current) =>
      BasicProfile(
        birthDate: current.birthDate == null ? legacy.birthDate : null,
        sex: current.sex == null ? legacy.sex : null,
        weightKg: current.weightKg == null ? legacy.weightKg : null,
        heightCm: current.heightCm == null ? legacy.heightCm : null,
        level: current.level == null ? legacy.level : null,
      );

  static bool _isEmpty(BasicProfile b) =>
      b.missing.length == BasicField.values.length;

  /// Carga el perfil y sube lo que el onboarding tenía guardado y al perfil
  /// le falta. Si el perfil no carga, sigue con los datos guardados.
  Future<BasicProfile> _loadBasics(
    String userId,
    String name,
    BasicProfile legacy,
  ) async {
    switch (await _profile.load(userId, name: name)) {
      case Ok(:final value):
        final fill = _missing(legacy, value.basic);
        if (_isEmpty(fill)) return value.basic;
        final saved = await _profile.save(value.withBasic(fill));
        return switch (saved) {
          Ok(:final value) => value.basic,
          Err() => value.withBasic(fill).basic,
        };
      case Err():
        return legacy;
    }
  }

  String? _userId;
  OnboardingProgress? _progress;

  @override
  Stream<OnboardingProgress?> get progressChanges => _controller.stream;

  @override
  OnboardingProgress? get current => _progress;

  T _publish<T extends OnboardingProgress?>(T progress) {
    _progress = progress;
    _controller.add(progress);
    return progress;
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
      final model = _model(next);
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
  Future<Result<OnboardingProgress>> load(
    String userId, {
    String name = '',
  }) async {
    try {
      _userId = userId;
      _progress = null;
      final saved = await _local.read(userId) ?? await _remote.fetch(userId);
      // Cada carga es una nueva apertura de la app: si quedan pasos, las
      // páginas de primeros pasos se vuelven a mostrar.
      var progress = (saved?.toEntity() ?? const OnboardingProgress()).copyWith(
        entryCompleted: false,
      );
      final basics = await _loadBasics(userId, name, progress.basicProfile);
      progress = progress.copyWith(basicProfile: basics);
      await _local.write(userId, _model(progress));
      if (_userId != userId) {
        return const Err(OnboardingFailure(OnboardingFailureType.loadFailed));
      }
      _publish(progress);
      return Ok(progress);
    } catch (_) {
      return const Err(OnboardingFailure(OnboardingFailureType.loadFailed));
    }
  }

  @override
  void clear() {
    _userId = null;
    _profile.clear();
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
  Future<Result<OnboardingProgress>> saveBasicProfile(
    BasicProfile basic,
  ) async {
    final p = _progress;
    final current = _profile.current;
    if (p == null || current == null) {
      return const Err(OnboardingFailure(OnboardingFailureType.unknown));
    }
    return switch (await _profile.save(current.withBasic(basic))) {
      Ok(:final value) => Ok(_publish(p.copyWith(basicProfile: value.basic))),
      Err() => const Err(OnboardingFailure(OnboardingFailureType.saveFailed)),
    };
  }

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
