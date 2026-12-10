import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/auth_failure.dart';
import '../../../domain/entities/auth_session.dart';
import '../../../domain/usecases/resend_verification_code.dart';
import '../../../domain/usecases/verify_email.dart';
import '../../../domain/validators/auth_validators.dart';

part 'verify_account_event.dart';
part 'verify_account_state.dart';

class VerifyAccountBloc extends Bloc<VerifyAccountEvent, VerifyAccountState> {
  VerifyAccountBloc({
    required this._verifyEmail,
    required ResendVerificationCode resendVerificationCode,
    this._tick = const Duration(seconds: 1),
  }) : _resend = resendVerificationCode,
       super(const VerifyAccountState()) {
    on<VerifyCodeChanged>(
      (e, emit) => emit(state.copyWith(code: e.code, failure: () => null)),
    );
    on<VerifySubmitted>(_onSubmitted);
    on<VerifyResendRequested>(_onResend);
    on<_VerifyCooldownTicked>(
      (e, emit) => emit(state.copyWith(resendIn: e.secondsLeft)),
    );
  }

  final VerifyEmail _verifyEmail;
  final ResendVerificationCode _resend;
  final Duration _tick;
  StreamSubscription<int>? _ticker;

  Future<void> _onSubmitted(
    VerifySubmitted e,
    Emitter<VerifyAccountState> emit,
  ) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;
    emit(state.copyWith(status: VerifyStatus.submitting, failure: () => null));
    final result = await _verifyEmail(state.code);
    switch (result) {
      case Ok<AuthSession>():
        emit(state.copyWith(status: VerifyStatus.success));
      case Err<AuthSession>(:final failure):
        emit(
          state.copyWith(status: VerifyStatus.failure, failure: () => failure),
        );
    }
  }

  Future<void> _onResend(
    VerifyResendRequested e,
    Emitter<VerifyAccountState> emit,
  ) async {
    if (state.resending || state.resendIn > 0) return;
    emit(state.copyWith(resending: true, failure: () => null));
    final result = await _resend(const NoParams());
    switch (result) {
      case Ok<Duration>(:final value):
        emit(state.copyWith(resending: false, code: ''));
        _startCooldown(value.inSeconds);
      case Err<Duration>(:final failure):
        emit(state.copyWith(resending: false, failure: () => failure));
        if (failure is AuthFailure && failure.retryAfter != null) {
          _startCooldown(failure.retryAfter!.inSeconds);
        }
    }
  }

  void _startCooldown(int seconds) {
    _ticker?.cancel();
    if (seconds <= 0) return;
    add(_VerifyCooldownTicked(seconds));
    _ticker = Stream<int>.periodic(
      _tick,
      (i) => seconds - i - 1,
    ).take(seconds).listen((left) => add(_VerifyCooldownTicked(left)));
  }

  @override
  Future<void> close() async {
    await _ticker?.cancel();
    return super.close();
  }
}
