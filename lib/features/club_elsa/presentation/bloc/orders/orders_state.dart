part of 'orders_bloc.dart';

final class OrdersState {
  const OrdersState({
    this.status = ClubStatus.initial,
    this.orders = const [],
    this.failure,
  });

  final ClubStatus status;
  final List<Order> orders;
  final ClubElsaFailureType? failure;

  OrdersState copyWith({
    ClubStatus? status,
    List<Order>? orders,
    ClubElsaFailureType? Function()? failure,
  }) => OrdersState(
    status: status ?? this.status,
    orders: orders ?? this.orders,
    failure: failure != null ? failure() : this.failure,
  );
}
