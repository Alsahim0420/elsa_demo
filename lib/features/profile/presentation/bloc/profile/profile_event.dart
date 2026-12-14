part of 'profile_bloc.dart';

sealed class ProfileEvent {
  const ProfileEvent();
}

final class ProfileStarted extends ProfileEvent {
  const ProfileStarted();
}

final class ProfileRetried extends ProfileEvent {
  const ProfileRetried();
}

/// Segmentado 7 días · 30 días · Año · Total.
final class ProfilePeriodChanged extends ProfileEvent {
  const ProfilePeriodChanged(this.period);
  final StatsPeriod period;
}

/// Chips Todos · Ciclismo · Running.
final class ProfileSportChanged extends ProfileEvent {
  const ProfileSportChanged(this.sport);
  final StatsSport sport;
}

final class _ProfileChanged extends ProfileEvent {
  const _ProfileChanged(this.profile);
  final Profile profile;
}

final class _ProfileConnectionsChanged extends ProfileEvent {
  const _ProfileConnectionsChanged(this.connections);
  final List<IntegrationConnection> connections;
}

/// Entré a un reto, salí o cambió.
final class _ProfileChallengeChanged extends ProfileEvent {
  const _ProfileChallengeChanged(this.challenge);
  final Challenge challenge;
}

final class _ProfileCountsChanged extends ProfileEvent {
  const _ProfileCountsChanged(this.counts);
  final SocialCounts counts;
}
