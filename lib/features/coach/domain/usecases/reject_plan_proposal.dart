import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/plan_adjustment.dart';
import '../repositories/coach_repository.dart';
import 'accept_plan_proposal.dart';

/// «Cancelar» una propuesta: el plan no cambia.
class RejectPlanProposal
    extends UseCase<PlanAdjustmentProposal, ProposalParams> {
  const RejectPlanProposal(this._repository);
  final CoachRepository _repository;

  @override
  Future<Result<PlanAdjustmentProposal>> call(ProposalParams params) async {
    await _repository.recordProposal(
      params.agentId,
      params.proposal.id,
      ProposalStatus.rejected,
    );
    return Ok(params.proposal.copyWith(status: ProposalStatus.rejected));
  }
}
