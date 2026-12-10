part of 'password_reset_bloc.dart';

sealed class PasswordResetEvent {
  const PasswordResetEvent();
}

final class ResetEmailChanged extends PasswordResetEvent {
  const ResetEmailChanged(this.email);
  final String email;
}

/// «ENVIAR CÓDIGO».
final class ResetCodeRequested extends PasswordResetEvent {
  const ResetCodeRequested();
}

final class ResetCodeChanged extends PasswordResetEvent {
  const ResetCodeChanged(this.code);
  final String code;
}

final class ResetNewPasswordChanged extends PasswordResetEvent {
  const ResetNewPasswordChanged(this.password);
  final String password;
}

final class ResetConfirmPasswordChanged extends PasswordResetEvent {
  const ResetConfirmPasswordChanged(this.password);
  final String password;
}

/// «Reenviar código».
final class ResetCodeResent extends PasswordResetEvent {
  const ResetCodeResent();
}

/// «Restablecer contraseña».
final class ResetSubmitted extends PasswordResetEvent {
  const ResetSubmitted();
}

/// «Volver» desde el paso del código: regresa a pedir código.
final class ResetBackPressed extends PasswordResetEvent {
  const ResetBackPressed();
}
