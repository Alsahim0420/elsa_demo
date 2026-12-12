part of 'club_event_bloc.dart';

/// Carga de un evento o un reto; `gone`: ya no existe o no lo puedo ver.
enum ClubItemStatus { loading, ready, failure, gone }

final class ClubEventDetailState {
  const ClubEventDetailState({
    this.status = ClubItemStatus.loading,
    this.event,
    this.club,
  });

  final ClubItemStatus status;
  final ClubEvent? event;
  final Club? club;

  ClubEventDetailState copyWith({
    ClubItemStatus? status,
    ClubEvent? event,
    Club? club,
  }) => ClubEventDetailState(
    status: status ?? this.status,
    event: event ?? this.event,
    club: club ?? this.club,
  );
}
