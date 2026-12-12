import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/domain/usecases/adjust_session.dart';
import '../../../goals/domain/usecases/skip_session.dart';
import '../entities/coach_failure.dart';
import '../entities/plan_adjustment.dart';
import '../repositories/coach_repository.dart';

class ProposalParams {
  const ProposalParams(this.agentId, this.proposal);
  final String agentId;
  final PlanAdjustmentProposal proposal;
}

/// «Confirmar» una propuesta (COA-006): cambia el plan con el dominio de
/// objetivos. Hoy, Semana e Inicio se enteran por `sessionChanges`.
class AcceptPlanProposal
    extends UseCase<PlanAdjustmentProposal, ProposalParams> {
  const AcceptPlanProposal(this._repository, this._adjust, this._skip);
  final CoachRepository _repository;
  final AdjustSession _adjust;
  final SkipSession _skip;

  @override
  Future<Result<PlanAdjustmentProposal>> call(ProposalParams params) async {
    final p = params.proposal;
    final applied = switch (p.kind) {
      PlanAdjustmentKind.soften => await _adjust(
        AdjustSessionParams(
          p.sessionId,
          SessionAdjustment(tss: p.proposedTss, minutes: p.proposedMinutes),
        ),
      ),
      PlanAdjustmentKind.move => await _adjust(
        AdjustSessionParams(p.sessionId, SessionAdjustment(date: p.newDate)),
      ),
      PlanAdjustmentKind.rest => await _skip(p.sessionId),
    };
    if (applied is Err) {
      return const Err(CoachFailure(CoachFailureType.applyFailed));
    }
    // El plan ya cambió: si no se pudo guardar en el chat, no se deshace.
    await _repository.recordProposal(
      params.agentId,
      p.id,
      ProposalStatus.applied,
    );
    return Ok(p.copyWith(status: ProposalStatus.applied));
  }
}
