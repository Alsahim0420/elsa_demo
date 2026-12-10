part of 'login_bloc.dart';

enum LoginStatus { initial, submitting, success, failure }

/// Último intento de entrar, para «Reintentar».
final class LoginAttempt {
  const LoginAttempt.email() : provider = null;
  const LoginAttempt.provider(SocialProvider this.provider);

  /// `null` = con correo.
  final SocialProvider? provider;
}

final class LoginState {
  const LoginState({
    this.email = '',
    this.password = '',
    this.status = LoginStatus.initial,
    this.failure,
    this.showErrors = false,
    this.providers = SocialProvider.values,
    this.lastAttempt,
  });

  final String email;
  final String password;
  final LoginStatus status;
  final AuthFailure? failure;

  /// Los errores de campo se muestran tras el primer intento de enviar.
  final bool showErrors;
  final List<SocialProvider> providers;
  final LoginAttempt? lastAttempt;

  ValidationError? get emailError =>
      showErrors ? AuthValidators.email(email) : null;
  ValidationError? get passwordError =>
      showErrors ? AuthValidators.loginPassword(password) : null;

  bool get isValid =>
      AuthValidators.email(email) == null &&
      AuthValidators.loginPassword(password) == null;

  /// Vista de carga a pantalla completa («Entrando a tu cuenta»).
  bool get isLoading =>
      status == LoginStatus.submitting || status == LoginStatus.success;

  LoginState copyWith({
    String? email,
    String? password,
    LoginStatus? status,
    AuthFailure? Function()? failure,
    bool? showErrors,
    LoginAttempt? lastAttempt,
  }) => LoginState(
    email: email ?? this.email,
    password: password ?? this.password,
    status: status ?? this.status,
    failure: failure != null ? failure() : this.failure,
    showErrors: showErrors ?? this.showErrors,
    providers: providers,
    lastAttempt: lastAttempt ?? this.lastAttempt,
  );
}
