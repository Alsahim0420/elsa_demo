import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/coach_agent.dart';
import '../../domain/entities/coach_card.dart';
import '../../domain/entities/plan_adjustment.dart';
import '../bloc/coach_chat/coach_chat_bloc.dart';

/// Textos del coach que dependen de entidades del dominio.
extension CoachTexts on AppStrings {
  String coachRole(CoachAgentRole role) => switch (role) {
    CoachAgentRole.coach => coachRoleCoach,
    CoachAgentRole.nutritionist => coachRoleNutritionist,
    CoachAgentRole.wellbeing => coachRoleWellbeing,
  };

  /// Opciones de COA-005, en el orden de [CoachStyle.values].
  List<ElsaChatOption> get coachStyleOptions => [
    ElsaChatOption(title: coachStyleMotivator, body: coachStyleMotivatorBody),
    ElsaChatOption(title: coachStyleTechnical, body: coachStyleTechnicalBody),
    ElsaChatOption(title: coachStyleFriendly, body: coachStyleFriendlyBody),
    ElsaChatOption(title: coachStyleStrict, body: coachStyleStrictBody),
  ];

  String coachProposalTitle(PlanAdjustmentKind kind) => switch (kind) {
    PlanAdjustmentKind.soften => coachProposalSoften,
    PlanAdjustmentKind.move => coachProposalMove,
    PlanAdjustmentKind.rest => coachProposalRest,
  };

  List<ElsaDataRow> coachProposalRows(PlanAdjustmentProposal p) => [
    ElsaDataRow(coachPlannedLoad, coachTss(p.plannedTss)),
    if (p.kind == PlanAdjustmentKind.move && p.newDate != null)
      ElsaDataRow(coachNewDay, weekdayDayMonth(p.newDate!))
    else
      ElsaDataRow(coachProposedLoad, coachTss(p.proposedTss)),
    if (p.proposedMinutes != null)
      ElsaDataRow(coachProposedDuration, durationShort(p.proposedMinutes!)),
  ];

  List<ElsaDataRow> coachSummaryRows(CoachSessionSummaryCard c) => [
    ElsaDataRow(coachDuration, durationShort(c.minutes)),
    if (c.zone != null) ElsaDataRow(coachZone, coachZoneValue(c.zone!)),
    ElsaDataRow(coachLoad, coachTss(c.tss)),
  ];

  String? coachNotice(CoachNotice n) => switch (n) {
    CoachNotice.none => null,
    CoachNotice.softened => coachSoftened,
    CoachNotice.moved => coachMoved,
    CoachNotice.rested => coachRested,
    CoachNotice.historyCleared => coachHistoryDeleted,
    CoachNotice.premiumStarted => coachPremiumStarted,
  };
}

ElsaProposalState proposalState(ProposalStatus s) => switch (s) {
  ProposalStatus.pending => ElsaProposalState.pending,
  ProposalStatus.applying => ElsaProposalState.applying,
  ProposalStatus.applied => ElsaProposalState.applied,
  ProposalStatus.rejected => ElsaProposalState.rejected,
  ProposalStatus.failed => ElsaProposalState.failed,
};
