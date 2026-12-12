enum CoachMessageError { empty, tooLong }

/// Reglas del mensaje que escribe la persona.
abstract final class CoachValidators {
  static const maxLength = 1000;

  /// `null` si el mensaje se puede enviar.
  static CoachMessageError? message(String text) {
    final t = text.trim();
    if (t.isEmpty) return CoachMessageError.empty;
    if (t.length > maxLength) return CoachMessageError.tooLong;
    return null;
  }
}
