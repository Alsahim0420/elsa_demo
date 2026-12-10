part of 'terms_bloc.dart';

enum TermsStatus { initial, submitting, success, failure }

final class TermsState {
  const TermsState({
    this.accepted = false,
    this.showErrors = false,
    this.status = TermsStatus.initial,
    this.failure,
  });

  final bool accepted;
  final bool showErrors;
  final TermsStatus status;

  /// Estado «Error al guardar»: aviso y el botón pasa a «Reintentar».
  final Failure? failure;

  ValidationError? get acceptError =>
      showErrors ? AuthValidators.terms(accepted) : null;
  bool get isValid => AuthValidators.terms(accepted) == null;
  bool get isSubmitting => status == TermsStatus.submitting;
  bool get saveFailed => status == TermsStatus.failure;

  TermsState copyWith({
    bool? accepted,
    bool? showErrors,
    TermsStatus? status,
    Failure? Function()? failure,
  }) => TermsState(
    accepted: accepted ?? this.accepted,
    showErrors: showErrors ?? this.showErrors,
    status: status ?? this.status,
    failure: failure != null ? failure() : this.failure,
  );
}
