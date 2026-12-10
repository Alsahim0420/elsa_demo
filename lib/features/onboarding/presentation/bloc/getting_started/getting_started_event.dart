part of 'getting_started_bloc.dart';

sealed class GettingStartedEvent {
  const GettingStartedEvent();
}

final class GettingStartedStarted extends GettingStartedEvent {
  const GettingStartedStarted();
}

/// Plegar o desplegar.
final class GettingStartedToggled extends GettingStartedEvent {
  const GettingStartedToggled();
}

/// «Ocultar primeros pasos» (X).
final class GettingStartedHidden extends GettingStartedEvent {
  const GettingStartedHidden();
}

/// Desde Mi Perfil: vuelve a mostrar la tarjeta en Inicio.
final class GettingStartedReopened extends GettingStartedEvent {
  const GettingStartedReopened();
}

final class _GettingStartedProgressChanged extends GettingStartedEvent {
  const _GettingStartedProgressChanged(this.progress);
  final OnboardingProgress? progress;
}
