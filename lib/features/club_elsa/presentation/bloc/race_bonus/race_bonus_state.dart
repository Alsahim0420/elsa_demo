part of 'race_bonus_bloc.dart';

final class RaceBonusState {
  const RaceBonusState({
    this.status = ClubStatus.initial,
    this.offer,
    this.selected,
    this.issuing = false,
    this.code,
    this.issuedId = 0,
    this.notice,
    this.noticeId = 0,
    this.failure,
  });

  final ClubStatus status;
  final RaceBonusOffer? offer;
  final String? selected;
  final bool issuing;

  /// Último código emitido (válido hasta el próximo periodo).
  final BonusCode? code;
  final int issuedId;
  final ClubElsaFailureType? notice;
  final int noticeId;
  final ClubElsaFailureType? failure;

  BonusRace? get selectedRace =>
      offer?.races.where((r) => r.id == selected).firstOrNull;

  RaceBonusState copyWith({
    ClubStatus? status,
    RaceBonusOffer? Function()? offer,
    String? Function()? selected,
    bool? issuing,
    BonusCode? Function()? code,
    int? issuedId,
    ClubElsaFailureType? Function()? notice,
    int? noticeId,
    ClubElsaFailureType? Function()? failure,
  }) => RaceBonusState(
    status: status ?? this.status,
    offer: offer != null ? offer() : this.offer,
    selected: selected != null ? selected() : this.selected,
    issuing: issuing ?? this.issuing,
    code: code != null ? code() : this.code,
    issuedId: issuedId ?? this.issuedId,
    notice: notice != null ? notice() : this.notice,
    noticeId: noticeId ?? this.noticeId,
    failure: failure != null ? failure() : this.failure,
  );
}
