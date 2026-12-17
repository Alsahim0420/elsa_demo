import '../../../../core/l10n/app_strings.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/pro_feature.dart';
import '../../domain/entities/pro_plan.dart';
import '../../domain/services/subscription_rules.dart';
import '../../domain/validators/payment_validators.dart';

/// Textos de Pagos que dependen de datos del dominio.
extension BillingTexts on AppStrings {
  String planName(PlanPeriod p) => switch (p) {
    PlanPeriod.monthly => planMonthly,
    PlanPeriod.quarterly => planQuarterly,
    PlanPeriod.semiannual => planSemiannual,
    PlanPeriod.annual => planAnnual,
  };

  /// «mensual», «anual»… dentro de una frase.
  String planLower(PlanPeriod p) => planName(p).toLowerCase();

  String planUnit(PlanPeriod p) => switch (p) {
    PlanPeriod.monthly => unitMonth,
    PlanPeriod.quarterly => unitQuarter,
    PlanPeriod.semiannual => unitSemester,
    PlanPeriod.annual => unitYear,
  };

  String planDetail(ProPlan p) =>
      p.perMonth == null ? planEvery(p.days) : planPerMonth(p.perMonth!);

  String chipLabel(PlanChip chip) => switch (chip.kind) {
    PlanChipKind.wantPro => wantPro,
    PlanChipKind.trial => proChipTrial(chip.days),
    PlanChipKind.pro => proChipPro,
    PlanChipKind.ending => proChipEnding(chip.days),
    PlanChipKind.renewing => proChipRenewing(chip.days),
  };

  String rowTitle(ProFeature f) => switch (f) {
    ProFeature.trainingPlans => proRowTitleTrainingPlans,
    ProFeature.racePlans => proRowTitleRacePlans,
    ProFeature.instantFeedback => proRowTitleInstantFeedback,
    ProFeature.coachMessages => proRowTitleCoachMessages,
    ProFeature.monthlyReport => proRowTitleMonthlyReport,
    ProFeature.nutritionCoach => proRowTitleNutritionCoach,
    ProFeature.clubs => proRowTitleClubs,
    ProFeature.races => proRowTitleRaces,
    ProFeature.events => proRowTitleEvents,
    ProFeature.planAdjustments => proRowTitlePlanAdjustments,
    ProFeature.sendToDevice => proRowTitleSendToDevice,
    ProFeature.fullRanking => proRowTitleFullRanking,
    ProFeature.proPricing => proRowTitleProPricing,
    ProFeature.clubBenefits => proRowTitleClubBenefits,
  };

  String rowFree(ProFeature f) => switch (f) {
    ProFeature.trainingPlans => proRowFreeTrainingPlans,
    ProFeature.racePlans => proRowFreeRacePlans,
    ProFeature.instantFeedback => proRowFreeInstantFeedback,
    ProFeature.coachMessages => proRowFreeCoachMessages,
    ProFeature.monthlyReport => proRowFreeMonthlyReport,
    ProFeature.nutritionCoach => proRowFreeNutritionCoach,
    ProFeature.clubs => proRowFreeClubs,
    ProFeature.races => proRowFreeRaces,
    ProFeature.events => proRowFreeEvents,
    ProFeature.planAdjustments => proRowFreePlanAdjustments,
    ProFeature.sendToDevice => proRowFreeSendToDevice,
    ProFeature.fullRanking => proRowFreeFullRanking,
    ProFeature.proPricing => proRowFreeProPricing,
    ProFeature.clubBenefits => proRowFreeClubBenefits,
  };

  String rowPro(ProFeature f) => switch (f) {
    ProFeature.trainingPlans => proRowProTrainingPlans,
    ProFeature.racePlans => proRowProRacePlans,
    ProFeature.instantFeedback => proRowProInstantFeedback,
    ProFeature.coachMessages => proRowProCoachMessages,
    ProFeature.monthlyReport => proRowProMonthlyReport,
    ProFeature.nutritionCoach => proRowProNutritionCoach,
    ProFeature.clubs => proRowProClubs,
    ProFeature.races => proRowProRaces,
    ProFeature.events => proRowProEvents,
    ProFeature.planAdjustments => proRowProPlanAdjustments,
    ProFeature.sendToDevice => proRowProSendToDevice,
    ProFeature.fullRanking => proRowProFullRanking,
    ProFeature.proPricing => proRowProProPricing,
    ProFeature.clubBenefits => proRowProClubBenefits,
  };

  String wallTitle(ProFeature f) => switch (f) {
    ProFeature.trainingPlans => proWallTitleTrainingPlans,
    ProFeature.racePlans => proWallTitleRacePlans,
    ProFeature.instantFeedback => proWallTitleInstantFeedback,
    ProFeature.coachMessages => proWallTitleCoachMessages,
    ProFeature.monthlyReport => proWallTitleMonthlyReport,
    ProFeature.nutritionCoach => proWallTitleNutritionCoach,
    ProFeature.clubs => proWallTitleClubs,
    ProFeature.races => proWallTitleRaces,
    ProFeature.events => proWallTitleEvents,
    ProFeature.planAdjustments => proWallTitlePlanAdjustments,
    ProFeature.sendToDevice => proWallTitleSendToDevice,
    ProFeature.fullRanking => proWallTitleFullRanking,
    ProFeature.proPricing => proWallTitleProPricing,
    ProFeature.clubBenefits => proWallTitleClubBenefits,
  };

  String wallMessage(ProFeature f) => switch (f) {
    ProFeature.trainingPlans => proWallMessageTrainingPlans,
    ProFeature.racePlans => proWallMessageRacePlans,
    ProFeature.instantFeedback => proWallMessageInstantFeedback,
    ProFeature.coachMessages => proWallMessageCoachMessages,
    ProFeature.monthlyReport => proWallMessageMonthlyReport,
    ProFeature.nutritionCoach => proWallMessageNutritionCoach,
    ProFeature.clubs => proWallMessageClubs,
    ProFeature.races => proWallMessageRaces,
    ProFeature.events => proWallMessageEvents,
    ProFeature.planAdjustments => proWallMessagePlanAdjustments,
    ProFeature.sendToDevice => proWallMessageSendToDevice,
    ProFeature.fullRanking => proWallMessageFullRanking,
    ProFeature.proPricing => proWallMessageProPricing,
    ProFeature.clubBenefits => proWallMessageClubBenefits,
  };

  String? fieldError(PaymentFieldError? e) => switch (e) {
    null => null,
    PaymentFieldError.required => proRequired,
    PaymentFieldError.invalidPhone => proNequiInvalid,
    PaymentFieldError.invalidCard => proCardInvalid,
    PaymentFieldError.invalidExpiry => proCardExpiryInvalid,
    PaymentFieldError.invalidCvc => proCardCvcInvalid,
    PaymentFieldError.invalidCode => proCodeInvalid,
    PaymentFieldError.mustAccept => proRequired,
  };

  String methodLabel(PaymentMethod? m) => m?.label ?? proNoMethod;
}
