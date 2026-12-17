import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/entities/club_store.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../../../domain/validators/club_elsa_validators.dart';
import '../club_status.dart';

part 'product_event.dart';
part 'product_state.dart';

/// Detalle del producto (CLB-015): talla y «Agregar al carrito». Un
/// segundo toque mientras se agrega no hace nada.
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc({required this._getProduct, required this._addToCart})
    : super(const ProductState()) {
    on<ProductStarted>(_onStarted);
    on<ProductSizeSelected>(
      (e, emit) =>
          emit(state.copyWith(size: () => e.size, sizeError: () => null)),
    );
    on<ProductAddRequested>(_onAdd);
  }

  final GetProduct _getProduct;
  final AddToCart _addToCart;

  Future<void> _onStarted(ProductStarted e, Emitter<ProductState> emit) async {
    final known = e.product;
    if (known != null) {
      emit(state.copyWith(status: ClubStatus.ready, product: () => known));
    } else {
      emit(state.copyWith(status: ClubStatus.loading));
    }
    final r = await _getProduct(e.id);
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(status: ClubStatus.ready, product: () => value));
      case Err(:final failure) when known == null:
        emit(
          state.copyWith(
            status: ClubStatus.failure,
            failure: () => failureTypeOf(failure),
          ),
        );
      case Err():
        break;
    }
  }

  Future<void> _onAdd(ProductAddRequested e, Emitter<ProductState> emit) async {
    final p = state.product;
    if (p == null || state.adding) return;
    final error = ClubElsaValidators.size(p, state.size);
    if (error != null) {
      emit(state.copyWith(sizeError: () => error));
      return;
    }
    emit(state.copyWith(adding: true));
    final r = await _addToCart((p, state.size));
    switch (r) {
      case Ok():
        emit(state.copyWith(adding: false, addedId: state.addedId + 1));
      case Err(:final failure):
        emit(
          state.copyWith(
            adding: false,
            failure: () => failureTypeOf(failure),
            failureId: state.failureId + 1,
          ),
        );
    }
  }
}
