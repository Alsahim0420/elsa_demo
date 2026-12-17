part of 'race_bonus_bloc.dart';

sealed class RaceBonusEvent {
  const RaceBonusEvent();
}

final class RaceBonusStarted extends RaceBonusEvent {
  const RaceBonusStarted();
}

final class RaceBonusRaceSelected extends RaceBonusEvent {
  const RaceBonusRaceSelected(this.raceId);
  final String raceId;
}

/// «Canjear bono», ya confirmado.
final class RaceBonusIssueRequested extends RaceBonusEvent {
  const RaceBonusIssueRequested();
}
