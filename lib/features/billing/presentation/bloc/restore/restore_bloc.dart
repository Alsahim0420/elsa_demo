import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/payment.dart';
import '../../../domain/usecases/billing_usecases.dart';

part 'restore_event.dart';
part 'restore_state.dart';

/// Restaurar suscripción de App Store o Google Play (PAG-017).
class RestoreBloc extends Bloc<RestoreEvent, RestoreState> {
  RestoreBloc({required this._restore}) : super(const RestoreState()) {
    on<RestoreRequested>(_onRequested);
  }

  final RestorePurchases _restore;

  Future<void> _onRequested(
    RestoreRequested e,
    Emitter<RestoreState> emit,
  ) async {
    if (state.status == RestoreStatus.running) return;
    emit(const RestoreState(status: RestoreStatus.running));
    final r = await _restore(const NoParams());
    emit(
      RestoreState(
        status: switch (r) {
          Ok(value: RestoreOutcome.restored) => RestoreStatus.restored,
          Ok() => RestoreStatus.nothing,
          Err() => RestoreStatus.failure,
        },
      ),
    );
  }
}
