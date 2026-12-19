import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../domain/entities/auth_failure.dart';
import '../../domain/validators/auth_validators.dart';

/// Traduce fallos y errores de validación del dominio a textos.
extension AuthMessages on AppStrings {
  String failureMessage(Failure failure) {
    if (failure is! AuthFailure) return errorGeneric;
    return switch (failure.type) {
      AuthFailureType.invalidCredentials => errorInvalidCredentials,
      AuthFailureType.expired => errorExpired,
      AuthFailureType.forbidden => errorForbidden,
      AuthFailureType.emailInUse => errorEmailInUse,
      AuthFailureType.invalidCode => errorInvalidCode,
      AuthFailureType.linkRequired => errorLinkRequired,
      AuthFailureType.passwordResetRequired => errorPasswordResetRequired,
      AuthFailureType.tooManyRequests => errorTooManyRequests(
        failure.retryAfter?.inSeconds ?? 0,
      ),
      AuthFailureType.network ||
      AuthFailureType.cancelled ||
      AuthFailureType.unknown => errorGeneric,
    };
  }

  String? validationMessage(ValidationError? error) => switch (error) {
    null => null,
    ValidationError.emailEmpty => validationEmailEmpty,
    ValidationError.emailInvalid => validationEmailInvalid,
    ValidationError.passwordEmpty => validationPasswordEmpty,
    ValidationError.passwordTooShort => validationPasswordTooShort(
      AuthValidators.minPasswordLength,
    ),
    ValidationError.nameEmpty => validationNameEmpty,
    ValidationError.codeInvalid => validationCode(AuthValidators.codeLength),
    ValidationError.passwordsMismatch => validationPasswordsMismatch,
    ValidationError.termsRequired => validationTermsRequired,
  };
}

/// ¿Es un fallo de red (muestra «Reintentar»)?
bool isNetworkFailure(Failure? failure) =>
    failure is AuthFailure &&
    (failure.type == AuthFailureType.network ||
        failure.type == AuthFailureType.unknown);
