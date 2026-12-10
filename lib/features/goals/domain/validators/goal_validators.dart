import '../entities/own_race.dart';

/// Errores de validación de objetivos y carreras (presentación los traduce
/// a textos).
enum GoalError {
  required,
  datePast,
  distanceRange,
  timeInvalid,
  elevationRange,
  weightRange,
  dayRequired,
}

/// Reglas puras de los formularios de objetivos, carreras y sesiones.
abstract final class GoalValidators {
  // Rangos propuestos (no están en Penpot).
  static const minDistanceKm = 1.0;
  static const maxDistanceKm = 1000.0;
  static const maxElevationM = 10000;
  static const minWeightKg = 30.0;
  static const maxWeightKg = 250.0;

  /// Peso con que parte el selector si la persona aún no lo dio.
  static const defaultWeightKg = 70.0;

  /// Años hacia adelante que se pueden elegir para una carrera.
  static const maxYearsAhead = 3;

  static final _time = RegExp(r'^(\d{1,2}):(\d{2})$');

  static GoalError? text(String value) =>
      value.trim().isEmpty ? GoalError.required : null;

  /// La fecha de una carrera no puede haber pasado.
  static GoalError? raceDate(DateTime? date, {required DateTime today}) {
    if (date == null) return GoalError.required;
    final d = DateTime(date.year, date.month, date.day);
    final t = DateTime(today.year, today.month, today.day);
    return d.isBefore(t) ? GoalError.datePast : null;
  }

  /// Acepta coma o punto decimal («42,2»).
  static double? parseDistance(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  /// Distancia para un campo: «42,2», «120».
  static String formatDistance(double km) => km == km.roundToDouble()
      ? km.toStringAsFixed(0)
      : km.toStringAsFixed(1).replaceAll('.', ',');

  static GoalError? distance(String text) {
    if (text.trim().isEmpty) return GoalError.required;
    final d = parseDistance(text);
    if (d == null || d < minDistanceKm || d > maxDistanceKm) {
      return GoalError.distanceRange;
    }
    return null;
  }

  /// Metros enteros; acepta el punto de miles («2.100»).
  static int? parseElevation(String text) =>
      int.tryParse(text.trim().replaceAll('.', ''));

  static GoalError? elevation(String text) {
    if (text.trim().isEmpty) return GoalError.required;
    final e = parseElevation(text);
    if (e == null || e < 0 || e > maxElevationM) {
      return GoalError.elevationRange;
    }
    return null;
  }

  /// «HH:MM» (24 h) → hora, o `null` si no es una hora real.
  static RaceStartTime? parseTime(String text) {
    final m = _time.firstMatch(text.trim());
    if (m == null) return null;
    final h = int.parse(m[1]!), min = int.parse(m[2]!);
    if (h > 23 || min > 59) return null;
    return RaceStartTime(h, min);
  }

  static GoalError? startTime(String text) {
    if (text.trim().isEmpty) return GoalError.required;
    return parseTime(text) == null ? GoalError.timeInvalid : null;
  }

  static GoalError? weight(double? kg) {
    if (kg == null) return GoalError.required;
    return kg < minWeightKg || kg > maxWeightKg ? GoalError.weightRange : null;
  }

  /// El nuevo día de una sesión: obligatorio.
  static GoalError? day(DateTime? day) =>
      day == null ? GoalError.dayRequired : null;

  /// Sin tildes y en minúsculas, para buscar y comparar nombres.
  static String normalize(String text) {
    const from = 'áéíóúüñÁÉÍÓÚÜÑ';
    const to = 'aeiouunaeiouun';
    final b = StringBuffer();
    for (final ch in text.trim().toLowerCase().split('')) {
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch);
    }
    return b.toString().replaceAll(RegExp(r'\s+'), ' ');
  }
}
