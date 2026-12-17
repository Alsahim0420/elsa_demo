import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/club_elsa_change.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/entities/club_store.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../club_status.dart';

part 'cart_event.dart';
part 'cart_state.dart';

/// Carrito (CLB-016). «Usar mis puntos» se previsualiza con la regla pura;
/// al pagar, el servidor confirma el precio: si cambió, se avisa y no se
/// paga. El pago no se repite con dos toques (lo cuida `CheckoutCart`).
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc({
    required this._getCart,
    required this._remove,
    required this._clear,
    required this._preview,
    required this._quote,
    required this._checkout,
    required WatchClubElsa watch,
  }) : super(const CartState()) {
    on<CartStarted>(_onStarted);
    on<CartUsePointsToggled>(_onToggle);
    on<CartLineRemoved>(_onRemove);
    on<CartCleared>(_onClear);
    on<CartPayRequested>(_onPay);
    on<_CartArrived>((e, emit) => _show(emit, e.cart));
    on<_BalanceChanged>((e, emit) => _show(emit, state.cart));
    _subscription = watch().listen((c) {
      switch (c) {
        case ClubCartChanged(:final cart):
          add(_CartArrived(cart));
        case ClubBalanceChanged():
          add(const _BalanceChanged());
        case ClubOrderUpdated():
          break;
      }
    });
  }

  final GetCart _getCart;
  final RemoveFromCart _remove;
  final ClearCart _clear;
  final PreviewPoints _preview;
  final QuoteCart _quote;
  final CheckoutCart _checkout;
  late final StreamSubscription<ClubElsaChange> _subscription;

  void _show(Emitter<CartState> emit, Cart cart) => emit(
    state.copyWith(
      cart: cart,
      quote: _preview(cart, usePoints: state.usePoints),
    ),
  );

  Future<void> _onStarted(CartStarted e, Emitter<CartState> emit) async {
    emit(state.copyWith(status: ClubStatus.loading));
    final r = await _getCart(const NoParams());
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(status: ClubStatus.ready));
        _show(emit, value);
      case Err(:final failure):
        emit(
          state.copyWith(
            status: ClubStatus.failure,
            failure: () => failureTypeOf(failure),
          ),
        );
    }
  }

  void _onToggle(CartUsePointsToggled e, Emitter<CartState> emit) {
    emit(
      state.copyWith(
        usePoints: e.value,
        quote: _preview(state.cart, usePoints: e.value),
      ),
    );
  }

  Future<void> _onRemove(CartLineRemoved e, Emitter<CartState> emit) async {
    final r = await _remove(e.lineId);
    if (r case Err(:final failure)) _notice(emit, failureTypeOf(failure));
  }

  Future<void> _onClear(CartCleared e, Emitter<CartState> emit) async {
    final r = await _clear(const NoParams());
    if (r case Err(:final failure)) _notice(emit, failureTypeOf(failure));
  }

  void _notice(Emitter<CartState> emit, ClubElsaFailureType t) => emit(
    state.copyWith(
      paying: false,
      notice: () => t,
      noticeId: state.noticeId + 1,
    ),
  );

  Future<void> _onPay(CartPayRequested e, Emitter<CartState> emit) async {
    if (state.paying || state.cart.isEmpty) return;
    final shown = state.quote;
    emit(state.copyWith(paying: true));
    final q = await _quote(state.usePoints);
    switch (q) {
      case Err(:final failure):
        _notice(emit, failureTypeOf(failure));
        return;
      case Ok(:final value) when shown == null || value.money != shown.money:
        // El servidor manda: se muestra su precio y se pide confirmar.
        emit(state.copyWith(quote: value));
        _notice(emit, ClubElsaFailureType.priceChanged);
        return;
      case Ok():
        break;
    }
    final r = await _checkout(q.value);
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            paying: false,
            order: () => value,
            orderId: state.orderId + 1,
            notice: () => null,
          ),
        );
      case Err(:final failure):
        if (failureTypeOf(failure) == ClubElsaFailureType.busy) return;
        _notice(emit, failureTypeOf(failure));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
