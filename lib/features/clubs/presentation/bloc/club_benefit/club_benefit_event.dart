part of 'club_benefit_bloc.dart';

sealed class ClubBenefitEvent {
  const ClubBenefitEvent();
}

/// Abrir, o «Reintentar».
final class ClubBenefitStarted extends ClubBenefitEvent {
  const ClubBenefitStarted(this.clubId);
  final String clubId;
}
