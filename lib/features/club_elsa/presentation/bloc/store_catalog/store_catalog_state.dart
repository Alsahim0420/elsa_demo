part of 'store_catalog_bloc.dart';

final class StoreCatalogState {
  const StoreCatalogState({
    this.status = ClubStatus.initial,
    this.category,
    this.products = const [],
    this.cartCount = 0,
    this.failure,
  });

  final ClubStatus status;
  final ProductCategory? category;
  final List<Product> products;
  final int cartCount;
  final ClubElsaFailureType? failure;

  StoreCatalogState copyWith({
    ClubStatus? status,
    ProductCategory? Function()? category,
    List<Product>? products,
    int? cartCount,
    ClubElsaFailureType? Function()? failure,
  }) => StoreCatalogState(
    status: status ?? this.status,
    category: category != null ? category() : this.category,
    products: products ?? this.products,
    cartCount: cartCount ?? this.cartCount,
    failure: failure != null ? failure() : this.failure,
  );
}
