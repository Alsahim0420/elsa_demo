import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/race_plan.dart';
import '../../../domain/entities/subscription.dart';
import '../../../domain/usecases/change_race_date.dart';
import '../../../domain/usecases/get_race_plan.dart';
import '../../../domain/usecases/get_subscription_tier.dart';
import '../../../domain/usecases/regenerate_race_plan.dart';
import '../../../domain/usecases/start_premium.dart';
import '../../../domain/validators/goal_validators.dart';

part 'race_plan_event.dart';
part 'race_plan_state.dart';

/// `OBJ-019/014 · Plan de carrera` (Premium) y `OBJ-020 · Vista previa`
/// (Free): táctica, hidratación, nutrición, regenerar y cambiar la fecha.
class RacePlanBloc extends Bloc<RacePlanEvent, RacePlanState> {
  RacePlanBloc({
    required this._getRacePlan,
    required this._getSubscriptionTier,
    required this._regenerateRacePlan,
    required this._changeRaceDate,
    required this._startPremium,
    DateTime Function() now = DateTime.now,
  }) : super(RacePlanState(today: now())) {
    on<RacePlanStarted>(_onStarted);
    on<RacePlanTabChanged>((e, emit) => emit(state.copyWith(tab: e.tab)));
    on<RacePlanRegeneratePressed>(_onRegenerate);
    on<RacePlanDateSubmitted>(_onDate);
    on<RacePlanPremiumRequested>(_onPremium);
  }

  final GetRacePlan _getRacePlan;
  final GetSubscriptionTier _getSubscriptionTier;
  final RegenerateRacePlan _regenerateRacePlan;
  final ChangeRaceDate _changeRaceDate;
  final StartPremium _startPremium;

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
    final tier = await _getSubscriptionTier(const NoParams());
    emit(switch (plan) {
      Ok(:final value) => state.copyWith(
        status: RacePlanStatus.ready,
        plan: () => value,
        tier: tier.fold((t) => t, (_) => SubscriptionTier.free),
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

  Future<void> _onPremium(
    RacePlanPremiumRequested e,
    Emitter<RacePlanState> emit,
  ) async {
    emit(state.copyWith(action: RacePlanAction.upgrading));
    final result = await _startPremium(const NoParams());
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        action: RacePlanAction.none,
        tier: value,
      ),
      Err(:final failure) => state.copyWith(
        action: RacePlanAction.none,
        failure: () => failure,
      ),
    });
  }
}
