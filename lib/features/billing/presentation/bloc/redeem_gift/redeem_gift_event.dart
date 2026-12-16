part of 'redeem_gift_bloc.dart';

sealed class RedeemGiftEvent {
  const RedeemGiftEvent();
}

final class RedeemGiftCodeChanged extends RedeemGiftEvent {
  const RedeemGiftCodeChanged(this.code);
  final String code;
}

final class RedeemGiftSubmitted extends RedeemGiftEvent {
  const RedeemGiftSubmitted();
}
