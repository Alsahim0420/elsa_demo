import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/push_permission.dart';
import '../../../domain/usecases/push.dart';

part 'notification_permission_event.dart';
part 'notification_permission_state.dart';

/// «Activar notificaciones» (NOT-001) y la fila de Preferencias: pide el
/// permiso del sistema una vez; si se niega, explica cómo activarlo sin
/// volver a pedirlo.
class NotificationPermissionBloc
    extends Bloc<NotificationPermissionEvent, NotificationPermissionState> {
  NotificationPermissionBloc({required this._get, required this._request})
    : super(const NotificationPermissionState()) {
    on<PermissionStarted>(_onStarted);
    on<PermissionRequested>(_onRequested);
  }

  final GetPushPermission _get;
  final RequestPushPermission _request;

  Future<void> _onStarted(
    PermissionStarted e,
    Emitter<NotificationPermissionState> emit,
  ) async {
    if (await _get(const NoParams()) case Ok(:final value)) {
      emit(state.copyWith(permission: value));
    }
  }

  Future<void> _onRequested(
    PermissionRequested e,
    Emitter<NotificationPermissionState> emit,
  ) async {
    if (state.requesting) return;
    emit(state.copyWith(requesting: true));
    final value = switch (await _request(const NoParams())) {
      Ok(:final value) => value,
      Err() => PushPermission.denied,
    };
    emit(
      state.copyWith(
        requesting: false,
        permission: value,
        failed: value != PushPermission.granted,
        resultId: state.resultId + 1,
      ),
    );
  }
}
