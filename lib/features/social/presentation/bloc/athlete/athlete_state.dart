part of 'athlete_bloc.dart';

enum AthleteStatus { loading, ready, failure, unavailable }

final class AthleteState {
  const AthleteState({
    this.athleteId = '',
    this.status = AthleteStatus.loading,
    this.athlete,
    this.closed = false,
  });

  final String athleteId;
  final AthleteStatus status;
  final Athlete? athlete;

  /// Se bloqueó a la persona: la pantalla se cierra.
  final bool closed;

  AthleteState copyWith({
    String? athleteId,
    AthleteStatus? status,
    Athlete? athlete,
    bool? closed,
  }) => AthleteState(
    athleteId: athleteId ?? this.athleteId,
    status: status ?? this.status,
    athlete: athlete ?? this.athlete,
    closed: closed ?? this.closed,
  );
}
