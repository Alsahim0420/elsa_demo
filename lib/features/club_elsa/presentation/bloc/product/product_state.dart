part of 'product_bloc.dart';

final class ProductState {
  const ProductState({
    this.status = ClubStatus.initial,
    this.product,
    this.size,
    this.sizeError,
    this.adding = false,
    this.addedId = 0,
    this.failure,
    this.failureId = 0,
  });

  final ClubStatus status;
  final Product? product;
  final String? size;
  final ClubFieldError? sizeError;
  final bool adding;

  /// Sube al agregar: la pantalla avisa y ofrece el carrito.
  final int addedId;
  final ClubElsaFailureType? failure;
  final int failureId;

  ProductState copyWith({
    ClubStatus? status,
    Product? Function()? product,
    String? Function()? size,
    ClubFieldError? Function()? sizeError,
    bool? adding,
    int? addedId,
    ClubElsaFailureType? Function()? failure,
    int? failureId,
  }) => ProductState(
    status: status ?? this.status,
    product: product != null ? product() : this.product,
    size: size != null ? size() : this.size,
    sizeError: sizeError != null ? sizeError() : this.sizeError,
    adding: adding ?? this.adding,
    addedId: addedId ?? this.addedId,
    failure: failure != null ? failure() : this.failure,
    failureId: failureId ?? this.failureId,
  );
}
