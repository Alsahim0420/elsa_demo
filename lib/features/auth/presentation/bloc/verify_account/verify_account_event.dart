part of 'verify_account_bloc.dart';

sealed class VerifyAccountEvent {
  const VerifyAccountEvent();
}

final class VerifyCodeChanged extends VerifyAccountEvent {
  const VerifyCodeChanged(this.code);
  final String code;
}

/// «Confirmar Registro».
final class VerifySubmitted extends VerifyAccountEvent {
  const VerifySubmitted();
}

/// «¿No te llegó?»: reenvía el código.
final class VerifyResendRequested extends VerifyAccountEvent {
  const VerifyResendRequested();
}

/// Cuenta atrás del reenvío (interno).
final class _VerifyCooldownTicked extends VerifyAccountEvent {
  const _VerifyCooldownTicked(this.secondsLeft);
  final int secondsLeft;
}
