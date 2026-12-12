part of 'profile_bloc.dart';

enum ProfileStatus { loading, ready, failure }

final class ProfileState {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.profile,
    this.summaryStatus = ProfileStatus.loading,
    this.summary,
    this.period = StatsPeriod.days30,
    this.sport = StatsSport.all,
    this.strava,
    this.counts,
  });

  final ProfileStatus status;
  final Profile? profile;
  final ProfileStatus summaryStatus;
  final ProfileSummary? summary;
  final StatsPeriod period;
  final StatsSport sport;

  /// Conexión con Strava (`null` si no se sabe).
  final IntegrationConnection? strava;

  /// Seguidos y seguidores (`null` hasta que cargan).
  final SocialCounts? counts;

  bool get stravaLinked => strava?.status.isLinked ?? false;

  /// Distancias en millas (Preferencias).
  bool get miles => profile?.preferences.distanceUnit == DistanceUnit.miles;

  /// «Sin actividades»: ni estadísticas ni actividad reciente en el total.
  bool get hasNoActivities {
    final s = summary;
    return s != null && s.stats.isEmpty && s.recent.isEmpty;
  }

  ProfileState copyWith({
    ProfileStatus? status,
    Profile? profile,
    ProfileStatus? summaryStatus,
    ProfileSummary? summary,
    StatsPeriod? period,
    StatsSport? sport,
    IntegrationConnection? Function()? strava,
    SocialCounts? counts,
  }) => ProfileState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    summaryStatus: summaryStatus ?? this.summaryStatus,
    summary: summary ?? this.summary,
    period: period ?? this.period,
    sport: sport ?? this.sport,
    strava: strava != null ? strava() : this.strava,
    counts: counts ?? this.counts,
  );
}
