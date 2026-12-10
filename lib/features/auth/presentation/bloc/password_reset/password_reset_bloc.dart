import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../domain/usecases/confirm_password_reset.dart';
import '../../../domain/usecases/request_password_reset.dart';
import '../../../domain/validators/auth_validators.dart';

part 'password_reset_event.dart';
part 'password_reset_state.dart';

/// Restablecer contraseña en dos pasos: pedir código y confirmar con la
/// contraseña nueva.
class PasswordResetBloc extends Bloc<PasswordResetEvent, PasswordResetState> {
  PasswordResetBloc({
    required RequestPasswordReset requestPasswordReset,
    required ConfirmPasswordReset confirmPasswordReset,
  }) : _request = requestPasswordReset,
       _confirm = confirmPasswordReset,
       super(const PasswordResetState()) {
    on<ResetEmailChanged>(
      (e, emit) => emit(state.copyWith(email: e.email, failure: () => null)),
    );
    on<ResetCodeChanged>(
      (e, emit) => emit(state.copyWith(code: e.code, failure: () => null)),
    );
    on<ResetNewPasswordChanged>(
      (e, emit) => emit(state.copyWith(newPassword: e.password)),
    );
    on<ResetConfirmPasswordChanged>(
      (e, emit) => emit(state.copyWith(confirmPassword: e.password)),
    );
    on<ResetCodeRequested>(_onCodeRequested);
    on<ResetCodeResent>(_onCodeResent);
    on<ResetSubmitted>(_onSubmitted);
    on<ResetBackPressed>(
      (e, emit) => emit(PasswordResetState(email: state.email)),
    );
  }

  final RequestPasswordReset _request;
  final ConfirmPasswordReset _confirm;

  Future<void> _onCodeRequested(
    ResetCodeRequested e,
    Emitter<PasswordResetState> emit,
  ) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isRequestValid) return;
    emit(state.copyWith(status: ResetStatus.submitting, failure: () => null));
    final result = await _request(state.email);
    switch (result) {
      case Ok<void>():
        emit(
          state.copyWith(
            step: ResetStep.confirm,
            status: ResetStatus.initial,
            showErrors: false,
          ),
        );
      case Err<void>(:final failure):
        emit(
          state.copyWith(status: ResetStatus.failure, failure: () => failure),
        );
    }
  }

  Future<void> _onCodeResent(
    ResetCodeResent e,
    Emitter<PasswordResetState> emit,
  ) async {
    emit(state.copyWith(resending: true, failure: () => null));
    final result = await _request(state.email);
    emit(
      state.copyWith(
        resending: false,
        code: '',
        status: ResetStatus.initial,
        failure: () => result is Err<void> ? result.failure : null,
      ),
    );
  }

  Future<void> _onSubmitted(
    ResetSubmitted e,
    Emitter<PasswordResetState> emit,
  ) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isConfirmValid) return;
    emit(state.copyWith(status: ResetStatus.submitting, failure: () => null));
    final result = await _confirm(
      ConfirmPasswordResetParams(
        email: state.email,
        code: state.code,
        newPassword: state.newPassword,
      ),
    );
    switch (result) {
      case Ok<void>():
        emit(state.copyWith(status: ResetStatus.success));
      case Err<void>(:final failure):
        emit(
          state.copyWith(status: ResetStatus.failure, failure: () => failure),
        );
    }
  }
}
