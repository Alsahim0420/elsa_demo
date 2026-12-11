import '../entities/training_zones.dart';
import '../services/units.dart';

/// Errores de validación del perfil (presentación los traduce a textos).
enum ProfileError {
  required,
  nameTooShort,
  phoneInvalid,
  dateInvalid,
  tooYoung,
  tooOld,
  weightRange,
  heightRange,
  documentInvalid,

  /// Contacto de emergencia a medias (nombre sin teléfono o al revés).
  contactIncomplete,

  /// «El máximo por día es de 24 horas.»
  hoursMax,
  hoursInvalid,
  thresholdRange,

  /// Una zona termina antes de empezar.
  zoneOrder,

  /// Hay un hueco entre dos zonas.
  zoneGap,

  /// Dos zonas se solapan.
  zoneOverlap,

  /// La primera debe empezar sin límite y la última terminar sin límite.
  zoneEnds,
}

/// Reglas puras de los formularios del perfil.
abstract final class ProfileValidators {
  /// Los mismos rangos que el onboarding.
  static const minAge = 16;
  static const maxAge = 100;
  static const minWeightKg = 30.0;
  static const maxWeightKg = 250.0;
  static const minHeightCm = 120;
  static const maxHeightCm = 230;
  static const maxDayHours = 24.0;

  /// Umbral de referencia: FTP en W o umbral de FC en lpm (propuestos).
  static const thresholdRange = {
    ZoneMetric.power: (50, 600),
    ZoneMetric.heartRate: (100, 220),
  };

  static ProfileError? required(String text) =>
      text.trim().isEmpty ? ProfileError.required : null;

  static ProfileError? fullName(String text) {
    final t = text.trim();
    if (t.isEmpty) return ProfileError.required;
    return t.length < 3 ? ProfileError.nameTooShort : null;
  }

  static String digits(String text) => text.replaceAll(RegExp(r'\D'), '');

  /// Celular de Colombia: 10 dígitos que empiezan por 3, con o sin +57.
  static ProfileError? phone(String text, {bool optional = false}) {
    final t = text.trim();
    if (t.isEmpty) return optional ? null : ProfileError.required;
    if (RegExp(r'[^\d +]').hasMatch(t)) return ProfileError.phoneInvalid;
    var d = digits(t);
    if (t.startsWith('+')) {
      if (!d.startsWith('57')) return ProfileError.phoneInvalid;
      d = d.substring(2);
    }
    return RegExp(r'^3\d{9}$').hasMatch(d) ? null : ProfileError.phoneInvalid;
  }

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

  static ProfileError? birthDate(DateTime? date, {required DateTime now}) {
    if (date == null) return ProfileError.required;
    if (date.isAfter(now)) return ProfileError.dateInvalid;
    final age = ageOn(date, now);
    if (age < minAge) return ProfileError.tooYoung;
    if (age > maxAge) return ProfileError.tooOld;
    return null;
  }

  /// Opcional; si se escribe, de 5 a 12 dígitos (con puntos o espacios).
  static ProfileError? document(String text) {
    final t = text.trim();
    if (t.isEmpty) return null;
    if (RegExp(r'[^\d. ]').hasMatch(t)) return ProfileError.documentInvalid;
    final n = digits(t).length;
    return n < 5 || n > 12 ? ProfileError.documentInvalid : null;
  }

  /// Contacto de emergencia: opcional, pero completo si se empieza.
  static ProfileError? contactName(String name, String phone) =>
      name.trim().isEmpty && phone.trim().isNotEmpty
      ? ProfileError.contactIncomplete
      : null;

  static ProfileError? contactPhone(String name, String phone) {
    if (phone.trim().isEmpty) {
      return name.trim().isEmpty ? null : ProfileError.contactIncomplete;
    }
    return ProfileValidators.phone(phone);
  }

  static ProfileError? weight(String text, {bool optional = false}) {
    if (text.trim().isEmpty) return optional ? null : ProfileError.required;
    final w = Units.parseDecimal(text);
    if (w == null || w < minWeightKg || w > maxWeightKg) {
      return ProfileError.weightRange;
    }
    return null;
  }

  static ProfileError? height(String text) {
    if (text.trim().isEmpty) return ProfileError.required;
    final h = int.tryParse(text.trim());
    if (h == null || h < minHeightCm || h > maxHeightCm) {
      return ProfileError.heightRange;
    }
    return null;
  }

  /// Horas máximas de un día: opcional, más de 0 y hasta 24.
  static ProfileError? dayHours(String text) {
    if (text.trim().isEmpty) return null;
    final h = Units.parseDecimal(text);
    if (h == null || h <= 0) return ProfileError.hoursInvalid;
    return h > maxDayHours ? ProfileError.hoursMax : null;
  }

  static ProfileError? threshold(String text, ZoneMetric metric) {
    if (text.trim().isEmpty) return ProfileError.required;
    final v = int.tryParse(text.trim());
    final (min, max) = thresholdRange[metric]!;
    return v == null || v < min || v > max ? ProfileError.thresholdRange : null;
  }

  /// Zonas en orden, contiguas y sin solaparse: la primera sin comienzo, la
  /// última sin final y cada una empieza justo después de la anterior.
  /// Devuelve el error y el índice de la zona que falla.
  static (ProfileError, int)? zones(List<ZoneRange> zones) {
    if (zones.isEmpty) return (ProfileError.zoneEnds, 0);
    if (zones.first.from != null) return (ProfileError.zoneEnds, 0);
    if (zones.last.to != null) return (ProfileError.zoneEnds, zones.length - 1);
    for (var i = 0; i < zones.length; i++) {
      final z = zones[i];
      final isLast = i == zones.length - 1;
      if (!isLast && z.to == null) return (ProfileError.zoneEnds, i);
      if (i > 0 && z.from == null) return (ProfileError.zoneEnds, i);
      if (z.from != null && z.to != null && z.to! < z.from!) {
        return (ProfileError.zoneOrder, i);
      }
      if (i > 0) {
        final prevEnd = zones[i - 1].to!;
        if (z.from! <= prevEnd) return (ProfileError.zoneOverlap, i);
        if (z.from! > prevEnd + 1) return (ProfileError.zoneGap, i);
      }
    }
    return null;
  }
}
