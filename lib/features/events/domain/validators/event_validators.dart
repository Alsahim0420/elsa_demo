import '../entities/event.dart';
import '../services/event_rules.dart';

enum EventFieldError {
  empty,
  tooLong,
  invalidDate,
  invalidTime,
  pastDate,
  invalidNumber,
  tooMany,
  invalidUrl,

  /// «Formato no permitido (usa JPG, PNG o WEBP)» (EVT-005).
  imageFormat,

  /// «La imagen supera 2 MB» (EVT-005).
  imageSize,
}

/// Campos del formulario «Crear evento» (EVT-005 y 004).
enum EventField {
  name,
  date,
  time,
  place,
  distance,
  capacity,
  description,
  rules,
  price,
  discount,
  url,
  sponsors,
}

/// Reglas del formulario de evento. Fecha «DD/MM/AAAA» y hora «HH:MM» en
/// la hora del lugar.
abstract final class EventValidators {
  static final _date = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');
  static final _time = RegExp(r'^(\d{2}):(\d{2})$');
  static final _url = RegExp(
    r'^https?://[^\s/$.?#].[^\s]*$',
    caseSensitive: false,
  );

  static const maxImageBytes = 2 * 1024 * 1024;
  static const imageTypes = {'jpg', 'jpeg', 'png', 'webp'};

  static EventFieldError? name(String v) {
    final t = v.trim();
    if (t.isEmpty) return EventFieldError.empty;
    return t.length > EventRules.maxNameLength ? EventFieldError.tooLong : null;
  }

  static EventFieldError? place(String v) =>
      v.trim().isEmpty ? EventFieldError.empty : null;

  static EventFieldError? description(String v) =>
      v.trim().length > EventRules.maxDescriptionLength
      ? EventFieldError.tooLong
      : null;

  /// Día sin hora.
  static DateTime? parseDate(String v) {
    final m = _date.firstMatch(v.trim());
    if (m == null) return null;
    final (d, mo, y) = (int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    final date = DateTime(y, mo, d);
    return date.year == y && date.month == mo && date.day == d ? date : null;
  }

  /// Horas y minutos.
  static (int, int)? parseTime(String v) {
    final m = _time.firstMatch(v.trim());
    if (m == null) return null;
    final (h, min) = (int.parse(m[1]!), int.parse(m[2]!));
    return h < 24 && min < 60 ? (h, min) : null;
  }

  /// Inicio en UTC a partir de la fecha y la hora del lugar.
  static DateTime? startUtc(String date, String time, int utcOffsetMinutes) {
    final d = parseDate(date);
    final t = parseTime(time);
    if (d == null || t == null) return null;
    return DateTime.utc(
      d.year,
      d.month,
      d.day,
      t.$1,
      t.$2,
    ).subtract(Duration(minutes: utcOffsetMinutes));
  }

  static EventFieldError? date(String v) {
    if (v.trim().isEmpty) return EventFieldError.empty;
    return parseDate(v) == null ? EventFieldError.invalidDate : null;
  }

  static EventFieldError? time(String v) {
    if (v.trim().isEmpty) return EventFieldError.empty;
    return parseTime(v) == null ? EventFieldError.invalidTime : null;
  }

  /// El inicio debe ser futuro (si la fecha y la hora son válidas).
  static EventFieldError? moment(
    String date,
    String time,
    int utcOffsetMinutes,
    DateTime now,
  ) {
    final at = startUtc(date, time, utcOffsetMinutes);
    return at != null && !at.isAfter(now) ? EventFieldError.pastDate : null;
  }

  static double? parseDistance(String v) =>
      double.tryParse(v.trim().replaceAll(',', '.'));

  /// Opcional; si va, entre 0,1 y 1000 km.
  static EventFieldError? distance(String v) {
    if (v.trim().isEmpty) return null;
    final d = parseDistance(v);
    return d == null || d <= 0 || d > 1000
        ? EventFieldError.invalidNumber
        : null;
  }

  static int? parseInt(String v) =>
      int.tryParse(v.trim().replaceAll('.', '').replaceAll(' ', ''));

  /// Vacío = ilimitado; si va, de 1 a 10.000.
  static EventFieldError? capacity(String v) {
    if (v.trim().isEmpty) return null;
    final n = parseInt(v);
    return n == null || n < 1 || n > 10000
        ? EventFieldError.invalidNumber
        : null;
  }

  static EventFieldError? rules(List<String> v) =>
      v.length > EventRules.maxRules ? EventFieldError.tooMany : null;

  /// «Dejar vacío o 0 si el evento es gratis».
  static EventFieldError? price(String v) {
    if (v.trim().isEmpty) return null;
    final n = parseInt(v);
    return n == null || n < 0 ? EventFieldError.invalidNumber : null;
  }

  /// «100 = gratis».
  static EventFieldError? discount(String v) {
    if (v.trim().isEmpty) return null;
    final n = parseInt(v);
    return n == null || n < 0 || n > 100 ? EventFieldError.invalidNumber : null;
  }

  static EventFieldError? url(String v) {
    if (v.trim().isEmpty) return null;
    return _url.hasMatch(v.trim()) ? null : EventFieldError.invalidUrl;
  }

  static EventFieldError? sponsors(List<EventSponsor> v) =>
      v.length > EventRules.maxSponsors ? EventFieldError.tooMany : null;

  /// Logo de un patrocinador: extensión y tamaño (EVT-005).
  static EventFieldError? image(String fileName, int bytes) {
    final ext = fileName.split('.').last.toLowerCase();
    if (!imageTypes.contains(ext)) return EventFieldError.imageFormat;
    return bytes > maxImageBytes ? EventFieldError.imageSize : null;
  }

  /// Correo para «Inscribir asistente» (EVT-015).
  static bool isEmail(String v) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
}
