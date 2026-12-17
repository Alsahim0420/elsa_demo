part of 'order_bloc.dart';

sealed class OrderEvent {
  const OrderEvent();
}

final class OrderStarted extends OrderEvent {
  const OrderStarted(this.id, {this.order});
  final String id;
  final Order? order;
}

/// «Pagar en la web» de un pedido por pagar.
final class OrderPayRequested extends OrderEvent {
  const OrderPayRequested();
}

/// Cancelar, ya confirmado: los puntos reservados vuelven.
final class OrderCancelRequested extends OrderEvent {
  const OrderCancelRequested();
}

final class OrderReturnReasonChanged extends OrderEvent {
  const OrderReturnReasonChanged(this.reason);
  final ReturnReason reason;
}

final class OrderReturnDetailChanged extends OrderEvent {
  const OrderReturnDetailChanged(this.detail);
  final String detail;
}

/// «Enviar solicitud», ya confirmado.
final class OrderReturnSubmitted extends OrderEvent {
  const OrderReturnSubmitted();
}

final class _OrderChanged extends OrderEvent {
  const _OrderChanged(this.order);
  final Order order;
}
