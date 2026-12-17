import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../entities/staff.dart';
import '../entities/staff_change.dart';

/// Staff y roles. Todo devuelve [Result] con `StaffFailure`. Los cambios
/// de rol, las salidas y las revocaciones son optimistas: se publican ya
/// en [changes] y, si el backend los rechaza, se publica lo de antes.
abstract interface class StaffRepository {
  Stream<StaffChange> get changes;

  /// Quién soy.
  PersonRef? get me;

  /// Lo último que se sabe de mis roles.
  List<StaffAssignment> get assignments;

  // ── Mis roles ─────────────────────────────────────────────────────────
  Future<Result<List<StaffAssignment>>> getMyAssignments();

  /// Invitaciones para mí que siguen pendientes.
  Future<Result<List<StaffInvite>>> getMyInvites();

  // ── Equipo ────────────────────────────────────────────────────────────
  Future<Result<CursorPage<StaffMember>>> getMembers(StaffMembersQuery query);
  Future<Result<StaffMember>> getMember(String scopeId, String personId);
  Future<Result<void>> changeRole(
    String scopeId,
    StaffMember member,
    StaffRole role,
  );
  Future<Result<void>> removeMember(String scopeId, StaffMember member);

  // ── Invitaciones ──────────────────────────────────────────────────────
  Future<Result<CursorPage<StaffInvite>>> getInvites(
    String scopeId, {
    String? cursor,
  });
  Future<Result<StaffInvite>> invite(String scopeId, StaffInviteDraft draft);
  Future<Result<StaffInvite>> resendInvite(StaffInvite invite);
  Future<Result<void>> revokeInvite(StaffInvite invite);

  /// Por id (notificación) o por código (enlace o escrito a mano).
  Future<Result<StaffInvite>> findInvite({String? id, String? code});
  Future<Result<StaffAssignment>> acceptInvite(StaffInvite invite);
  Future<Result<void>> declineInvite(StaffInvite invite);

  /// Compartir el enlace fuera de la app (hoy no disponible).
  Future<Result<void>> shareInvite(StaffInvite invite);

  // ── Deportistas a cargo ───────────────────────────────────────────────
  /// Los de [coachId]; con `null`, los que no tienen coach.
  Future<Result<List<StaffAthlete>>> getAthletes(
    String scopeId, {
    String? coachId,
  });
  Future<Result<void>> setAthleteCoach(
    String scopeId,
    StaffAthlete athlete,
    String? coachId,
  );

  // ── Puerta y avisos ───────────────────────────────────────────────────
  Future<Result<List<StaffMember>>> getDoorStaff(String eventId);
  Future<Result<void>> setDoorStaff(
    String scopeId,
    String eventId,
    List<StaffMember> members,
  );
  Future<Result<void>> postAnnouncement(String scopeId, String text);
}
