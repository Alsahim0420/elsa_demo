import 'plan_adjustment.dart';

/// Tarjeta enriquecida dentro de una respuesta del coach.
sealed class CoachCard {
  const CoachCard();
}

/// Propuesta de ajuste del plan (COA-006).
final class CoachProposalCard extends CoachCard {
  const CoachProposalCard(this.proposal);
  final PlanAdjustmentProposal proposal;
}

/// Resumen de una sesión (propuesto: no está en Penpot).
final class CoachSessionSummaryCard extends CoachCard {
  const CoachSessionSummaryCard({
    required this.title,
    required this.minutes,
    required this.tss,
    this.zone,
  });

  final String title;
  final int minutes;
  final int tss;
  final int? zone;
}

/// Una métrica («FTP» · «250 W»).
class CoachMetric {
  const CoachMetric(this.label, this.value);
  final String label;
  final String value;
}

/// Métricas (propuesto: parte de las filas ocultas de COA-006).
final class CoachMetricsCard extends CoachCard {
  const CoachMetricsCard({required this.title, required this.metrics});
  final String title;
  final List<CoachMetric> metrics;
}

/// La función pedida es solo Premium: abre «Recetas a tu medida» (COA-010).
final class CoachPremiumRequiredCard extends CoachCard {
  const CoachPremiumRequiredCard();
}
