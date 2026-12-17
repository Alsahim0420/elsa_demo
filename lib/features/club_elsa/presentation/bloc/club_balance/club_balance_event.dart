part of 'club_balance_bloc.dart';

sealed class ClubBalanceEvent {
  const ClubBalanceEvent();
}

/// Pide el saldo al servidor (al entrar al Club, deslizar o reintentar).
final class ClubBalanceStarted extends ClubBalanceEvent {
  const ClubBalanceStarted({this.retry = false});
  final bool retry;
}

final class _BalanceArrived extends ClubBalanceEvent {
  const _BalanceArrived(this.balance);
  final ClubBalance balance;
}

final class _PlanChanged extends ClubBalanceEvent {
  const _PlanChanged(this.pro);
  final bool pro;
}

final class _Earned extends ClubBalanceEvent {
  const _Earned(this.source, this.id);
  final EarnSource source;
  final String id;
}
