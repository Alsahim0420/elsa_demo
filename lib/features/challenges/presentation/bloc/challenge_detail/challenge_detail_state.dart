part of 'challenge_detail_bloc.dart';

/// «Ranking | Clubes | Info» (RET-013).
enum ChallengeTab { ranking, clubs, info }

enum ChallengeClubsStatus { idle, loading, ready, failure }

enum ChallengeSyncResult { done, failed, notConnected }

final class ChallengeDetailState {
  const ChallengeDetailState({
    this.status = ClubItemStatus.loading,
    this.challenge,
    this.club,
    this.tab = ChallengeTab.info,
    this.clubs = const ChallengeClubs(),
    this.clubsStatus = ChallengeClubsStatus.idle,
    this.syncing = false,
    this.syncResult,
    this.syncAdded = 0,
    this.syncId = 0,
  });

  final ClubItemStatus status;
  final Challenge? challenge;

  /// El club del reto, si es de uno: da los permisos.
  final Club? club;
  final ChallengeTab tab;
  final ChallengeClubs clubs;
  final ChallengeClubsStatus clubsStatus;
  final bool syncing;
  final ChallengeSyncResult? syncResult;

  /// Actividades nuevas de la última sincronización.
  final int syncAdded;

  /// Sube con cada resultado (para mostrarlo una sola vez).
  final int syncId;

  ChallengeDetailState copyWith({
    ClubItemStatus? status,
    Challenge? challenge,
    Club? club,
    ChallengeTab? tab,
    ChallengeClubs? clubs,
    ChallengeClubsStatus? clubsStatus,
    bool? syncing,
    ChallengeSyncResult? syncResult,
    int? syncAdded,
    int? syncId,
  }) => ChallengeDetailState(
    status: status ?? this.status,
    challenge: challenge ?? this.challenge,
    club: club ?? this.club,
    tab: tab ?? this.tab,
    clubs: clubs ?? this.clubs,
    clubsStatus: clubsStatus ?? this.clubsStatus,
    syncing: syncing ?? this.syncing,
    syncResult: syncResult ?? this.syncResult,
    syncAdded: syncAdded ?? this.syncAdded,
    syncId: syncId ?? this.syncId,
  );
}
