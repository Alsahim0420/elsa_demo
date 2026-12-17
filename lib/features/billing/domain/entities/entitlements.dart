import 'pro_feature.dart';

/// Lo que puede usar la persona ahora (derechos de acceso). Sale de la
/// suscripción que da el servidor y la fecha (`EntitlementRules.of`); los
/// features solo lo consultan.
class Entitlements {
  const Entitlements({required this.pro, required this.nutritionCoach});

  static const freemium = Entitlements(pro: false, nutritionCoach: false);
  static const allPro = Entitlements(pro: true, nutritionCoach: true);

  // Límites de PAG-002.
  static const freeTrainingPlans = 1;
  static const freeCoachMessages = 1;
  static const proCoachMessages = 15;
  static const freeClubs = 5;
  static const freeRaces = 1;
  static const freeEvents = 1;
  static const freeFeedbackDelay = Duration(hours: 6);

  /// Pro (pagado, de prueba, de regalo o en periodo de gracia).
  final bool pro;

  /// Coach de nutrición y bienestar abierto (Pro, o Freemium en sus 2
  /// primeros meses).
  final bool nutritionCoach;

  /// ¿Tiene la función? Las que tienen límite siempre están (con su
  /// límite en [limit]).
  bool has(ProFeature feature) => switch (feature) {
    ProFeature.racePlans ||
    ProFeature.instantFeedback ||
    ProFeature.monthlyReport ||
    ProFeature.planAdjustments ||
    ProFeature.sendToDevice ||
    ProFeature.fullRanking ||
    ProFeature.proPricing ||
    ProFeature.clubBenefits => pro,
    ProFeature.nutritionCoach => nutritionCoach,
    ProFeature.trainingPlans ||
    ProFeature.coachMessages ||
    ProFeature.clubs ||
    ProFeature.races ||
    ProFeature.events => true,
  };

  /// Cuántos se permiten; `null` = ilimitado o sin límite.
  int? limit(ProFeature feature) => switch (feature) {
    ProFeature.trainingPlans => pro ? null : freeTrainingPlans,
    ProFeature.coachMessages => pro ? proCoachMessages : freeCoachMessages,
    ProFeature.clubs => pro ? null : freeClubs,
    ProFeature.races => pro ? null : freeRaces,
    ProFeature.events => pro ? null : freeEvents,
    _ => null,
  };

  /// ¿Puede usarla una vez más, si ya usó [used]?
  bool allows(ProFeature feature, {int used = 0}) {
    if (!has(feature)) return false;
    final max = limit(feature);
    return max == null || used < max;
  }

  /// Cuándo llega el feedback de un entreno.
  Duration get feedbackDelay => pro ? Duration.zero : freeFeedbackDelay;

  @override
  bool operator ==(Object other) =>
      other is Entitlements &&
      other.pro == pro &&
      other.nutritionCoach == nutritionCoach;

  @override
  int get hashCode => Object.hash(pro, nutritionCoach);

  @override
  String toString() => 'Entitlements(pro: $pro, nutrition: $nutritionCoach)';
}
