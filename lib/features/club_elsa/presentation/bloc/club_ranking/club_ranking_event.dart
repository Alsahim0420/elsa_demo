part of 'club_ranking_bloc.dart';

sealed class ClubRankingEvent {
  const ClubRankingEvent();
}

final class ClubRankingStarted extends ClubRankingEvent {
  const ClubRankingStarted();
}

final class ClubRankingMoreRequested extends ClubRankingEvent {
  const ClubRankingMoreRequested();
}
