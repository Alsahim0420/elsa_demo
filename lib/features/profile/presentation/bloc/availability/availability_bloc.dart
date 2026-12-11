import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/profile.dart';
import '../../../domain/services/units.dart';
import '../../../domain/usecases/get_profile.dart';
import '../../../domain/usecases/update_availability.dart';
import '../../../domain/validators/profile_validators.dart';
import '../profile_form_status.dart';

part 'availability_event.dart';
part 'availability_state.dart';

/// Disponibilidad semanal (PER-013): franjas y horas máximas por día. El
/// plan la usa para repartir las sesiones.
class AvailabilityBloc extends Bloc<AvailabilityEvent, AvailabilityState> {
  AvailabilityBloc({required this._getProfile, required this._update})
    : super(const AvailabilityState()) {
    on<AvailabilityStarted>(_onStarted);
    on<AvailabilitySlotToggled>(_onSlot);
    on<AvailabilityHoursChanged>(_onHours);
    on<AvailabilitySubmitted>(_onSubmitted);
  }

  final GetProfile _getProfile;
  final UpdateAvailability _update;

  Future<void> _onStarted(
    AvailabilityStarted e,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(state.copyWith(status: ProfileFormStatus.loading));
    switch (await _getProfile(const NoParams())) {
      case Ok(:final value):
        final days = [for (final d in value.availability.days) DayForm.of(d)];
        emit(
          state.copyWith(
            status: ProfileFormStatus.ready,
            initial: days,
            days: days,
          ),
        );
      case Err():
        emit(state.copyWith(status: ProfileFormStatus.loadFailed));
    }
  }

  void _put(Emitter<AvailabilityState> emit, int day, DayForm value) => emit(
    state.copyWith(
      days: [
        for (var i = 0; i < state.days.length; i++)
          i == day ? value : state.days[i],
      ],
    ),
  );

  void _onSlot(AvailabilitySlotToggled e, Emitter<AvailabilityState> emit) {
    final d = state.days[e.day];
    final slots = {...d.slots};
    if (!slots.remove(e.slot)) slots.add(e.slot);
    _put(emit, e.day, d.copyWith(slots: slots));
  }

  void _onHours(AvailabilityHoursChanged e, Emitter<AvailabilityState> emit) =>
      _put(emit, e.day, state.days[e.day].copyWith(hours: e.hours));

  Future<void> _onSubmitted(
    AvailabilitySubmitted e,
    Emitter<AvailabilityState> emit,
  ) async {
    if (state.isSaving || state.days.isEmpty) return;
    if (!state.isValid) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: ProfileFormStatus.saving));
    final days = state.days;
    final value = WeeklyAvailability([for (final d in days) d.toEntity()]);
    switch (await _update(value)) {
      case Ok():
        emit(state.copyWith(status: ProfileFormStatus.saved, initial: days));
      case Err():
        emit(
          state.copyWith(
            status: ProfileFormStatus.ready,
            saveFailedId: state.saveFailedId + 1,
          ),
        );
    }
  }
}
