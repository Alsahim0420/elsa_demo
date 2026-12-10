part of 'verify_account_bloc.dart';

enum VerifyStatus { initial, submitting, success, failure }

final class VerifyAccountState {
  const VerifyAccountState({
    this.code = '',
    this.showErrors = false,
    this.status = VerifyStatus.initial,
    this.failure,
    this.resending = false,
    this.resendIn = 0,
  });

  final String code;
  final bool showErrors;
  final VerifyStatus status;
  final Failure? failure;
  final bool resending;

  /// Segundos para poder pedir otro código («Reenvío en espera»).
  final int resendIn;

  ValidationError? get codeError =>
      showErrors ? AuthValidators.code(code) : null;
  bool get isValid => AuthValidators.code(code) == null;
  bool get isSubmitting => status == VerifyStatus.submitting;

  VerifyAccountState copyWith({
    String? code,
    bool? showErrors,
    VerifyStatus? status,
    Failure? Function()? failure,
    bool? resending,
    int? resendIn,
  }) => VerifyAccountState(
    code: code ?? this.code,
    showErrors: showErrors ?? this.showErrors,
    status: status ?? this.status,
    failure: failure != null ? failure() : this.failure,
    resending: resending ?? this.resending,
    resendIn: resendIn ?? this.resendIn,
  );
}
