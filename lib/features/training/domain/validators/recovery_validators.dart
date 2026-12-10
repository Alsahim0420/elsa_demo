/// Error de un campo de «Completa tus métricas».
enum RecoveryError { required, sleepRange, restingHrRange, hrvRange }

/// Reglas de las métricas de recuperación ingresadas a mano.
abstract final class RecoveryValidators {
  static const minSleep = 0.0, maxSleep = 24.0;
  static const minRestingHr = 25, maxRestingHr = 120;
  static const minHrv = 5, maxHrv = 250;

  /// Horas con coma o punto («7,5»); `null` si no es un número.
  static double? parseHours(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  static int? parseInt(String text) => int.tryParse(text.trim());

  static RecoveryError? sleep(String text) {
    if (text.trim().isEmpty) return RecoveryError.required;
    final v = parseHours(text);
    return v == null || v <= minSleep || v > maxSleep
        ? RecoveryError.sleepRange
        : null;
  }

  static RecoveryError? restingHr(String text) {
    if (text.trim().isEmpty) return RecoveryError.required;
    final v = parseInt(text);
    return v == null || v < minRestingHr || v > maxRestingHr
        ? RecoveryError.restingHrRange
        : null;
  }

  static RecoveryError? hrv(String text) {
    if (text.trim().isEmpty) return RecoveryError.required;
    final v = parseInt(text);
    return v == null || v < minHrv || v > maxHrv
        ? RecoveryError.hrvRange
        : null;
  }
}
