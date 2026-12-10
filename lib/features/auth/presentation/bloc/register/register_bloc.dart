import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../domain/entities/auth_failure.dart';
import '../../../domain/entities/auth_session.dart';
import '../../../domain/entities/referral.dart';
import '../../../domain/entities/social_provider.dart';
import '../../../domain/usecases/get_available_providers.dart';
import '../../../domain/usecases/lookup_referral.dart';
import '../../../domain/usecases/sign_in_with_provider.dart';
import '../../../domain/usecases/sign_up.dart';
import '../../../domain/validators/auth_validators.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc({
    required this._signUp,
    required this._signInWithProvider,
    required this._lookupReferral,
    required GetAvailableProviders getAvailableProviders,
  }) : super(RegisterState(providers: getAvailableProviders())) {
    on<RegisterStarted>(_onStarted);
    on<RegisterNameChanged>(
      (e, emit) => emit(state.copyWith(name: e.name, failure: () => null)),
    );
    on<RegisterEmailChanged>(
      (e, emit) => emit(state.copyWith(email: e.email, failure: () => null)),
    );
    on<RegisterPasswordChanged>(
      (e, emit) =>
          emit(state.copyWith(password: e.password, failure: () => null)),
    );
    on<RegisterTermsToggled>(
      (e, emit) => emit(state.copyWith(termsAccepted: e.accepted)),
    );
    on<RegisterSubmitted>(_onSubmitted);
    on<RegisterWithProviderPressed>(_onProvider);
  }

  final SignUp _signUp;
  final SignInWithProvider _signInWithProvider;
  final LookupReferral _lookupReferral;

  Future<void> _onStarted(
    RegisterStarted e,
    Emitter<RegisterState> emit,
  ) async {
    final code = e.referralCode;
    if (code == null || code.isEmpty) return;
    final result = await _lookupReferral(code);
    // Un código inválido no bloquea el registro: solo no se muestra el aviso.
    if (result case Ok<Referral>(:final value)) {
      emit(state.copyWith(referral: value));
    }
  }

  Future<void> _onSubmitted(
    RegisterSubmitted e,
    Emitter<RegisterState> emit,
  ) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;
    emit(
      state.copyWith(
        status: RegisterStatus.submitting,
        submittingProvider: () => null,
        failure: () => null,
      ),
    );
    final result = await _signUp(
      SignUpParams(
        name: state.name,
        email: state.email,
        password: state.password,
        referralCode: state.referral?.code,
      ),
    );
    _emitResult(result, emit);
  }

  Future<void> _onProvider(
    RegisterWithProviderPressed e,
    Emitter<RegisterState> emit,
  ) async {
    emit(
      state.copyWith(
        status: RegisterStatus.submitting,
        submittingProvider: () => e.provider,
        failure: () => null,
      ),
    );
    _emitResult(await _signInWithProvider(e.provider), emit);
  }

  void _emitResult(Result<AuthSession> result, Emitter<RegisterState> emit) {
    switch (result) {
      case Ok<AuthSession>():
        emit(state.copyWith(status: RegisterStatus.success));
      case Err<AuthSession>(:final failure):
        final cancelled =
            failure is AuthFailure && failure.type == AuthFailureType.cancelled;
        emit(
          state.copyWith(
            status: cancelled ? RegisterStatus.initial : RegisterStatus.failure,
            submittingProvider: () => null,
            failure: () => cancelled ? null : failure,
          ),
        );
    }
  }
}
