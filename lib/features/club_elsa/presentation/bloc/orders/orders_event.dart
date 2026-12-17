part of 'orders_bloc.dart';

sealed class OrdersEvent {
  const OrdersEvent();
}

final class OrdersStarted extends OrdersEvent {
  const OrdersStarted();
}

final class _OrderChanged extends OrdersEvent {
  const _OrderChanged(this.order);
  final Order order;
}
