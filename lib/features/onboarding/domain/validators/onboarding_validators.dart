import '../entities/training.dart';

/// Errores de validación del onboarding (presentación los traduce a textos).
enum OnboardingError {
  required,
  dateInvalid,
  tooYoung,
  weightRange,
  heightRange,
  goalRequired,
  daysRequired,
}

/// Reglas puras de los formularios del onboarding.
abstract final class OnboardingValidators {
  /// «Debes tener al menos 16 años para usar ELSA.»
  static const minAge = 16;

  // Rangos propuestos (no están en Penpot).
  static const minWeightKg = 30.0;
  static const maxWeightKg = 250.0;
  static const minHeightCm = 120;
  static const maxHeightCm = 230;

  /// Dónde empiezan los selectores de peso y estatura si aún no hay dato.
  static const defaultWeightKg = 70.0;
  static const defaultHeightCm = 170;

  static final _date = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');

  /// DD/MM/AAAA → fecha, o `null` si no es una fecha real.
  static DateTime? parseDate(String text) {
    final m = _date.firstMatch(text.trim());
    if (m == null) return null;
    final d = int.parse(m[1]!), mo = int.parse(m[2]!), y = int.parse(m[3]!);
    final date = DateTime(y, mo, d);
    if (date.year != y || date.month != mo || date.day != d) return null;
    return date;
  }

  static int ageOn(DateTime birth, DateTime now) {
    var age = now.year - birth.year;
    if (now.month < birth.month ||
        (now.month == birth.month && now.day < birth.day)) {
      age--;
    }
    return age;
  }

  static OnboardingError? birthDate(String text, {required DateTime now}) {
    if (text.trim().isEmpty) return OnboardingError.required;
    final date = parseDate(text);
    if (date == null || date.isAfter(now)) return OnboardingError.dateInvalid;
    if (ageOn(date, now) < minAge) return OnboardingError.tooYoung;
    return null;
  }

  /// Acepta coma o punto decimal («68,5»).
  static double? parseWeight(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  static OnboardingError? weight(String text) {
    if (text.trim().isEmpty) return OnboardingError.required;
    final w = parseWeight(text);
    if (w == null || w < minWeightKg || w > maxWeightKg) {
      return OnboardingError.weightRange;
    }
    return null;
  }

  static int? parseHeight(String text) => int.tryParse(text.trim());

  static OnboardingError? height(String text) {
    if (text.trim().isEmpty) return OnboardingError.required;
    final h = parseHeight(text);
    if (h == null || h < minHeightCm || h > maxHeightCm) {
      return OnboardingError.heightRange;
    }
    return null;
  }

  /// Una opción obligatoria (sexo, nivel).
  static OnboardingError? choice(Object? value) =>
      value == null ? OnboardingError.required : null;

  static OnboardingError? goal(TrainingDraft draft) =>
      draft.intent == null || draft.goalId == null
      ? OnboardingError.goalRequired
      : null;

  static OnboardingError? days(Set<Weekday> days) =>
      days.isEmpty ? OnboardingError.daysRequired : null;
}
