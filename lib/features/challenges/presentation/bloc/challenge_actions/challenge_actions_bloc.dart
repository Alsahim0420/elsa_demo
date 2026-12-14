import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../clubs/domain/entities/club.dart';
import '../../../domain/entities/challenge.dart';
import '../../../domain/entities/challenge_failure.dart';
import '../../../domain/usecases/close_challenge.dart';
import '../../../domain/usecases/enroll_club.dart';
import '../../../domain/usecases/join_challenge.dart';
import '../../../domain/usecases/leave_challenge.dart';

part 'challenge_actions_event.dart';
part 'challenge_actions_state.dart';

/// Lo que se hace sobre un reto desde cualquier pantalla. El cambio llega
/// por los cambios del repositorio (optimista); aquí solo queda el aviso:
/// éxito, o error cuando se revirtió.
class ChallengeActionsBloc
    extends Bloc<ChallengeActionsEvent, ChallengeActionsState> {
  ChallengeActionsBloc({
    required this._join,
    required this._leave,
    required this._enroll,
    required this._close,
  }) : super(const ChallengeActionsState()) {
    on<ChallengeJoinRequested>(
      (e, emit) => _run(
        emit,
        _join(JoinChallengeParams(e.challenge, club: e.club)),
        ChallengeNotice.joined,
      ),
    );
    on<ChallengeLeft>(
      (e, emit) => _run(emit, _leave(e.challenge), ChallengeNotice.left),
    );
    on<ChallengeClubEnrolled>(
      (e, emit) => _run(
        emit,
        _enroll(EnrollClubParams(e.challenge, e.club)),
        ChallengeNotice.enrolled,
        name: e.club.name,
      ),
    );
    on<ChallengeCloseRequested>(
      (e, emit) => _run(
        emit,
        _close(CloseChallengeParams(e.challenge, e.club)),
        ChallengeNotice.closed,
      ),
    );
  }

  final JoinChallenge _join;
  final LeaveChallenge _leave;
  final EnrollClub _enroll;
  final CloseChallenge _close;

  static ChallengeNotice _notice(Object failure) => switch (failure) {
    ChallengeFailure(:final type) => switch (type) {
      ChallengeFailureType.offline => ChallengeNotice.offline,
      ChallengeFailureType.full => ChallengeNotice.full,
      ChallengeFailureType.closed => ChallengeNotice.over,
      ChallengeFailureType.forbidden => ChallengeNotice.forbidden,
      _ => ChallengeNotice.actionFailed,
    },
    _ => ChallengeNotice.actionFailed,
  };

  Future<void> _run(
    Emitter<ChallengeActionsState> emit,
    Future<Result<void>> action,
    ChallengeNotice done, {
    String name = '',
  }) async {
    final r = await action;
    emit(state.notify(r is Err<void> ? _notice(r.failure) : done, name: name));
  }
}
