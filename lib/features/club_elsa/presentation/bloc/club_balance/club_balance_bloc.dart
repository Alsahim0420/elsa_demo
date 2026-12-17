import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../billing/domain/usecases/billing_usecases.dart';
import '../../../../challenges/domain/entities/challenge_change.dart';
import '../../../../challenges/domain/usecases/watch_challenges.dart';
import '../../../../events/domain/entities/event_change.dart';
import '../../../../events/domain/usecases/watch_events.dart';
import '../../../../goals/domain/entities/session.dart';
import '../../../../goals/domain/usecases/watch_session_changes.dart';
import '../../../../integrations/domain/usecases/watch_new_activities.dart';
import '../../../domain/entities/club_elsa.dart';
import '../../../domain/entities/club_elsa_change.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/repositories/club_elsa_repository.dart';
import '../../../domain/services/club_elsa_rules.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../club_status.dart';

part 'club_balance_event.dart';
part 'club_balance_state.dart';

/// Único para toda la app: saldo, nivel y plan del Club (pestaña Club,
/// Inicio y Mi Perfil). Cuando otra función avisa algo que puede dar puntos
/// (sesión hecha, actividad nueva, reto cumplido, asistencia a un evento)
/// pide el saldo al servidor: la app nunca suma puntos por su cuenta.
class ClubBalanceBloc extends Bloc<ClubBalanceEvent, ClubBalanceState> {
  ClubBalanceBloc({
    required this._getBalance,
    required this._sync,
    required WatchClubElsa watch,
    required ClubPlan plan,
    required WatchSessionChanges watchSessions,
    required WatchNewActivities watchActivities,
    required WatchChallenges watchChallenges,
    required WatchEvents watchEvents,
    Clock? now,
  }) : _now = now ?? DateTime.now,
       super(ClubBalanceState(pro: plan.pro)) {
    on<ClubBalanceStarted>(_onStarted);
    on<_BalanceArrived>(_onBalance);
    on<_PlanChanged>((e, emit) => emit(state.copyWith(pro: e.pro)));
    on<_Earned>(_onEarned);
    final current = watch.balance;
    if (current != null) add(_BalanceArrived(current));
    _subscriptions = [
      watch().listen((c) {
        if (c is ClubBalanceChanged) add(_BalanceArrived(c.balance));
      }),
      plan.watch().listen((p) => add(_PlanChanged(p))),
      watchSessions().listen((s) {
        if (s.status == SessionStatus.done) {
          add(_Earned(EarnSource.session, s.id));
        }
      }),
      watchActivities().listen((a) => add(_Earned(EarnSource.activity, a.id))),
      watchChallenges().listen((c) {
        if (c is ChallengeUpdated && c.challenge.isReached) {
          add(_Earned(EarnSource.challenge, c.challenge.id));
        }
      }),
      watchEvents().listen((c) {
        if (c is EventUpdated && c.event.my.checkedInAt != null) {
          add(_Earned(EarnSource.event, c.event.id));
        }
      }),
    ];
  }

  final GetClubBalance _getBalance;
  final SyncClubBalance _sync;
  final Clock _now;
  late final List<StreamSubscription<Object?>> _subscriptions;

  /// Ya avisados en esta sesión: no se pide dos veces por lo mismo.
  final Set<String> _sent = {};

  Future<void> _onStarted(
    ClubBalanceStarted e,
    Emitter<ClubBalanceState> emit,
  ) async {
    if (state.balance == null || e.retry) {
      emit(state.copyWith(status: ClubStatus.loading));
    }
    final r = await _getBalance(const NoParams());
    if (r case Err(:final failure)) {
      emit(
        state.copyWith(
          status: state.balance == null ? ClubStatus.failure : ClubStatus.ready,
          failure: () => failureTypeOf(failure),
        ),
      );
    }
  }

  void _onBalance(_BalanceArrived e, Emitter<ClubBalanceState> emit) {
    final before = state.balance;
    final b = e.balance;
    final levelUp =
        before != null &&
        LevelRules.of(b.levelPoints).number >
            LevelRules.of(before.levelPoints).number;
    final gained = before == null ? 0 : b.levelPoints - before.levelPoints;
    emit(
      state.copyWith(
        status: ClubStatus.ready,
        balance: () => b,
        failure: () => null,
        levelUpId: levelUp ? state.levelUpId + 1 : null,
        earnedId: gained > 0 ? state.earnedId + 1 : null,
        lastEarned: gained > 0 ? gained : null,
      ),
    );
  }

  Future<void> _onEarned(_Earned e, Emitter<ClubBalanceState> emit) async {
    if (!_sent.add('${e.source.name}/${e.id}')) return;
    await _sync((e.source, e.id));
  }

  DateTime get now => _now();

  @override
  Future<void> close() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    return super.close();
  }
}
