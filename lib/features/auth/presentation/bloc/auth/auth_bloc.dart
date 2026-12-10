import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/auth_session.dart';
import '../../../domain/entities/auth_user.dart';
import '../../../domain/usecases/reactivate_account.dart';
import '../../../domain/usecases/restore_session.dart';
import '../../../domain/usecases/sign_out.dart';
import '../../../domain/usecases/watch_session.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Sesión global de la app. Escucha los cambios del repositorio y es la
/// fuente de verdad para la redirección.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._restoreSession,
    required WatchSession watchSession,
    required this._signOut,
    required this._reactivateAccount,
  }) : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthSessionChanged>(_onSessionChanged);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthReactivateRequested>(_onReactivate);
    _subscription = watchSession().listen((s) => add(AuthSessionChanged(s)));
    // Si la sesión ya se publicó antes de crear el bloc, se parte de ella.
    final current = watchSession.current;
    if (current.status != AuthStatus.unknown) add(AuthSessionChanged(current));
  }

  final RestoreSession _restoreSession;
  final SignOut _signOut;
  final ReactivateAccount _reactivateAccount;
  late final StreamSubscription<AuthSession> _subscription;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) =>
      _restoreSession(const NoParams());

  void _onSessionChanged(AuthSessionChanged event, Emitter<AuthState> emit) {
    final s = event.session;
    emit(
      AuthState(
        status: s.status,
        user: s.user,
        pendingEmail: s.pendingEmail,
        reactivableUntil: s.reactivableUntil,
      ),
    );
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(busy: true, failure: () => null));
    final result = await _signOut(const NoParams());
    if (result is Err<void>) {
      emit(state.copyWith(busy: false, failure: () => result.failure));
    } else {
      emit(state.copyWith(busy: false));
    }
  }

  Future<void> _onReactivate(
    AuthReactivateRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(busy: true, failure: () => null));
    final result = await _reactivateAccount(const NoParams());
    emit(
      state.copyWith(
        busy: false,
        failure: () => result is Err<AuthSession> ? result.failure : null,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
