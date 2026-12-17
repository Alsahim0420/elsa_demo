/// Funciones que dependen del plan (PAG-002 · Comparación Freemium y Pro).
/// Lo que tiene cada una lo dice `Entitlements`.
enum ProFeature {
  /// Planes de entreno: Freemium uno a la vez; Pro ilimitados.
  trainingPlans,

  /// Planes de carrera (con hidratación y nutrición): Freemium no incluye.
  racePlans,

  /// Feedback de tus entrenos: Freemium a las 6 horas; Pro inmediato.
  instantFeedback,

  /// Coach de entreno: Freemium 1 mensaje al día; Pro 15.
  coachMessages,

  /// Informe mensual de tu progreso: solo Pro.
  monthlyReport,

  /// Coach de nutrición y bienestar: Freemium los 2 primeros meses desde el
  /// registro; Pro siempre.
  nutritionCoach,

  /// Clubes: Freemium hasta 5 (contando solicitudes); Pro ilimitados.
  clubs,

  /// Carreras: Freemium una a la vez; Pro ilimitadas.
  races,

  /// Eventos propios: Freemium uno activo a la vez; Pro ilimitados.
  events,

  /// Mover sesiones y que el plan se reajuste (objetivos y Entreno; «Con
  /// Pro tu plan se reajusta», PAG-013).
  planAdjustments,

  /// Enviar sesiones y rutas al dispositivo (ACT-005).
  sendToDevice,

  /// Ranking completo de un reto (RET-009; Freemium ve los 10 primeros).
  fullRanking,

  /// Precio Pro en los eventos con descuento (EVT-008).
  proPricing,

  /// Beneficios de nivel del Club ELSA (CLB-019): descuento de nivel, salida
  /// gratis, bono de carrera y chats por nivel. Freemium ve su nivel, pero
  /// los beneficios son solo para Pro.
  clubBenefits,
}
