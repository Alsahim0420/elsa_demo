import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../goals/domain/usecases/start_premium.dart';
import '../../../domain/entities/club.dart';
import '../../../domain/entities/club_content.dart';
import '../../../domain/entities/club_failure.dart';
import '../../../domain/entities/club_member.dart';
import '../../../domain/usecases/answer_join_request.dart';
import '../../../domain/usecases/cancel_join_request.dart';
import '../../../domain/usecases/change_member_role.dart';
import '../../../domain/usecases/delete_club.dart';
import '../../../domain/usecases/invite_to_club.dart';
import '../../../domain/usecases/join_club.dart';
import '../../../domain/usecases/join_club_challenge.dart';
import '../../../domain/usecases/leave_club.dart';
import '../../../domain/usecases/remove_club_member.dart';
import '../../../domain/usecases/set_attendance.dart';

part 'club_actions_event.dart';
part 'club_actions_state.dart';

/// Lo que se hace sobre un club desde cualquier pantalla. El cambio llega a
/// las listas por los cambios del repositorio (optimista); aquí solo queda
/// el aviso: éxito, o error cuando se revirtió.
class ClubActionsBloc extends Bloc<ClubActionsEvent, ClubActionsState> {
  ClubActionsBloc({
    required this._join,
    required this._cancelRequest,
    required this._leave,
    required this._delete,
    required this._changeRole,
    required this._removeMember,
    required this._answerRequest,
    required this._invite,
    required this._setAttendance,
    required this._joinChallenge,
    required this._startPremium,
  }) : super(const ClubActionsState()) {
    on<ClubJoinRequested>((e, emit) => _onJoin(e.club, emit));
    on<ClubPremiumAccepted>((e, emit) async {
      if (await _startPremium(const NoParams()) is Ok) {
        await _onJoin(e.club, emit);
      } else {
        emit(state.notify(ClubNotice.actionFailed));
      }
    });
    on<ClubRequestCancelled>(
      (e, emit) => _run(
        emit,
        _cancelRequest(e.club.id),
        done: ClubNotice.requestCancelled,
      ),
    );
    on<ClubLeft>(
      (e, emit) =>
          _run(emit, _leave(e.club), done: ClubNotice.left, name: e.club.name),
    );
    on<ClubDeleted>(
      (e, emit) => _run(emit, _delete(e.club), done: ClubNotice.deleted),
    );
    on<ClubRoleChanged>(
      (e, emit) => _run(
        emit,
        _changeRole(MemberRoleParams(e.club, e.member, e.role)),
        done: e.role == ClubRole.admin
            ? ClubNotice.madeAdmin
            : ClubNotice.madeMember,
        name: e.member.person.name,
      ),
    );
    on<ClubMemberRemoved>(
      (e, emit) => _run(
        emit,
        _removeMember(MemberParams(e.club, e.member)),
        done: ClubNotice.memberRemoved,
        name: e.member.person.name,
      ),
    );
    on<ClubRequestAnswered>(
      (e, emit) => _run(
        emit,
        _answerRequest(
          AnswerRequestParams(e.club, e.request, accept: e.accept),
        ),
        done: e.accept
            ? ClubNotice.requestAccepted
            : ClubNotice.requestRejected,
        name: e.request.person.name,
      ),
    );
    on<ClubInviteRequested>((e, emit) async {
      emit(switch (await _invite(e.club)) {
        Ok(:final value) => state.notify(ClubNotice.invited, link: value.link),
        Err(:final failure) => state.notify(_notice(failure)),
      });
    });
    on<ClubEventAnswered>(
      (e, emit) =>
          _run(emit, _setAttendance(AttendanceParams(e.event, e.value))),
    );
    on<ClubChallengeJoined>(
      (e, emit) => _run(emit, _joinChallenge(e.challenge)),
    );
  }

  final JoinClub _join;
  final CancelJoinRequest _cancelRequest;
  final LeaveClub _leave;
  final DeleteClub _delete;
  final ChangeMemberRole _changeRole;
  final RemoveClubMember _removeMember;
  final AnswerJoinRequest _answerRequest;
  final InviteToClub _invite;
  final SetAttendance _setAttendance;
  final JoinClubChallenge _joinChallenge;
  final StartPremium _startPremium;

  /// Al pedir entrada a uno privado no hay aviso: la pantalla del club ya
  /// dice que el administrador debe aprobarla.
  Future<void> _onJoin(Club club, Emitter<ClubActionsState> emit) async {
    switch (await _join(club)) {
      case Ok():
        if (!club.isPrivate) {
          emit(state.notify(ClubNotice.joined, name: club.name));
        }
      case Err(:final failure):
        emit(state.notify(_notice(failure), name: club.name, club: club));
    }
  }

  static ClubNotice _notice(Object failure) => switch (failure) {
    ClubFailure(type: ClubFailureType.offline) => ClubNotice.offline,
    ClubFailure(type: ClubFailureType.planLimit) => ClubNotice.planLimit,
    ClubFailure(type: ClubFailureType.soleAdmin) => ClubNotice.soleAdmin,
    ClubFailure(type: ClubFailureType.forbidden) => ClubNotice.forbidden,
    _ => ClubNotice.actionFailed,
  };

  Future<void> _run(
    Emitter<ClubActionsState> emit,
    Future<Result<void>> action, {
    ClubNotice? done,
    String name = '',
  }) async {
    final r = await action;
    final notice = r is Err<void> ? _notice(r.failure) : done;
    if (notice != null) emit(state.notify(notice, name: name));
  }
}
