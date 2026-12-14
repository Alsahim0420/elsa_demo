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
    this.challenges,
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

  /// Mis retos, también los terminados (`null` hasta que cargan).
  final List<Challenge>? challenges;

  /// «Retos» de las estadísticas: en los que participé en el periodo y
  /// deporte elegidos. «Año» son los últimos 12 meses (propuesto).
  int? challengeCount(DateTime now) {
    final from = switch (period) {
      StatsPeriod.days7 => DateTime(now.year, now.month, now.day - 6),
      StatsPeriod.days30 => DateTime(now.year, now.month, now.day - 29),
      StatsPeriod.year => DateTime(now.year - 1, now.month, now.day + 1),
      StatsPeriod.total => null,
    };
    final wanted = switch (sport) {
      StatsSport.all => null,
      StatsSport.cycling => GoalSport.cycling,
      StatsSport.running => GoalSport.running,
    };
    return challenges
        ?.where(
          (c) =>
              (wanted == null || c.sport == wanted) &&
              c.takenPartSince(from, now),
        )
        .length;
  }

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
    List<Challenge>? challenges,
  }) => ProfileState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    summaryStatus: summaryStatus ?? this.summaryStatus,
    summary: summary ?? this.summary,
    period: period ?? this.period,
    sport: sport ?? this.sport,
    strava: strava != null ? strava() : this.strava,
    counts: counts ?? this.counts,
    challenges: challenges ?? this.challenges,
  );
}
