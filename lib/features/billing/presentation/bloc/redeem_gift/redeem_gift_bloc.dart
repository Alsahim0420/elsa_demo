import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/billing_failure.dart';
import '../../../domain/usecases/billing_usecases.dart';

part 'redeem_gift_event.dart';
part 'redeem_gift_state.dart';

/// Canjear un código de regalo (PAG-005).
class RedeemGiftBloc extends Bloc<RedeemGiftEvent, RedeemGiftState> {
  RedeemGiftBloc({required this._redeem}) : super(const RedeemGiftState()) {
    on<RedeemGiftCodeChanged>(
      (e, emit) => emit(state.copyWith(code: e.code, failure: () => null)),
    );
    on<RedeemGiftSubmitted>(_onSubmitted);
  }

  final RedeemGift _redeem;

  Future<void> _onSubmitted(
    RedeemGiftSubmitted e,
    Emitter<RedeemGiftState> emit,
  ) async {
    if (state.busy || state.code.trim().isEmpty) return;
    emit(state.copyWith(busy: true, failure: () => null));
    final r = await _redeem(state.code);
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(busy: false, until: () => value));
      case Err(:final failure):
        emit(
          state.copyWith(
            busy: false,
            failure: () => failure is BillingFailure
                ? failure.type
                : BillingFailureType.unknown,
          ),
        );
    }
  }
}
