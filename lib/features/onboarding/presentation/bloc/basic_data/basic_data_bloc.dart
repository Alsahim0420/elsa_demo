import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../domain/entities/basic_profile.dart';
import '../../../domain/usecases/save_basic_profile.dart';
import '../../../domain/usecases/watch_onboarding.dart';
import '../../../domain/validators/onboarding_validators.dart';

part 'basic_data_event.dart';
part 'basic_data_state.dart';

/// Puerta «Datos básicos»: solo pide lo que falta.
class BasicDataBloc extends Bloc<BasicDataEvent, BasicDataState> {
  BasicDataBloc({
    required this._saveBasicProfile,
    required WatchOnboarding watchOnboarding,
    DateTime Function() now = DateTime.now,
  }) : super(
         BasicDataState.from(
           watchOnboarding.current?.basicProfile ?? const BasicProfile(),
           today: now(),
         ),
       ) {
    on<BasicDataBirthDateChanged>(
      (e, emit) => emit(state.copyWith(birthDate: e.text, failure: () => null)),
    );
    on<BasicDataSexChanged>(
      (e, emit) => emit(state.copyWith(sex: e.sex, failure: () => null)),
    );
    on<BasicDataWeightChanged>(
      (e, emit) => emit(state.copyWith(weight: e.text, failure: () => null)),
    );
    on<BasicDataHeightChanged>(
      (e, emit) => emit(state.copyWith(height: e.text, failure: () => null)),
    );
    on<BasicDataLevelChanged>(
      (e, emit) => emit(state.copyWith(level: e.level, failure: () => null)),
    );
    on<BasicDataSubmitted>(_onSubmitted);
  }

  final SaveBasicProfile _saveBasicProfile;

  Future<void> _onSubmitted(
    BasicDataSubmitted e,
    Emitter<BasicDataState> emit,
  ) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;
    emit(state.copyWith(status: BasicDataStatus.saving, failure: () => null));
    final result = await _saveBasicProfile(state.toProfile());
    emit(switch (result) {
      Ok() => state.copyWith(status: BasicDataStatus.saved),
      Err(:final failure) => state.copyWith(
        status: BasicDataStatus.failure,
        failure: () => failure,
      ),
    });
  }
}
