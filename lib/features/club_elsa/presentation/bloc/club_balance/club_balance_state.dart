part of 'club_balance_bloc.dart';

final class ClubBalanceState {
  const ClubBalanceState({
    this.status = ClubStatus.initial,
    this.balance,
    this.pro = false,
    this.failure,
    this.levelUpId = 0,
    this.earnedId = 0,
    this.lastEarned = 0,
  });

  final ClubStatus status;
  final ClubBalance? balance;
  final bool pro;
  final ClubElsaFailureType? failure;

  /// Sube cuando se sube de nivel (aviso dentro de la app).
  final int levelUpId;

  /// Sube cuando llegan puntos nuevos; [lastEarned] dice cuántos.
  final int earnedId;
  final int lastEarned;

  ClubLevel get level => LevelRules.of(balance?.levelPoints ?? 0);
  LevelProgress get progress => LevelRules.progress(balance?.levelPoints ?? 0);
  bool get storeEnabled => balance?.storeEnabled ?? true;

  ClubBalanceState copyWith({
    ClubStatus? status,
    ClubBalance? Function()? balance,
    bool? pro,
    ClubElsaFailureType? Function()? failure,
    int? levelUpId,
    int? earnedId,
    int? lastEarned,
  }) => ClubBalanceState(
    status: status ?? this.status,
    balance: balance != null ? balance() : this.balance,
    pro: pro ?? this.pro,
    failure: failure != null ? failure() : this.failure,
    levelUpId: levelUpId ?? this.levelUpId,
    earnedId: earnedId ?? this.earnedId,
    lastEarned: lastEarned ?? this.lastEarned,
  );
}
