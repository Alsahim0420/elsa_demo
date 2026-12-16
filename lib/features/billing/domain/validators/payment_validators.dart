/// Errores de los campos de pago y códigos.
enum PaymentFieldError {
  required,

  /// Nequi: diez dígitos que empiezan por 3.
  invalidPhone,

  /// Número de tarjeta que no es válido.
  invalidCard,

  /// Vencimiento que no es MM/AA o ya pasó.
  invalidExpiry,

  /// Código de seguridad de 3 o 4 dígitos.
  invalidCvc,

  /// Código con caracteres que no van.
  invalidCode,

  /// Falta aceptar el reglamento o la autorización.
  mustAccept,
}

/// Validadores de PAG-005, PAG-007, PAG-008 y PAG-012. Puros. La pasarela
/// vuelve a validar: esto solo evita enviar algo que no puede servir.
abstract final class PaymentValidators {
  static String digits(String v) => v.replaceAll(RegExp(r'\D'), '');

  static PaymentFieldError? nequi(String v) {
    final d = digits(v);
    if (d.isEmpty) return PaymentFieldError.required;
    if (d.length != 10 || !d.startsWith('3')) {
      return PaymentFieldError.invalidPhone;
    }
    return null;
  }

  /// 13 a 19 dígitos con dígito de control (Luhn).
  static PaymentFieldError? cardNumber(String v) {
    final d = digits(v);
    if (d.isEmpty) return PaymentFieldError.required;
    if (d.length < 13 || d.length > 19 || !_luhn(d)) {
      return PaymentFieldError.invalidCard;
    }
    return null;
  }

  static bool _luhn(String d) {
    var sum = 0;
    var double = false;
    for (var i = d.length - 1; i >= 0; i--) {
      var n = d.codeUnitAt(i) - 48;
      if (double) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      double = !double;
    }
    return sum % 10 == 0;
  }

  static PaymentFieldError? holder(String v) =>
      v.trim().isEmpty ? PaymentFieldError.required : null;

  /// «MM/AA» de este mes en adelante.
  static PaymentFieldError? expiry(String v, DateTime now) {
    final d = digits(v);
    if (d.isEmpty) return PaymentFieldError.required;
    if (d.length != 4) return PaymentFieldError.invalidExpiry;
    final month = int.parse(d.substring(0, 2));
    final year = 2000 + int.parse(d.substring(2));
    if (month < 1 || month > 12) return PaymentFieldError.invalidExpiry;
    if (year < now.year || (year == now.year && month < now.month)) {
      return PaymentFieldError.invalidExpiry;
    }
    return null;
  }

  static PaymentFieldError? cvc(String v) {
    final d = digits(v);
    if (d.isEmpty) return PaymentFieldError.required;
    if (d.length < 3 || d.length > 4 || d.length != v.trim().length) {
      return PaymentFieldError.invalidCvc;
    }
    return null;
  }

  /// Códigos de descuento y de regalo: letras y números, 3 a 20.
  static String normalizeCode(String v) => v.trim().toUpperCase();

  static PaymentFieldError? code(String v) {
    final c = normalizeCode(v);
    if (c.isEmpty) return PaymentFieldError.required;
    if (!RegExp(r'^[A-Z0-9]{3,20}$').hasMatch(c)) {
      return PaymentFieldError.invalidCode;
    }
    return null;
  }

  static PaymentFieldError? accepted(bool value) =>
      value ? null : PaymentFieldError.mustAccept;
}
