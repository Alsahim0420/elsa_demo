/// Tipo de ajuste que propone el coach.
enum PlanAdjustmentKind {
  /// Bajar carga y duración («Suavizar», COA-006).
  soften,

  /// Mover la sesión a otro día.
  move,

  /// Descansar: la sesión queda omitida.
  rest,
}

enum ProposalStatus { pending, applying, applied, rejected, failed }

/// Propuesta de ajuste del plan. Nunca se aplica sola: solo cambia el plan
/// si la persona la confirma.
class PlanAdjustmentProposal {
  const PlanAdjustmentProposal({
    required this.id,
    required this.kind,
    required this.sessionId,
    required this.plannedTss,
    required this.proposedTss,
    required this.explanation,
    this.proposedMinutes,
    this.newDate,
    this.status = ProposalStatus.pending,
  });

  final String id;
  final PlanAdjustmentKind kind;
  final String sessionId;
  final int plannedTss;
  final int proposedTss;

  /// Duración nueva (solo [PlanAdjustmentKind.soften]).
  final int? proposedMinutes;

  /// Día nuevo (solo [PlanAdjustmentKind.move]).
  final DateTime? newDate;

  /// Lo escribe el coach: contenido, no texto de la app.
  final String explanation;
  final ProposalStatus status;

  bool get isOpen =>
      status == ProposalStatus.pending || status == ProposalStatus.failed;

  PlanAdjustmentProposal copyWith({ProposalStatus? status}) =>
      PlanAdjustmentProposal(
        id: id,
        kind: kind,
        sessionId: sessionId,
        plannedTss: plannedTss,
        proposedTss: proposedTss,
        explanation: explanation,
        proposedMinutes: proposedMinutes,
        newDate: newDate,
        status: status ?? this.status,
      );
}
