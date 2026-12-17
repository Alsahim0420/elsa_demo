import 'club_elsa.dart';

/// Chips del catálogo (CLB-015). «Aliados» es propuesto.
enum ProductCategory { rides, runs, experiences, jersey, allies }

/// Producto de la tienda. Los precios los da el backend por plan; el
/// descuento de nivel (Pro) se aplica en los productos propios de ELSA.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.listPrice,
    required this.freemiumPrice,
    required this.proPrice,
    this.brand,
    this.description = '',
    this.margin,
    this.sizes = const [],
    this.stock = 1,
    this.physical = true,
  });

  final String id;
  final String name;
  final ProductCategory category;

  /// `null`: producto propio de ELSA.
  final Brand? brand;
  final String description;

  /// Precio de lista.
  final int listPrice;

  /// Precio por plan (aliados). En los propios, Freemium paga la lista y
  /// Pro recibe el descuento de su nivel.
  final int freemiumPrice;
  final int proPrice;

  /// Margen de ELSA en productos propios (tope de puntos).
  final int? margin;
  final List<String> sizes;
  final int stock;

  /// Se envía a domicilio (jersey, gorras…). Las rodadas y experiencias no.
  final bool physical;

  bool get own => brand == null;
  bool get soldOut => stock <= 0;
}

/// Una línea del carrito.
class CartLine {
  const CartLine({
    required this.id,
    required this.product,
    this.size,
    this.quantity = 1,
  });

  final String id;
  final Product product;
  final String? size;
  final int quantity;
}

/// Carrito (vive en el servidor; la app lo pide y lo muestra).
class Cart {
  const Cart({this.lines = const []});

  static const empty = Cart();

  final List<CartLine> lines;

  bool get isEmpty => lines.isEmpty;
  int get count => lines.fold(0, (a, l) => a + l.quantity);
}

/// Previsualización (regla pura) o cotización (servidor) de una compra.
class PointsQuote {
  const PointsQuote({
    required this.subtotal,
    required this.pointsCap,
    required this.pointsUsed,
    this.brandPointsUsed = 0,
    this.blocked,
  });

  /// Con el descuento de nivel o el precio del plan.
  final int subtotal;

  /// Tope de puntos en esta compra.
  final int pointsCap;

  /// Puntos generales usados.
  final int pointsUsed;

  /// Puntos de marca usados (se gastan antes que los generales).
  final int brandPointsUsed;

  /// Por qué no se pueden usar puntos.
  final RedeemBlock? blocked;

  int get totalPoints => pointsUsed + brandPointsUsed;

  /// Lo que queda por pagar en dinero.
  int get money => subtotal - totalPoints * PriceConstants.pointValue;
}

/// Constantes del programa (CLB-031, versión 3).
abstract final class PriceConstants {
  /// 1 punto = $10.
  static const pointValue = 10;
}

/// Por qué no se pueden canjear puntos.
enum RedeemBlock {
  /// Hay que llegar al nivel 2.
  level,

  /// Menos de 1.000 puntos para gastar.
  minimum,

  /// La tienda aún no está activa.
  storeDisabled,
}

/// Estados de un pedido (CLB-017).
enum OrderStatus {
  /// Puntos reservados, falta pagar (30 minutos).
  awaitingPayment,

  /// La pasarela aún no confirma.
  paymentPending,
  paymentRejected,
  paid,
  shipped,
  delivered,
  returnRequested,
  returned,
  cancelled,
}

/// Motivo de la devolución (CLB-017).
enum ReturnReason { sizeDoesNotFit, defective, other }

class OrderLine {
  const OrderLine({
    required this.name,
    required this.listPrice,
    required this.price,
    this.size,
    this.brand,
    this.discountPercent = 0,
  });

  final String name;
  final String? size;
  final Brand? brand;
  final int listPrice;

  /// Lo que costó (con descuento).
  final int price;
  final int discountPercent;
}

class Order {
  const Order({
    required this.id,
    required this.number,
    required this.lines,
    required this.status,
    required this.createdAt,
    required this.subtotal,
    this.pointsUsed = 0,
    this.money = 0,
    this.reference,
    this.reservedUntil,
    this.paidAt,
    this.shippedAt,
    this.carrier,
    this.tracking,
    this.estimatedAt,
    this.deliveredAt,
    this.returnReason,
    this.returnRequestedAt,
  });

  final String id;

  /// «1058».
  final String number;
  final List<OrderLine> lines;
  final OrderStatus status;
  final DateTime createdAt;
  final int subtotal;
  final int pointsUsed;

  /// Lo pagado (o por pagar) en dinero con Wompi.
  final int money;

  /// Referencia de pago para la pasarela.
  final String? reference;

  /// Los puntos quedan reservados hasta aquí.
  final DateTime? reservedUntil;
  final DateTime? paidAt;
  final DateTime? shippedAt;

  /// Quién envía («Medivari»).
  final String? carrier;
  final String? tracking;
  final DateTime? estimatedAt;
  final DateTime? deliveredAt;
  final ReturnReason? returnReason;
  final DateTime? returnRequestedAt;

  String get title => lines.isEmpty ? number : lines.first.name;
}
