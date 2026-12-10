import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/race_plan.dart';
import '../repositories/goals_repository.dart';

/// «Generar mi plan». Mientras no haya backend, simula lo que tarda armar
/// el plan con [latency] (sin espera en pruebas).
class GenerateRacePlan extends UseCase<RacePlan, RacePlanRequest> {
  const GenerateRacePlan(
    this._repository, {
    this.latency = const Duration(milliseconds: 1500),
  });

  final GoalsRepository _repository;
  final Duration latency;

  @override
  Future<Result<RacePlan>> call(RacePlanRequest params) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return _repository.generateRacePlan(params);
  }
}
