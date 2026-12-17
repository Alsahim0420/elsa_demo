part of 'referrals_bloc.dart';

final class ReferralsState {
  const ReferralsState({
    this.status = ClubStatus.initial,
    this.info,
    this.sharedId = 0,
    this.copyId = 0,
    this.failure,
  });

  final ClubStatus status;
  final ReferralInfo? info;

  /// Sube al compartir.
  final int sharedId;

  /// Sube cuando no se pudo compartir: la pantalla copia el enlace.
  final int copyId;
  final ClubElsaFailureType? failure;

  ReferralsState copyWith({
    ClubStatus? status,
    ReferralInfo? Function()? info,
    int? sharedId,
    int? copyId,
    ClubElsaFailureType? Function()? failure,
  }) => ReferralsState(
    status: status ?? this.status,
    info: info != null ? info() : this.info,
    sharedId: sharedId ?? this.sharedId,
    copyId: copyId ?? this.copyId,
    failure: failure != null ? failure() : this.failure,
  );
}
