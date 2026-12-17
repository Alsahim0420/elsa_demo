import '../entities/club_store.dart';

/// Errores de los formularios del Club ELSA.
enum ClubFieldError {
  sizeRequired,
  reasonRequired,
  detailRequired,
  detailTooLong,
}

/// Reglas puras de validación (sin Flutter).
abstract final class ClubElsaValidators {
  static const maxDetail = 280;

  /// Si el producto tiene tallas, hay que elegir una.
  static ClubFieldError? size(Product p, String? size) =>
      p.sizes.isNotEmpty && (size == null || !p.sizes.contains(size))
      ? ClubFieldError.sizeRequired
      : null;

  static ClubFieldError? reason(ReturnReason? r) =>
      r == null ? ClubFieldError.reasonRequired : null;

  /// «Otro motivo» pide contarlo (propuesto).
  static ClubFieldError? detail(ReturnReason? r, String text) {
    final t = text.trim();
    if (t.length > maxDetail) return ClubFieldError.detailTooLong;
    if (r == ReturnReason.other && t.isEmpty) {
      return ClubFieldError.detailRequired;
    }
    return null;
  }
}
