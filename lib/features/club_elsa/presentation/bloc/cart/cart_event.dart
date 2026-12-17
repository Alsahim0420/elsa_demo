part of 'cart_bloc.dart';

sealed class CartEvent {
  const CartEvent();
}

final class CartStarted extends CartEvent {
  const CartStarted();
}

final class CartUsePointsToggled extends CartEvent {
  const CartUsePointsToggled(this.value);
  final bool value;
}

final class CartLineRemoved extends CartEvent {
  const CartLineRemoved(this.lineId);
  final String lineId;
}

/// «Vaciar carrito», ya confirmado.
final class CartCleared extends CartEvent {
  const CartCleared();
}

/// «Pagar»: cotiza en el servidor, crea el pedido y abre la pasarela.
final class CartPayRequested extends CartEvent {
  const CartPayRequested();
}

final class _CartArrived extends CartEvent {
  const _CartArrived(this.cart);
  final Cart cart;
}

final class _BalanceChanged extends CartEvent {
  const _BalanceChanged();
}
