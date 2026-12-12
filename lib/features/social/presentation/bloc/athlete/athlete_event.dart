part of 'athlete_bloc.dart';

sealed class AthleteEvent {
  const AthleteEvent();
}

/// Abrir, o «Reintentar».
final class AthleteStarted extends AthleteEvent {
  const AthleteStarted(this.athleteId);
  final String athleteId;
}

final class _AthleteChanged extends AthleteEvent {
  const _AthleteChanged(this.change);
  final SocialChange change;
}
