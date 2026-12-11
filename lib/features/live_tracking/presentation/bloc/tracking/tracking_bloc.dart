import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/live_tracking.dart';
import '../../../domain/entities/tracking_failure.dart';
import '../../../domain/usecases/tracking_usecases.dart';
import '../../../domain/validators/tracking_validators.dart';

part 'tracking_event.dart';
part 'tracking_state.dart';

/// Compartir mi ubicación (ACT-007) y seguimiento activo (ACT-008).
class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  TrackingBloc({
    required this._loadSetup,
    required this._startTracking,
    required this._stopTracking,
    required this._openSettings,
  }) : super(const TrackingState()) {
    on<TrackingStarted>(_onStarted);
    on<TrackingContactToggled>(_onContactToggled);
    on<TrackingOtherNumberChanged>(
      (e, emit) => emit(state.copyWith(otherNumber: e.value)),
    );
    on<TrackingAcceptPressed>(_onAccept);
    on<TrackingReplaceConfirmed>((e, emit) => _start(emit, replace: true));
    on<TrackingSettingsRequested>(_onSettings);
    on<TrackingStopPressed>(_onStop);
  }

  final LoadTrackingSetup _loadSetup;
  final StartTracking _startTracking;
  final StopTracking _stopTracking;
  final OpenLocationSettings _openSettings;

  Future<void> _onStarted(
    TrackingStarted e,
    Emitter<TrackingState> emit,
  ) async {
    emit(state.copyWith(status: TrackingStatus.loading));
    switch (await _loadSetup(const NoParams())) {
      case Ok(:final value):
        emit(
          state.copyWith(
            contacts: value.contacts,
            tracking: () => value.active,
            status: value.active == null
                ? TrackingStatus.setup
                : TrackingStatus.sharing,
          ),
        );
      case Err():
        emit(state.copyWith(status: TrackingStatus.failure));
    }
  }

  void _onContactToggled(
    TrackingContactToggled e,
    Emitter<TrackingState> emit,
  ) {
    final selected = {...state.selected};
    if (!selected.remove(e.contactId)) selected.add(e.contactId);
    emit(state.copyWith(selected: selected));
  }

  Future<void> _onAccept(
    TrackingAcceptPressed e,
    Emitter<TrackingState> emit,
  ) async {
    if (state.isBusy) return;
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;
    await _start(emit);
  }

  void _notify(
    Emitter<TrackingState> emit,
    TrackingNotice notice,
    TrackingStatus status,
  ) => emit(
    state.copyWith(
      status: status,
      notice: notice,
      noticeId: state.noticeId + 1,
    ),
  );

  Future<void> _start(
    Emitter<TrackingState> emit, {
    bool replace = false,
  }) async {
    emit(state.copyWith(status: TrackingStatus.starting));
    final result = await _startTracking(
      StartTrackingParams(
        contacts: state.selectedContacts,
        otherPhone: state.otherNumber,
        replace: replace,
      ),
    );
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(status: TrackingStatus.sharing, tracking: () => value),
        );
      case Err(
        failure: TrackingFailure(type: TrackingFailureType.alreadyActive),
      ):
        _notify(emit, TrackingNotice.alreadyActive, TrackingStatus.setup);
      case Err(
        failure: TrackingFailure(
          type: TrackingFailureType.locationPermissionMissing,
        ),
      ):
        emit(state.copyWith(status: TrackingStatus.permissionMissing));
      case Err():
        _notify(emit, TrackingNotice.startFailed, TrackingStatus.setup);
    }
  }

  /// Vuelve de Ajustes: si ya hay permiso, empieza lo que se aceptó.
  Future<void> _onSettings(
    TrackingSettingsRequested e,
    Emitter<TrackingState> emit,
  ) async {
    if (await _openSettings()) await _start(emit);
  }

  Future<void> _onStop(
    TrackingStopPressed e,
    Emitter<TrackingState> emit,
  ) async {
    final tracking = state.tracking;
    if (tracking == null || state.isBusy) return;
    emit(state.copyWith(status: TrackingStatus.stopping));
    switch (await _stopTracking(tracking.id)) {
      case Ok():
        emit(
          state.copyWith(
            tracking: () => null,
            showErrors: false,
            notice: TrackingNotice.stopped,
            noticeId: state.noticeId + 1,
            status: TrackingStatus.setup,
          ),
        );
      case Err():
        _notify(emit, TrackingNotice.stopFailed, TrackingStatus.sharing);
    }
  }
}
