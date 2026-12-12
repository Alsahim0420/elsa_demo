enum ClubFieldError {
  empty,
  tooShort,
  tooLong,
  invalidDate,
  pastDate,
  endBeforeStart,
  invalidNumber,
  mediaMissing,
}

/// Reglas de los formularios de clubes (los límites son propuestos).
abstract final class ClubValidators {
  static const minName = 3;
  static const maxName = 60;
  static const maxDescription = 300;
  static const maxPlace = 80;

  /// Destacados y mensajes del chat.
  static const maxText = 500;
  static const maxGoal = 9999999;

  static ClubFieldError? _text(
    String value, {
    required int max,
    int min = 1,
    bool optional = false,
  }) {
    final n = value.trim().length;
    if (n == 0) return optional ? null : ClubFieldError.empty;
    if (n < min) return ClubFieldError.tooShort;
    return n > max ? ClubFieldError.tooLong : null;
  }

  static ClubFieldError? name(String v) => _text(v, min: minName, max: maxName);
  static ClubFieldError? description(String v, {bool optional = false}) =>
      _text(v, max: maxDescription, optional: optional);
  static ClubFieldError? place(String v) => _text(v, max: maxPlace);
  static ClubFieldError? text(String v) => _text(v, max: maxText);

  static DateTime? _date(RegExpMatch m, int i, [int h = 0, int min = 0]) {
    final day = int.parse(m[i]!);
    final month = int.parse(m[i + 1]!);
    final d = DateTime(int.parse(m[i + 2]!), month, day, h, min);
    // DateTime acepta el 31 de febrero y lo corre: aquí no vale.
    return d.day == day && d.month == month && h < 24 && min < 60 ? d : null;
  }

  static final _moment = RegExp(r'^(\d{2})/(\d{2})/(\d{4}), (\d{2}):(\d{2})$');
  static final _range = RegExp(
    r'^(\d{2})/(\d{2})/(\d{4}) a (\d{2})/(\d{2})/(\d{4})$',
  );

  /// «DD/MM/AAAA, HH:MM» (CLUB-030).
  static DateTime? parseMoment(String v) {
    final m = _moment.firstMatch(v.trim());
    return m == null ? null : _date(m, 1, int.parse(m[4]!), int.parse(m[5]!));
  }

  /// «DD/MM/AAAA a DD/MM/AAAA» (CLUB-031).
  static (DateTime, DateTime)? parseRange(String v) {
    final m = _range.firstMatch(v.trim());
    if (m == null) return null;
    final (a, b) = (_date(m, 1), _date(m, 4));
    return a == null || b == null ? null : (a, b);
  }

  static ClubFieldError? moment(String v, DateTime now) {
    if (v.trim().isEmpty) return ClubFieldError.empty;
    final d = parseMoment(v);
    if (d == null) return ClubFieldError.invalidDate;
    return d.isAfter(now) ? null : ClubFieldError.pastDate;
  }

  static ClubFieldError? range(String v, DateTime now) {
    if (v.trim().isEmpty) return ClubFieldError.empty;
    final r = parseRange(v);
    if (r == null) return ClubFieldError.invalidDate;
    if (r.$2.isBefore(r.$1)) return ClubFieldError.endBeforeStart;
    return r.$2.isBefore(DateTime(now.year, now.month, now.day))
        ? ClubFieldError.pastDate
        : null;
  }

  /// Solo los dígitos: «5.000 km» → 5000.
  static int? parseGoal(String v) =>
      int.tryParse(v.replaceAll(RegExp(r'\D'), ''));

  static ClubFieldError? goal(String v) {
    if (v.trim().isEmpty) return ClubFieldError.empty;
    final n = parseGoal(v);
    return n == null || n <= 0 || n > maxGoal
        ? ClubFieldError.invalidNumber
        : null;
  }
}
