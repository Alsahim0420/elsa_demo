part of 'redeem_gift_bloc.dart';

final class RedeemGiftState {
  const RedeemGiftState({
    this.code = '',
    this.busy = false,
    this.failure,
    this.until,
  });

  final String code;
  final bool busy;
  final BillingFailureType? failure;

  /// Canjeado: Pro hasta esta fecha.
  final DateTime? until;

  RedeemGiftState copyWith({
    String? code,
    bool? busy,
    BillingFailureType? Function()? failure,
    DateTime? Function()? until,
  }) => RedeemGiftState(
    code: code ?? this.code,
    busy: busy ?? this.busy,
    failure: failure != null ? failure() : this.failure,
    until: until != null ? until() : this.until,
  );
}
