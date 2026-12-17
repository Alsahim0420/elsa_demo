part of 'level_benefits_bloc.dart';

sealed class LevelBenefitsEvent {
  const LevelBenefitsEvent();
}

final class LevelBenefitsStarted extends LevelBenefitsEvent {
  const LevelBenefitsStarted();
}

/// «Reclamar» la salida gratis.
final class FreeRideClaimRequested extends LevelBenefitsEvent {
  const FreeRideClaimRequested();
}
