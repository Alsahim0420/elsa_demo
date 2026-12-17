part of 'product_bloc.dart';

sealed class ProductEvent {
  const ProductEvent();
}

/// [product] si ya se conoce (del catálogo): se muestra mientras llega.
final class ProductStarted extends ProductEvent {
  const ProductStarted(this.id, {this.product});
  final String id;
  final Product? product;
}

final class ProductSizeSelected extends ProductEvent {
  const ProductSizeSelected(this.size);
  final String size;
}

final class ProductAddRequested extends ProductEvent {
  const ProductAddRequested();
}
