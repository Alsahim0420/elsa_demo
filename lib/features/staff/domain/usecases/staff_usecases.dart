import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/staff.dart';
import '../entities/staff_change.dart';
import '../entities/staff_failure.dart';
import '../repositories/staff_repository.dart';
import '../services/staff_permissions.dart';
import '../validators/staff_validators.dart';

Err<T> _fail<T>(StaffFailureType type) => Err(StaffFailure(type));

StaffFailureType _denial(StaffDenial d) => switch (d) {
  StaffDenial.self => StaffFailureType.self,
  StaffDenial.lastAdmin => StaffFailureType.lastAdmin,
  StaffDenial.notAllowed => StaffFailureType.noPermission,
};

/// Cambios del staff, quién soy y mis roles conocidos.
class WatchStaff {
  const WatchStaff(this._repository);
  final StaffRepository _repository;

  Stream<StaffChange> call() => _repository.changes;

  PersonRef? get me => _repository.me;

  List<StaffAssignment> get assignments => _repository.assignments;

  /// Mi rol en [scopeId], si lo tengo.
  StaffAssignment? assignmentFor(String scopeId) {
    for (final a in _repository.assignments) {
      if (a.scopeId == scopeId) return a;
    }
    return null;
  }
}

class GetMyStaff extends UseCase<List<StaffAssignment>, NoParams> {
  const GetMyStaff(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<List<StaffAssignment>>> call(NoParams params) =>
      _repository.getMyAssignments();
}

class GetMyStaffInvites extends UseCase<List<StaffInvite>, NoParams> {
  const GetMyStaffInvites(this._repository, this._now);
  final StaffRepository _repository;
  final DateTime Function() _now;

  /// Solo las que aún se pueden aceptar.
  @override
  Future<Result<List<StaffInvite>>> call(NoParams params) async {
    final r = await _repository.getMyInvites();
    return switch (r) {
      Ok(:final value) => Ok([
        for (final i in value)
          if (StaffInviteRules.validity(i, _now()) == InviteValidity.valid) i,
      ]),
      Err(:final failure) => Err(failure),
    };
  }
}

/// Cambiar de contexto: uno de mis ámbitos.
class SelectStaffScope extends UseCase<StaffAssignment, String> {
  const SelectStaffScope(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<StaffAssignment>> call(String scopeId) async {
    for (final a in _repository.assignments) {
      if (a.scopeId == scopeId) return Ok(a);
    }
    return _fail(StaffFailureType.notFound);
  }
}

class GetStaffMembers
    extends UseCase<CursorPage<StaffMember>, StaffMembersQuery> {
  const GetStaffMembers(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<CursorPage<StaffMember>>> call(StaffMembersQuery params) =>
      _repository.getMembers(params);
}

class StaffMemberParams {
  const StaffMemberParams(this.scopeId, this.personId);
  final String scopeId;
  final String personId;
}

class GetStaffMember extends UseCase<StaffMember, StaffMemberParams> {
  const GetStaffMember(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<StaffMember>> call(StaffMemberParams params) =>
      _repository.getMember(params.scopeId, params.personId);
}

class ChangeStaffRoleParams {
  const ChangeStaffRoleParams(this.me, this.member, this.role);
  final StaffAssignment me;
  final StaffMember member;
  final StaffRole role;
}

/// Cambia el rol de alguien. Las reglas (no a uno mismo, no dejar el
/// ámbito sin administrador, solo roles que uno puede dar) se miran antes de
/// llamar al backend, que vuelve a mirarlas.
class ChangeStaffRole extends UseCase<void, ChangeStaffRoleParams> {
  const ChangeStaffRole(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<void>> call(ChangeStaffRoleParams p) async {
    if (p.member.role == p.role) return const Ok(null);
    final denial = StaffPermissions.changeRoleDenial(
      p.me,
      p.member,
      myId: _repository.me?.id,
      to: p.role,
    );
    if (denial != null) return _fail(_denial(denial));
    return _repository.changeRole(p.me.scopeId, p.member, p.role);
  }
}

class StaffTargetParams {
  const StaffTargetParams(this.me, this.member);
  final StaffAssignment me;
  final StaffMember member;
}

class RemoveStaffMember extends UseCase<void, StaffTargetParams> {
  const RemoveStaffMember(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<void>> call(StaffTargetParams p) async {
    final denial = StaffPermissions.removeDenial(
      p.me,
      p.member,
      myId: _repository.me?.id,
    );
    if (denial != null) return _fail(_denial(denial));
    return _repository.removeMember(p.me.scopeId, p.member);
  }
}

class StaffInvitesParams {
  const StaffInvitesParams(this.scopeId, {this.cursor});
  final String scopeId;
  final String? cursor;
}

class GetStaffInvites
    extends UseCase<CursorPage<StaffInvite>, StaffInvitesParams> {
  const GetStaffInvites(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<CursorPage<StaffInvite>>> call(StaffInvitesParams p) =>
      _repository.getInvites(p.scopeId, cursor: p.cursor);
}

class InviteStaffParams {
  const InviteStaffParams(this.me, this.draft);
  final StaffAssignment me;
  final StaffInviteDraft draft;
}

/// Envía la invitación. El backend manda la notificación a quien tenga
/// cuenta con ese correo (y el correo, si no la tiene).
class InviteStaff extends UseCase<StaffInvite, InviteStaffParams> {
  const InviteStaff(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<StaffInvite>> call(InviteStaffParams p) async {
    if (!StaffPermissions.allows(p.me, StaffAction.invite)) {
      return _fail(StaffFailureType.noPermission);
    }
    if (StaffValidators.email(p.draft.email) != null) {
      return _fail(StaffFailureType.invalid);
    }
    if (StaffValidators.role(p.draft.role, p.me) != null) {
      return _fail(StaffFailureType.noPermission);
    }
    return _repository.invite(
      p.me.scopeId,
      StaffInviteDraft(email: p.draft.email.trim(), role: p.draft.role),
    );
  }
}

class ResendStaffInvite extends UseCase<StaffInvite, StaffInvite> {
  const ResendStaffInvite(this._repository, this._now);
  final StaffRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<StaffInvite>> call(StaffInvite invite) async {
    if (!StaffInviteRules.canResend(invite, _now())) {
      return _fail(_validityFailure(invite, _now()));
    }
    return _repository.resendInvite(invite);
  }
}

class RevokeStaffInvite extends UseCase<void, StaffInvite> {
  const RevokeStaffInvite(this._repository, this._now);
  final StaffRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<void>> call(StaffInvite invite) async {
    if (!StaffInviteRules.canRevoke(invite, _now())) {
      return _fail(_validityFailure(invite, _now()));
    }
    return _repository.revokeInvite(invite);
  }
}

StaffFailureType _validityFailure(StaffInvite i, DateTime now) =>
    switch (StaffInviteRules.validity(i, now)) {
      InviteValidity.expired => StaffFailureType.inviteExpired,
      InviteValidity.used => StaffFailureType.inviteUsed,
      InviteValidity.declined => StaffFailureType.inviteDeclined,
      InviteValidity.revoked => StaffFailureType.inviteRevoked,
      InviteValidity.valid => StaffFailureType.unknown,
    };

class FindInviteParams {
  const FindInviteParams({this.id, this.code});
  final String? id;
  final String? code;
}

class FindStaffInvite extends UseCase<StaffInvite, FindInviteParams> {
  const FindStaffInvite(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<StaffInvite>> call(FindInviteParams p) async {
    final code = p.code;
    if (p.id == null) {
      if (code == null || StaffValidators.code(code) != null) {
        return _fail(StaffFailureType.invalid);
      }
      return _repository.findInvite(code: StaffValidators.normalizeCode(code));
    }
    return _repository.findInvite(id: p.id);
  }
}

/// Acepta si sigue vigente (el backend lo vuelve a mirar).
class AcceptStaffInvite extends UseCase<StaffAssignment, StaffInvite> {
  const AcceptStaffInvite(this._repository, this._now);
  final StaffRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<StaffAssignment>> call(StaffInvite invite) async {
    if (StaffInviteRules.validity(invite, _now()) != InviteValidity.valid) {
      return _fail(_validityFailure(invite, _now()));
    }
    return _repository.acceptInvite(invite);
  }
}

class DeclineStaffInvite extends UseCase<void, StaffInvite> {
  const DeclineStaffInvite(this._repository, this._now);
  final StaffRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<void>> call(StaffInvite invite) async {
    if (StaffInviteRules.validity(invite, _now()) != InviteValidity.valid) {
      return _fail(_validityFailure(invite, _now()));
    }
    return _repository.declineInvite(invite);
  }
}

class ShareStaffInvite extends UseCase<void, StaffInvite> {
  const ShareStaffInvite(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<void>> call(StaffInvite invite) =>
      _repository.shareInvite(invite);
}

class StaffAthletesParams {
  const StaffAthletesParams(this.scopeId, {this.coachId});
  final String scopeId;

  /// `null`: sin coach.
  final String? coachId;
}

class GetStaffAthletes
    extends UseCase<List<StaffAthlete>, StaffAthletesParams> {
  const GetStaffAthletes(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<List<StaffAthlete>>> call(StaffAthletesParams p) =>
      _repository.getAthletes(p.scopeId, coachId: p.coachId);
}

class AthleteCoachParams {
  const AthleteCoachParams(this.me, this.athlete, this.coachId);
  final StaffAssignment me;
  final StaffAthlete athlete;

  /// `null`: quitarle el coach.
  final String? coachId;
}

/// Asigna o quita el coach de un deportista. El coach solo se asigna o
/// suelta los suyos; el administrador, a cualquier coach.
class SetAthleteCoach extends UseCase<void, AthleteCoachParams> {
  const SetAthleteCoach(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<void>> call(AthleteCoachParams p) async {
    if (!StaffPermissions.allows(p.me, StaffAction.manageAthletes)) {
      return _fail(StaffFailureType.noPermission);
    }
    final myId = _repository.me?.id;
    if (!StaffPermissions.assignsAnyCoach(p.me)) {
      final mine = p.coachId == myId || p.coachId == null;
      final wasMine = p.athlete.coachId == null || p.athlete.coachId == myId;
      if (!mine || !wasMine) return _fail(StaffFailureType.noPermission);
    }
    return _repository.setAthleteCoach(p.me.scopeId, p.athlete, p.coachId);
  }
}

class GetDoorStaff extends UseCase<List<StaffMember>, String> {
  const GetDoorStaff(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<List<StaffMember>>> call(String eventId) =>
      _repository.getDoorStaff(eventId);
}

class DoorStaffParams {
  const DoorStaffParams(this.me, this.eventId, this.members);
  final StaffAssignment me;
  final String eventId;
  final List<StaffMember> members;
}

/// Staff de puerta (STF-006): solo quien puede validar entradas.
class SetDoorStaff extends UseCase<void, DoorStaffParams> {
  const SetDoorStaff(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<void>> call(DoorStaffParams p) async {
    if (!StaffPermissions.allows(p.me, StaffAction.assignDoor)) {
      return _fail(StaffFailureType.noPermission);
    }
    final kind = p.me.scope.kind;
    if (p.members.any(
      (m) => !StaffPermissions.can(m.role, kind, StaffAction.checkIn),
    )) {
      return _fail(StaffFailureType.invalid);
    }
    return _repository.setDoorStaff(p.me.scopeId, p.eventId, p.members);
  }
}

class AnnouncementParams {
  const AnnouncementParams(this.me, this.text);
  final StaffAssignment me;
  final String text;
}

class PostStaffAnnouncement extends UseCase<void, AnnouncementParams> {
  const PostStaffAnnouncement(this._repository);
  final StaffRepository _repository;

  @override
  Future<Result<void>> call(AnnouncementParams p) async {
    if (!StaffPermissions.allows(p.me, StaffAction.postAnnouncement)) {
      return _fail(StaffFailureType.noPermission);
    }
    if (StaffValidators.announcement(p.text) != null) {
      return _fail(StaffFailureType.invalid);
    }
    return _repository.postAnnouncement(p.me.scopeId, p.text.trim());
  }
}
