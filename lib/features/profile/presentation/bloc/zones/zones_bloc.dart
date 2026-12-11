import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/profile.dart';
import '../../../domain/services/zone_calculator.dart';
import '../../../domain/usecases/get_profile.dart';
import '../../../domain/usecases/reset_zones.dart';
import '../../../domain/usecases/save_zones.dart';
import '../../../domain/validators/profile_validators.dart';
import '../profile_form_status.dart';

part 'zones_event.dart';
part 'zones_state.dart';

/// Zonas de entrenamiento (PER-012): por deporte y métrica. Al editar se
/// cambia el umbral (las zonas se recalculan) o el final de cada zona
/// (propuesto); «Restablecer estimadas» vuelve a lo que estima ELSA.
class ZonesBloc extends Bloc<ZonesEvent, ZonesState> {
  ZonesBloc({
    required this._getProfile,
    required this._saveZones,
    required this._resetZones,
    DateTime Function()? now,
  }) : super(ZonesState(today: (now ?? DateTime.now)())) {
    on<ZonesStarted>(_onStarted);
    on<ZonesSportChanged>(
      (e, emit) => emit(state.copyWith(sport: e.sport, editing: false)),
    );
    on<ZonesMetricChanged>(
      (e, emit) => emit(state.copyWith(metric: e.metric, editing: false)),
    );
    on<ZonesEditStarted>(_onEdit);
    on<ZonesThresholdChanged>(_onThreshold);
    on<ZonesEndChanged>(_onEnd);
    on<ZonesSubmitted>(_onSubmitted);
    on<ZonesResetConfirmed>(_onReset);
  }

  final GetProfile _getProfile;
  final SaveZones _saveZones;
  final ResetZones _resetZones;

  Future<void> _onStarted(ZonesStarted e, Emitter<ZonesState> emit) async {
    emit(
      state.copyWith(
        status: ProfileFormStatus.loading,
        sport: e.sport,
        metric: e.metric,
      ),
    );
    switch (await _getProfile(const NoParams())) {
      case Ok(:final value):
        emit(state.copyWith(status: ProfileFormStatus.ready, all: value.zones));
      case Err():
        emit(state.copyWith(status: ProfileFormStatus.loadFailed));
    }
  }

  static List<String> _ends(List<ZoneRange> zones) => [
    for (final z in zones.take(zones.length - 1)) '${z.to}',
  ];

  void _onEdit(ZonesEditStarted e, Emitter<ZonesState> emit) {
    final set = state.set;
    if (set == null) return;
    emit(
      state.copyWith(
        editing: true,
        showErrors: false,
        thresholdText: '${set.threshold}',
        endTexts: _ends(set.zones),
      ),
    );
  }

  void _onThreshold(ZonesThresholdChanged e, Emitter<ZonesState> emit) {
    final valid = ProfileValidators.threshold(e.text, state.metric) == null;
    emit(
      state.copyWith(
        thresholdText: e.text,
        endTexts: valid
            ? _ends(
                ZoneCalculator.calculate(
                  state.metric,
                  int.parse(e.text.trim()),
                ),
              )
            : null,
      ),
    );
  }

  void _onEnd(ZonesEndChanged e, Emitter<ZonesState> emit) => emit(
    state.copyWith(
      endTexts: [
        for (var i = 0; i < state.endTexts.length; i++)
          i == e.index ? e.text : state.endTexts[i],
      ],
    ),
  );

  Future<void> _onSubmitted(ZonesSubmitted e, Emitter<ZonesState> emit) async {
    if (!state.editing || state.isSaving) return;
    if (!state.isValid) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: ProfileFormStatus.saving));
    final result = await _saveZones(
      SaveZonesParams(
        sport: state.sport,
        metric: state.metric,
        threshold: int.parse(state.thresholdText.trim()),
        zones: state.zones,
      ),
    );
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: ProfileFormStatus.saved,
            all: state.all.put(value),
            editing: false,
          ),
        );
      case Err():
        emit(
          state.copyWith(
            status: ProfileFormStatus.ready,
            saveFailedId: state.saveFailedId + 1,
          ),
        );
    }
  }

  Future<void> _onReset(ZonesResetConfirmed e, Emitter<ZonesState> emit) async {
    if (state.isSaving) return;
    emit(state.copyWith(status: ProfileFormStatus.saving));
    switch (await _resetZones(ZoneKey(state.sport, state.metric))) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: ProfileFormStatus.ready,
            all: state.all.put(value),
            editing: false,
            resetId: state.resetId + 1,
          ),
        );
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
