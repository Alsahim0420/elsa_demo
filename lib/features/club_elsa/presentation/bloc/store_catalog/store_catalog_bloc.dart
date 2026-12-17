import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/club_elsa_change.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/entities/club_store.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../club_status.dart';

part 'store_catalog_event.dart';
part 'store_catalog_state.dart';

/// Catálogo de la tienda (CLB-015) con el conteo del carrito.
class StoreCatalogBloc extends Bloc<StoreCatalogEvent, StoreCatalogState> {
  StoreCatalogBloc({
    required this._getCatalog,
    required this._getCart,
    required WatchClubElsa watch,
  }) : super(const StoreCatalogState()) {
    on<StoreCatalogStarted>(_onStarted);
    on<StoreCategoryChanged>(_onCategory);
    on<_CartChanged>((e, emit) => emit(state.copyWith(cartCount: e.count)));
    _subscription = watch().listen((c) {
      if (c is ClubCartChanged) add(_CartChanged(c.cart.count));
    });
  }

  final GetCatalog _getCatalog;
  final GetCart _getCart;
  late final StreamSubscription<ClubElsaChange> _subscription;

  Future<void> _onStarted(
    StoreCatalogStarted e,
    Emitter<StoreCatalogState> emit,
  ) async {
    unawaited(_getCart(const NoParams()));
    await _load(emit);
  }

  Future<void> _onCategory(
    StoreCategoryChanged e,
    Emitter<StoreCatalogState> emit,
  ) async {
    if (e.category == state.category) return;
    emit(state.copyWith(category: () => e.category));
    await _load(emit);
  }

  Future<void> _load(Emitter<StoreCatalogState> emit) async {
    final category = state.category;
    emit(state.copyWith(status: ClubStatus.loading));
    final r = await _getCatalog(category);
    if (category != state.category) return;
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(status: ClubStatus.ready, products: value));
      case Err(:final failure):
        emit(
          state.copyWith(
            status: ClubStatus.failure,
            failure: () => failureTypeOf(failure),
          ),
        );
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
