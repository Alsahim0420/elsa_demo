part of 'privacy_bloc.dart';

sealed class PrivacyEvent {
  const PrivacyEvent();
}

final class PrivacyStarted extends PrivacyEvent {
  const PrivacyStarted();
}

/// «Perfil»: Público o Solo seguidores.
final class PrivacyProfileChanged extends PrivacyEvent {
  const PrivacyProfileChanged(this.value);
  final ProfileVisibility value;
}

/// «Visibilidad por defecto de tus actividades».
final class PrivacyActivitiesChanged extends PrivacyEvent {
  const PrivacyActivitiesChanged(this.value);
  final ActivityVisibility value;
}

final class PrivacySubmitted extends PrivacyEvent {
  const PrivacySubmitted();
}
