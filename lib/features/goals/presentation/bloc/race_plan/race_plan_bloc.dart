import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../billing/domain/entities/entitlements.dart';
import '../../../../billing/domain/entities/pro_feature.dart';
import '../../../../billing/domain/usecases/billing_usecases.dart';
import '../../../domain/entities/race_plan.dart';
import '../../../domain/usecases/change_race_date.dart';
import '../../../domain/usecases/get_race_plan.dart';
import '../../../domain/usecases/regenerate_race_plan.dart';
import '../../../domain/validators/goal_validators.dart';

part 'race_plan_event.dart';
part 'race_plan_state.dart';

/// `OBJ-019/014 · Plan de carrera` (Pro) y `OBJ-020 · Vista previa`
/// (Freemium). Se desbloquea solo al llegar los derechos de Pro: táctica, hidratación, nutrición, regenerar y cambiar la fecha.
class RacePlanBloc extends Bloc<RacePlanEvent, RacePlanState> {
  RacePlanBloc({
    required this._getRacePlan,
    required HasEntitlement hasEntitlement,
    required WatchEntitlements watchEntitlements,
    required this._regenerateRacePlan,
    required this._changeRaceDate,
    DateTime Function() now = DateTime.now,
  }) : super(
         RacePlanState(
           today: now(),
           isPro: hasEntitlement.current.has(ProFeature.racePlans),
         ),
       ) {
    on<RacePlanStarted>(_onStarted);
    on<RacePlanTabChanged>((e, emit) => emit(state.copyWith(tab: e.tab)));
    on<RacePlanRegeneratePressed>(_onRegenerate);
    on<RacePlanDateSubmitted>(_onDate);
    on<_EntitlementsChanged>(
      (e, emit) =>
          emit(state.copyWith(isPro: e.entitlements.has(ProFeature.racePlans))),
    );
    _entitlements = watchEntitlements().listen(
      (e) => add(_EntitlementsChanged(e)),
    );
  }

  late final StreamSubscription<Entitlements> _entitlements;

  final GetRacePlan _getRacePlan;
  final RegenerateRacePlan _regenerateRacePlan;
  final ChangeRaceDate _changeRaceDate;

  Future<void> _onStarted(
    RacePlanStarted e,
    Emitter<RacePlanState> emit,
  ) async {
    emit(
      state.copyWith(
        goalId: e.goalId,
        status: RacePlanStatus.loading,
        failure: () => null,
      ),
    );
    final plan = await _getRacePlan(e.goalId);
    emit(switch (plan) {
      Ok(:final value) => state.copyWith(
        status: RacePlanStatus.ready,
        plan: () => value,
      ),
      Err(:final failure) => state.copyWith(
        status: RacePlanStatus.failure,
        failure: () => failure,
      ),
    });
  }

  Future<void> _run(
    RacePlanAction action,
    Emitter<RacePlanState> emit,
    Future<Result<RacePlan>> Function() call,
  ) async {
    emit(state.copyWith(action: action, failure: () => null));
    final result = await call();
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        action: RacePlanAction.none,
        plan: () => value,
      ),
      Err(:final failure) => state.copyWith(
        action: RacePlanAction.none,
        failure: () => failure,
      ),
    });
  }

  Future<void> _onRegenerate(
    RacePlanRegeneratePressed e,
    Emitter<RacePlanState> emit,
  ) => _run(
    RacePlanAction.regenerating,
    emit,
    () => _regenerateRacePlan(state.goalId),
  );

  Future<void> _onDate(
    RacePlanDateSubmitted e,
    Emitter<RacePlanState> emit,
  ) async {
    if (GoalValidators.raceDate(e.date, today: state.today) != null) return;
    await _run(
      RacePlanAction.changingDate,
      emit,
      () => _changeRaceDate(ChangeRaceDateParams(state.goalId, e.date)),
    );
  }

  @override
  Future<void> close() async {
    await _entitlements.cancel();
    return super.close();
  }
}
