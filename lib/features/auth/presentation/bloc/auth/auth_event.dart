part of 'auth_bloc.dart';

sealed class AuthEvent {
  const AuthEvent();
}

/// Restaura la sesión al arrancar la app.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

/// El repositorio publicó una sesión nueva.
final class AuthSessionChanged extends AuthEvent {
  const AuthSessionChanged(this.session);
  final AuthSession session;
}

final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

final class AuthReactivateRequested extends AuthEvent {
  const AuthReactivateRequested();
}
