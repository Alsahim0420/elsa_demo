part of 'login_bloc.dart';

sealed class LoginEvent {
  const LoginEvent();
}

final class LoginEmailChanged extends LoginEvent {
  const LoginEmailChanged(this.email);
  final String email;
}

final class LoginPasswordChanged extends LoginEvent {
  const LoginPasswordChanged(this.password);
  final String password;
}

/// ENTRAR con correo y contraseña.
final class LoginSubmitted extends LoginEvent {
  const LoginSubmitted();
}

final class LoginWithProviderPressed extends LoginEvent {
  const LoginWithProviderPressed(this.provider);
  final SocialProvider provider;
}

/// «Reintentar» del estado sin conexión: repite el último intento.
final class LoginRetried extends LoginEvent {
  const LoginRetried();
}
