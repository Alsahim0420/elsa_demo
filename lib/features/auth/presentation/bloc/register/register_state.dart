part of 'register_bloc.dart';

enum RegisterStatus { initial, submitting, success, failure }

final class RegisterState {
  const RegisterState({
    this.name = '',
    this.email = '',
    this.password = '',
    this.termsAccepted = false,
    this.showErrors = false,
    this.status = RegisterStatus.initial,
    this.failure,
    this.providers = SocialProvider.values,
    this.submittingProvider,
    this.referral,
  });

  final String name;
  final String email;
  final String password;
  final bool termsAccepted;
  final bool showErrors;
  final RegisterStatus status;
  final Failure? failure;
  final List<SocialProvider> providers;

  /// Proveedor cuyo botón muestra el indicador de carga.
  final SocialProvider? submittingProvider;
  final Referral? referral;

  ValidationError? get nameError =>
      showErrors ? AuthValidators.name(name) : null;
  ValidationError? get emailError =>
      showErrors ? AuthValidators.email(email) : null;
  ValidationError? get passwordError =>
      showErrors ? AuthValidators.newPassword(password) : null;

  /// Estado «Falta aceptar» del diseño.
  ValidationError? get termsError =>
      showErrors ? AuthValidators.terms(termsAccepted) : null;

  bool get isValid =>
      AuthValidators.name(name) == null &&
      AuthValidators.email(email) == null &&
      AuthValidators.newPassword(password) == null &&
      AuthValidators.terms(termsAccepted) == null;

  bool get isSubmitting => status == RegisterStatus.submitting;

  RegisterState copyWith({
    String? name,
    String? email,
    String? password,
    bool? termsAccepted,
    bool? showErrors,
    RegisterStatus? status,
    Failure? Function()? failure,
    SocialProvider? Function()? submittingProvider,
    Referral? referral,
  }) => RegisterState(
    name: name ?? this.name,
    email: email ?? this.email,
    password: password ?? this.password,
    termsAccepted: termsAccepted ?? this.termsAccepted,
    showErrors: showErrors ?? this.showErrors,
    status: status ?? this.status,
    failure: failure != null ? failure() : this.failure,
    providers: providers,
    submittingProvider: submittingProvider != null
        ? submittingProvider()
        : this.submittingProvider,
    referral: referral ?? this.referral,
  );
}
