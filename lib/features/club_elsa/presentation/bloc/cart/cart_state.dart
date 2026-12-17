part of 'cart_bloc.dart';

final class CartState {
  const CartState({
    this.status = ClubStatus.initial,
    this.cart = Cart.empty,
    this.usePoints = true,
    this.quote,
    this.paying = false,
    this.order,
    this.orderId = 0,
    this.notice,
    this.noticeId = 0,
    this.failure,
  });

  final ClubStatus status;
  final Cart cart;
  final bool usePoints;

  /// Previsualización (o la cotización del servidor si cambió el precio).
  final PointsQuote? quote;
  final bool paying;

  /// Pedido que dejó el último pago (pagado, pendiente o por pagar).
  final Order? order;
  final int orderId;

  /// Aviso de una sola vez (precio cambió, sin puntos, pasarela…).
  final ClubElsaFailureType? notice;
  final int noticeId;
  final ClubElsaFailureType? failure;

  CartState copyWith({
    ClubStatus? status,
    Cart? cart,
    bool? usePoints,
    PointsQuote? quote,
    bool? paying,
    Order? Function()? order,
    int? orderId,
    ClubElsaFailureType? Function()? notice,
    int? noticeId,
    ClubElsaFailureType? Function()? failure,
  }) => CartState(
    status: status ?? this.status,
    cart: cart ?? this.cart,
    usePoints: usePoints ?? this.usePoints,
    quote: quote ?? this.quote,
    paying: paying ?? this.paying,
    order: order != null ? order() : this.order,
    orderId: orderId ?? this.orderId,
    notice: notice != null ? notice() : this.notice,
    noticeId: noticeId ?? this.noticeId,
    failure: failure != null ? failure() : this.failure,
  );
}
