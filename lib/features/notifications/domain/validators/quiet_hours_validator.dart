import '../../../profile/domain/entities/profile.dart';

enum QuietHoursError {
  /// No es una hora «HH:MM» válida.
  invalidTime,

  /// Empieza y termina a la misma hora.
  sameTime,
}

/// Horario de silencio escrito como «HH:MM» (propuesto).
abstract final class QuietHoursValidator {
  /// «22:30» → 1350. `null` si no es una hora válida.
  static int? parse(String text) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text.trim());
    if (m == null) return null;
    final h = int.parse(m.group(1)!);
    final min = int.parse(m.group(2)!);
    if (h > 23 || min > 59) return null;
    return h * 60 + min;
  }

  /// 1350 → «22:30».
  static String format(int minutes) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(minutes ~/ 60)}:${two(minutes % 60)}';
  }

  static QuietHoursError? time(String text) =>
      parse(text) == null ? QuietHoursError.invalidTime : null;

  /// Solo se valida si está activo.
  static QuietHoursError? validate(QuietHours q) {
    if (!q.enabled) return null;
    bool bad(int v) => v < 0 || v >= 24 * 60;
    if (bad(q.start) || bad(q.end)) return QuietHoursError.invalidTime;
    if (q.start == q.end) return QuietHoursError.sameTime;
    return null;
  }
}
