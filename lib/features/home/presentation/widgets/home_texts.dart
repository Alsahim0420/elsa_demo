import '../../../../core/l10n/app_strings.dart';
import '../../domain/entities/home_header.dart';

/// Textos de Inicio que dependen de datos del dominio.
extension HomeTexts on AppStrings {
  String planBadgeLabel(PlanBadge plan) => switch (plan.kind) {
    PlanBadgeKind.free => homePlanFree,
    PlanBadgeKind.trial => homePlanTrial(plan.daysLeft),
    PlanBadgeKind.premium => homePlanPremium,
    PlanBadgeKind.renewing => homePlanRenewing(plan.daysLeft),
  };
}
