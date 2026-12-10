part of 'password_reset_bloc.dart';

enum ResetStep { request, confirm }

enum ResetStatus { initial, submitting, success, failure }

final class PasswordResetState {
  const PasswordResetState({
    this.step = ResetStep.request,
    this.email = '',
    this.code = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.showErrors = false,
    this.status = ResetStatus.initial,
    this.failure,
    this.resending = false,
  });

  final ResetStep step;
  final String email;
  final String code;
  final String newPassword;
  final String confirmPassword;
  final bool showErrors;
  final ResetStatus status;
  final Failure? failure;
  final bool resending;

  ValidationError? get emailError =>
      showErrors ? AuthValidators.email(email) : null;
  ValidationError? get codeError =>
      showErrors ? AuthValidators.code(code) : null;
  ValidationError? get newPasswordError =>
      showErrors ? AuthValidators.newPassword(newPassword) : null;
  ValidationError? get confirmPasswordError => showErrors
      ? AuthValidators.confirmPassword(newPassword, confirmPassword)
      : null;

  bool get isRequestValid => AuthValidators.email(email) == null;
  bool get isConfirmValid =>
      AuthValidators.code(code) == null &&
      AuthValidators.newPassword(newPassword) == null &&
      AuthValidators.confirmPassword(newPassword, confirmPassword) == null;
  bool get isSubmitting => status == ResetStatus.submitting;

  PasswordResetState copyWith({
    ResetStep? step,
    String? email,
    String? code,
    String? newPassword,
    String? confirmPassword,
    bool? showErrors,
    ResetStatus? status,
    Failure? Function()? failure,
    bool? resending,
  }) => PasswordResetState(
    step: step ?? this.step,
    email: email ?? this.email,
    code: code ?? this.code,
    newPassword: newPassword ?? this.newPassword,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    showErrors: showErrors ?? this.showErrors,
    status: status ?? this.status,
    failure: failure != null ? failure() : this.failure,
    resending: resending ?? this.resending,
  );
}
