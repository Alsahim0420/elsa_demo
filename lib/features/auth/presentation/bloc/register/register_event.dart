part of 'register_bloc.dart';

sealed class RegisterEvent {
  const RegisterEvent();
}

/// Abre la pantalla; con [referralCode] busca a quién invitó.
final class RegisterStarted extends RegisterEvent {
  const RegisterStarted({this.referralCode});
  final String? referralCode;
}

final class RegisterNameChanged extends RegisterEvent {
  const RegisterNameChanged(this.name);
  final String name;
}

final class RegisterEmailChanged extends RegisterEvent {
  const RegisterEmailChanged(this.email);
  final String email;
}

final class RegisterPasswordChanged extends RegisterEvent {
  const RegisterPasswordChanged(this.password);
  final String password;
}

final class RegisterTermsToggled extends RegisterEvent {
  const RegisterTermsToggled(this.accepted);
  final bool accepted;
}

final class RegisterSubmitted extends RegisterEvent {
  const RegisterSubmitted();
}

final class RegisterWithProviderPressed extends RegisterEvent {
  const RegisterWithProviderPressed(this.provider);
  final SocialProvider provider;
}
