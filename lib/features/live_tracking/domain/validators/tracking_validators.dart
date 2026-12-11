/// Errores del formulario de «Compartir mi ubicación».
enum TrackingFieldError {
  /// Celular colombiano: 10 dígitos que empiezan por 3.
  phoneInvalid,

  /// Ni contacto elegido ni otro número.
  noRecipient,
}

abstract final class TrackingValidators {
  static final _phone = RegExp(r'^3\d{9}$');

  /// Deja solo los dígitos («310 555 0142» → «3105550142»).
  static String digits(String phone) => phone.replaceAll(RegExp(r'\D'), '');

  /// «3105550142» → «310 555 0142».
  static String format(String phone) {
    final d = digits(phone);
    if (d.length != 10) return phone.trim();
    return '${d.substring(0, 3)} ${d.substring(3, 6)} ${d.substring(6)}';
  }

  /// El otro número es opcional; si se escribe, debe ser válido. Se
  /// aceptan espacios.
  static TrackingFieldError? otherPhone(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (RegExp(r'[^\d ]').hasMatch(trimmed)) {
      return TrackingFieldError.phoneInvalid;
    }
    return _phone.hasMatch(digits(trimmed))
        ? null
        : TrackingFieldError.phoneInvalid;
  }

  /// Al menos un destinatario: un contacto o un otro número.
  static TrackingFieldError? recipients({
    required int contacts,
    required String otherPhone,
  }) => contacts == 0 && otherPhone.trim().isEmpty
      ? TrackingFieldError.noRecipient
      : null;
}
