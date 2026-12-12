enum SocialFieldError { empty, tooLong }

/// Reglas de lo que escribe la persona en el feed.
abstract final class SocialValidators {
  static const maxTitle = 80;
  static const maxText = 500;
  static const maxComment = 500;

  static SocialFieldError? _check(String value, int max) {
    final v = value.trim();
    if (v.isEmpty) return SocialFieldError.empty;
    return v.length > max ? SocialFieldError.tooLong : null;
  }

  /// Título al compartir una actividad.
  static SocialFieldError? title(String value) => _check(value, maxTitle);

  /// Texto de una publicación. En una actividad es [optional].
  static SocialFieldError? text(String value, {bool optional = false}) {
    final e = _check(value, maxText);
    return optional && e == SocialFieldError.empty ? null : e;
  }

  static SocialFieldError? comment(String value) => _check(value, maxComment);
}
