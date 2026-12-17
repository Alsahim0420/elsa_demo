import '../../domain/entities/staff.dart';
import '../models/staff_models.dart';

/// Error del servidor de staff; el repositorio lo traduce a `StaffFailure`.
class StaffException implements Exception {
  const StaffException(this.code);

  static const offline = 'offline';
  static const failed = 'failed';
  static const notFound = 'not_found';

  /// Mi rol no lo permite (HTTP 403).
  static const forbidden = 'forbidden';
  static const lastAdmin = 'last_admin';
  static const self = 'self';
  static const alreadyMember = 'already_member';
  static const alreadyInvited = 'already_invited';
  static const inviteExpired = 'invite_expired';
  static const inviteUsed = 'invite_used';
  static const inviteDeclined = 'invite_declined';
  static const inviteRevoked = 'invite_revoked';

  final String code;

  @override
  String toString() => 'StaffException($code)';
}

/// Servidor de staff (contrato en docs/arquitectura.md · «Staff y roles»).
/// Lanza [StaffException]. [me] viaja solo para el simulador: el backend lo
/// toma de la sesión.
abstract interface class StaffRemoteDataSource {
  Future<List<StaffAssignmentModel>> fetchMine(StaffPersonModel me);
  Future<List<StaffInviteModel>> fetchMyInvites(StaffPersonModel me);

  Future<StaffMemberPageModel> fetchMembers(
    String scopeId,
    StaffPersonModel me, {
    String text = '',
    StaffRole? role,
    String? cursor,
  });
  Future<StaffMemberModel> fetchMember(String scopeId, String personId);
  Future<void> changeRole(
    String scopeId,
    String personId,
    StaffRole role,
    StaffPersonModel me,
  );
  Future<void> removeMember(
    String scopeId,
    String personId,
    StaffPersonModel me,
  );

  Future<StaffInvitePageModel> fetchInvites(String scopeId, {String? cursor});
  Future<StaffInviteModel> invite(
    String scopeId,
    String email,
    StaffRole role,
    StaffPersonModel me,
  );
  Future<StaffInviteModel> resendInvite(String inviteId);
  Future<void> revokeInvite(String inviteId);
  Future<StaffInviteModel> findInvite({String? id, String? code});
  Future<StaffAssignmentModel> acceptInvite(
    String inviteId,
    StaffPersonModel me,
  );
  Future<void> declineInvite(String inviteId);

  Future<List<StaffAthleteModel>> fetchAthletes(
    String scopeId, {
    String? coachId,
  });
  Future<void> setAthleteCoach(
    String scopeId,
    String athleteId,
    String? coachId,
  );

  Future<List<StaffMemberModel>> fetchDoorStaff(String eventId);
  Future<void> setDoorStaff(
    String scopeId,
    String eventId,
    List<String> personIds,
  );
  Future<void> postAnnouncement(String scopeId, String text);
}

/// Compartir la invitación fuera de la app. Hoy no hay paquete
/// (`share_plus`, por decidir): la app copia el enlace.
abstract interface class StaffInviteShare {
  /// `false` si no está disponible.
  Future<bool> share(String text);
}

class UnavailableStaffInviteShare implements StaffInviteShare {
  const UnavailableStaffInviteShare();

  @override
  Future<bool> share(String text) async => false;
}
