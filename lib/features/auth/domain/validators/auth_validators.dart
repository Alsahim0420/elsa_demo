/// Errores de validación de los formularios de acceso. Presentación los
/// traduce a textos con `AppStrings`.
enum ValidationError {
  emailEmpty,
  emailInvalid,
  passwordEmpty,
  passwordTooShort,
  nameEmpty,
  codeInvalid,
  passwordsMismatch,
  termsRequired,
}

/// Reglas puras de validación (sin Flutter): se prueban con tests unitarios.
abstract final class AuthValidators {
  /// Largo mínimo de contraseña al crearla o cambiarla.
  static const int minPasswordLength = 8;

  /// Largo del código de verificación y de recuperación.
  static const int codeLength = 6;

  static final RegExp _email = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$',
  );
  static final RegExp _code = RegExp('^\\d{$codeLength}\$');

  static ValidationError? email(String value) {
    final v = value.trim();
    if (v.isEmpty) return ValidationError.emailEmpty;
    if (!_email.hasMatch(v)) return ValidationError.emailInvalid;
    return null;
  }

  /// Contraseña al entrar: solo se pide que no esté vacía.
  static ValidationError? loginPassword(String value) =>
      value.isEmpty ? ValidationError.passwordEmpty : null;

  /// Contraseña nueva (registro o restablecer): mínimo [minPasswordLength].
  static ValidationError? newPassword(String value) {
    if (value.isEmpty) return ValidationError.passwordEmpty;
    if (value.length < minPasswordLength) {
      return ValidationError.passwordTooShort;
    }
    return null;
  }

  static ValidationError? confirmPassword(String password, String confirm) {
    if (confirm.isEmpty) return ValidationError.passwordEmpty;
    if (password != confirm) return ValidationError.passwordsMismatch;
    return null;
  }

  static ValidationError? name(String value) =>
      value.trim().isEmpty ? ValidationError.nameEmpty : null;

  static ValidationError? code(String value) =>
      _code.hasMatch(value.trim()) ? null : ValidationError.codeInvalid;

  static ValidationError? terms(bool accepted) =>
      accepted ? null : ValidationError.termsRequired;
}
