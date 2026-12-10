import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/auth_failure.dart';
import '../../../domain/entities/auth_session.dart';
import '../../../domain/entities/social_provider.dart';
import '../../../domain/usecases/get_available_providers.dart';
import '../../../domain/usecases/sign_in_with_email.dart';
import '../../../domain/usecases/sign_in_with_provider.dart';
import '../../../domain/validators/auth_validators.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({
    required this._signInWithEmail,
    required this._signInWithProvider,
    required GetAvailableProviders getAvailableProviders,
  }) : super(LoginState(providers: getAvailableProviders())) {
    on<LoginEmailChanged>(
      (e, emit) => emit(state.copyWith(email: e.email, failure: () => null)),
    );
    on<LoginPasswordChanged>(
      (e, emit) =>
          emit(state.copyWith(password: e.password, failure: () => null)),
    );
    on<LoginSubmitted>(_onSubmitted);
    on<LoginWithProviderPressed>(
      (e, emit) => _attempt(emit, LoginAttempt.provider(e.provider)),
    );
    on<LoginRetried>((e, emit) {
      final last = state.lastAttempt;
      if (last == null) return null;
      return last.provider == null
          ? _onSubmitted(const LoginSubmitted(), emit)
          : _attempt(emit, last);
    });
  }

  final SignInWithEmail _signInWithEmail;
  final SignInWithProvider _signInWithProvider;

  Future<void> _onSubmitted(LoginSubmitted e, Emitter<LoginState> emit) async {
    if (!state.isValid) return emit(state.copyWith(showErrors: true));
    await _attempt(emit, const LoginAttempt.email(), showErrors: true);
  }

  Future<void> _attempt(
    Emitter<LoginState> emit,
    LoginAttempt attempt, {
    bool? showErrors,
  }) async {
    emit(
      state.copyWith(
        status: LoginStatus.submitting,
        lastAttempt: attempt,
        showErrors: showErrors,
        failure: () => null,
      ),
    );
    final provider = attempt.provider;
    final result = provider == null
        ? await _signInWithEmail(
            SignInWithEmailParams(email: state.email, password: state.password),
          )
        : await _signInWithProvider(provider);

    switch (result) {
      case Ok<AuthSession>(:final value):
        // Con sesión completa se queda la vista de carga hasta que la
        // redirección lleve a Inicio. En otros casos (términos, cuenta
        // desactivada) vuelve el formulario detrás.
        emit(
          state.copyWith(
            status: value.status == AuthStatus.authenticated
                ? LoginStatus.success
                : LoginStatus.initial,
          ),
        );
      case Err<AuthSession>(:final failure):
        final f = failure is AuthFailure
            ? failure
            : const AuthFailure(AuthFailureType.unknown);
        emit(
          state.copyWith(
            status: f.type == AuthFailureType.cancelled
                ? LoginStatus.initial
                : LoginStatus.failure,
            failure: () => f.type == AuthFailureType.cancelled ? null : f,
          ),
        );
    }
  }
}
