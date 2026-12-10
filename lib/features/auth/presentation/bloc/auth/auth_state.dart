part of 'auth_bloc.dart';

final class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.pendingEmail,
    this.reactivableUntil,
    this.busy = false,
    this.failure,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? pendingEmail;
  final DateTime? reactivableUntil;

  /// Hay una acción en curso (salir o reactivar).
  final bool busy;
  final Failure? failure;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? pendingEmail,
    DateTime? reactivableUntil,
    bool? busy,
    Failure? Function()? failure,
  }) => AuthState(
    status: status ?? this.status,
    user: user ?? this.user,
    pendingEmail: pendingEmail ?? this.pendingEmail,
    reactivableUntil: reactivableUntil ?? this.reactivableUntil,
    busy: busy ?? this.busy,
    failure: failure != null ? failure() : this.failure,
  );
}
