import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../billing/domain/entities/entitlements.dart';
import '../../../../billing/domain/usecases/billing_usecases.dart';
import '../../../domain/entities/goal_failure.dart';
import '../../../domain/entities/session.dart';
import '../../../domain/usecases/get_session.dart';
import '../../../domain/usecases/mark_session_done.dart';
import '../../../domain/usecases/reschedule_session.dart';
import '../../../domain/usecases/send_session_to_device.dart';
import '../../../domain/usecases/skip_session.dart';
import '../../../domain/usecases/undo_session_done.dart';
import '../../../domain/validators/goal_validators.dart';

part 'session_detail_event.dart';
part 'session_detail_state.dart';

/// `OBJ-010/009 · Detalle de la sesión` (planeada, hecha o saltada), con
/// `OBJ-011 · Reprogramar`. Mover y enviar piden Pro: se desbloquean solos
/// al llegar los derechos.
class SessionDetailBloc extends Bloc<SessionDetailEvent, SessionDetailState> {
  SessionDetailBloc({
    required this._getSession,
    required HasEntitlement hasEntitlement,
    required WatchEntitlements watchEntitlements,
    required this._markSessionDone,
    required this._undoSessionDone,
    required this._skipSession,
    required this._rescheduleSession,
    required this._sendSessionToDevice,
    DateTime Function() now = DateTime.now,
  }) : _now = now,
       super(
         SessionDetailState(now: now(), isPro: hasEntitlement.current.pro),
       ) {
    on<SessionDetailStarted>(_onStarted);
    on<SessionModeChanged>((e, emit) => emit(state.copyWith(mode: e.mode)));
    on<SessionMarkDonePressed>(
      (e, emit) => _update(
        emit,
        SessionAction.marking,
        SessionNotice.markedDone,
        () => _markSessionDone(state.sessionId),
      ),
    );
    on<SessionSkipPressed>(
      (e, emit) => _update(
        emit,
        SessionAction.skipping,
        SessionNotice.skipped,
        () => _skipSession(state.sessionId),
      ),
    );
    on<SessionUndoPressed>(
      (e, emit) => _update(
        emit,
        SessionAction.undoing,
        SessionNotice.undone,
        () => _undoSessionDone(state.sessionId),
      ),
    );
    on<SessionRescheduleSubmitted>(_onReschedule);
    on<SessionSendPressed>(_onSend);
    on<_EntitlementsChanged>(
      (e, emit) => emit(state.copyWith(isPro: e.entitlements.pro)),
    );
    _entitlements = watchEntitlements().listen(
      (e) => add(_EntitlementsChanged(e)),
    );
  }

  late final StreamSubscription<Entitlements> _entitlements;

  final GetSession _getSession;
  final MarkSessionDone _markSessionDone;
  final UndoSessionDone _undoSessionDone;
  final SkipSession _skipSession;
  final RescheduleSession _rescheduleSession;
  final SendSessionToDevice _sendSessionToDevice;
  final DateTime Function() _now;

  Future<void> _onStarted(
    SessionDetailStarted e,
    Emitter<SessionDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        sessionId: e.sessionId,
        status: SessionDetailStatus.loading,
        failure: () => null,
      ),
    );
    final session = await _getSession(e.sessionId);
    emit(switch (session) {
      Ok(:final value) => state.copyWith(
        status: SessionDetailStatus.ready,
        session: () => value,
        mode: value.modes.first,
      ),
      Err(:final failure) => state.copyWith(
        status: SessionDetailStatus.failure,
        failure: () => failure,
      ),
    });
  }

  /// Ejecuta [call] y avisa con [notice] si sale bien.
  Future<void> _update(
    Emitter<SessionDetailState> emit,
    SessionAction action,
    SessionNotice notice,
    Future<Result<PlannedSession>> Function() call,
  ) async {
    emit(state.copyWith(action: action, failure: () => null));
    final result = await call();
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        action: SessionAction.none,
        session: () => value,
        now: _now(),
        notice: notice,
        noticeId: state.noticeId + 1,
      ),
      Err(:final failure) => state.copyWith(
        action: SessionAction.none,
        failure: () => failure,
      ),
    });
  }

  Future<void> _onReschedule(
    SessionRescheduleSubmitted e,
    Emitter<SessionDetailState> emit,
  ) async {
    final date = e.date;
    if (GoalValidators.day(date) != null || date == null) return;
    await _update(
      emit,
      SessionAction.moving,
      SessionNotice.moved,
      () => _rescheduleSession(RescheduleSessionParams(state.sessionId, date)),
    );
  }

  Future<void> _onSend(
    SessionSendPressed e,
    Emitter<SessionDetailState> emit,
  ) async {
    emit(state.copyWith(action: SessionAction.sending, failure: () => null));
    final result = await _sendSessionToDevice(
      SendSessionParams(state.sessionId, state.mode),
    );
    emit(switch (result) {
      Ok() => state.copyWith(
        action: SessionAction.none,
        notice: SessionNotice.sent,
        noticeId: state.noticeId + 1,
      ),
      Err(failure: GoalFailure(type: GoalFailureType.premiumRequired)) =>
        state.copyWith(
          action: SessionAction.none,
          failure: () => const GoalFailure(GoalFailureType.premiumRequired),
        ),
      Err() => state.copyWith(
        action: SessionAction.none,
        notice: SessionNotice.sendFailed,
        noticeId: state.noticeId + 1,
      ),
    });
  }

  @override
  Future<void> close() async {
    await _entitlements.cancel();
    return super.close();
  }
}
