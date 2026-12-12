import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/coach_agent.dart';
import '../entities/coach_message.dart';
import '../repositories/coach_repository.dart';

class ChooseCoachStyleParams {
  const ChooseCoachStyleParams(this.agentId, this.style);
  final String agentId;
  final CoachStyle style;
}

/// «Confirmar estilo» (COA-005). Devuelve el saludo del coach (bienvenida).
class ChooseCoachStyle extends UseCase<CoachMessage, ChooseCoachStyleParams> {
  const ChooseCoachStyle(this._repository);
  final CoachRepository _repository;

  @override
  Future<Result<CoachMessage>> call(ChooseCoachStyleParams params) =>
      _repository.chooseStyle(params.agentId, params.style);
}
