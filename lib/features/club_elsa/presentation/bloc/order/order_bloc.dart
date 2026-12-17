import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/club_elsa_change.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/entities/club_store.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../../../domain/validators/club_elsa_validators.dart';
import '../club_status.dart';

part 'order_event.dart';
part 'order_state.dart';

/// Un pedido (CLB-017): pagar lo que quedó por pagar, cancelar y pedir la
/// devolución (formulario en `/tienda/pedido/devolucion`). Una acción a la
/// vez.
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  OrderBloc({
    required this._getOrder,
    required this._pay,
    required this._cancel,
    required this._requestReturn,
    required WatchClubElsa watch,
  }) : super(const OrderState()) {
    on<OrderStarted>(_onStarted);
    on<OrderPayRequested>(_onPay);
    on<OrderCancelRequested>(_onCancel);
    on<OrderReturnReasonChanged>(
      (e, emit) =>
          emit(state.copyWith(reason: () => e.reason, reasonError: () => null)),
    );
    on<OrderReturnDetailChanged>(
      (e, emit) =>
          emit(state.copyWith(detail: e.detail, detailError: () => null)),
    );
    on<OrderReturnSubmitted>(_onReturn);
    on<_OrderChanged>((e, emit) => emit(state.copyWith(order: () => e.order)));
    _subscription = watch().listen((c) {
      if (c is ClubOrderUpdated && c.order.id == state.order?.id) {
        add(_OrderChanged(c.order));
      }
    });
  }

  final GetOrder _getOrder;
  final PayOrder _pay;
  final CancelOrder _cancel;
  final RequestReturn _requestReturn;
  late final StreamSubscription<ClubElsaChange> _subscription;

  Future<void> _onStarted(OrderStarted e, Emitter<OrderState> emit) async {
    final known = e.order;
    emit(
      state.copyWith(
        status: known != null ? ClubStatus.ready : ClubStatus.loading,
        order: () => known,
      ),
    );
    final r = await _getOrder(e.id);
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(status: ClubStatus.ready, order: () => value));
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

  Future<void> _act(
    Emitter<OrderState> emit,
    OrderAction action,
    Future<Result<Order>> Function(Order o) run,
  ) async {
    final o = state.order;
    if (o == null || state.busy != null) return;
    emit(state.copyWith(busy: () => action));
    final r = await run(o);
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            busy: () => null,
            order: () => value,
            done: () => action,
            doneId: state.doneId + 1,
            notice: () => null,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            busy: () => null,
            done: () => null,
            notice: () => failureTypeOf(failure),
            noticeId: state.noticeId + 1,
          ),
        );
    }
  }

  Future<void> _onPay(OrderPayRequested e, Emitter<OrderState> emit) =>
      _act(emit, OrderAction.pay, _pay.call);

  Future<void> _onCancel(OrderCancelRequested e, Emitter<OrderState> emit) =>
      _act(emit, OrderAction.cancel, _cancel.call);

  Future<void> _onReturn(
    OrderReturnSubmitted e,
    Emitter<OrderState> emit,
  ) async {
    final reasonError = ClubElsaValidators.reason(state.reason);
    final detailError = ClubElsaValidators.detail(state.reason, state.detail);
    if (reasonError != null || detailError != null) {
      emit(
        state.copyWith(
          reasonError: () => reasonError,
          detailError: () => detailError,
        ),
      );
      return;
    }
    await _act(
      emit,
      OrderAction.requestReturn,
      (o) =>
          _requestReturn(ReturnParams(o, state.reason, detail: state.detail)),
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
