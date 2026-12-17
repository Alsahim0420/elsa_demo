import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/club_elsa_change.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/entities/club_store.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../club_status.dart';

part 'orders_event.dart';
part 'orders_state.dart';

/// Mis pedidos (CLB-017). Se actualiza con cada pedido que cambia.
class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc({required this._getOrders, required WatchClubElsa watch})
    : super(const OrdersState()) {
    on<OrdersStarted>(_onStarted);
    on<_OrderChanged>(_onChanged);
    _subscription = watch().listen((c) {
      if (c is ClubOrderUpdated) add(_OrderChanged(c.order));
    });
  }

  final GetOrders _getOrders;
  late final StreamSubscription<ClubElsaChange> _subscription;

  Future<void> _onStarted(OrdersStarted e, Emitter<OrdersState> emit) async {
    emit(state.copyWith(status: ClubStatus.loading));
    final r = await _getOrders(const NoParams());
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(status: ClubStatus.ready, orders: value));
      case Err(:final failure):
        emit(
          state.copyWith(
            status: ClubStatus.failure,
            failure: () => failureTypeOf(failure),
          ),
        );
    }
  }

  void _onChanged(_OrderChanged e, Emitter<OrdersState> emit) {
    final o = e.order;
    final i = state.orders.indexWhere((x) => x.id == o.id);
    emit(
      state.copyWith(
        orders: i < 0
            ? [o, ...state.orders]
            : [for (final x in state.orders) x.id == o.id ? o : x],
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
