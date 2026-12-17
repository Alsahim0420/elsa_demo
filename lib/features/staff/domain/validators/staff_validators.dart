import '../../../auth/domain/validators/auth_validators.dart';
import '../entities/staff.dart';
import '../services/staff_permissions.dart';

/// Errores de los formularios de staff. Presentación los traduce a textos.
enum StaffFieldError {
  emailEmpty,
  emailInvalid,
  roleMissing,
  roleNotAllowed,
  codeEmpty,
  codeInvalid,
  messageEmpty,
  messageTooLong,
}

/// Reglas puras de validación (sin Flutter).
abstract final class StaffValidators {
  /// Largo máximo de un aviso al equipo.
  static const int maxAnnouncement = 280;

  /// Código de invitación: «ELSA-» y 4 a 8 letras o números (propuesto).
  static final RegExp _code = RegExp(r'^ELSA-[A-Z0-9]{4,8}$');

  /// El mismo formato de correo que al crear la cuenta.
  static StaffFieldError? email(String value) =>
      switch (AuthValidators.email(value)) {
        null => null,
        ValidationError.emailEmpty => StaffFieldError.emailEmpty,
        _ => StaffFieldError.emailInvalid,
      };

  /// Un rol elegido y que [me] pueda dar.
  static StaffFieldError? role(StaffRole? role, StaffAssignment me) {
    if (role == null) return StaffFieldError.roleMissing;
    if (!StaffPermissions.canInvite(me, role)) {
      return StaffFieldError.roleNotAllowed;
    }
    return null;
  }

  /// El código como lo escribe la persona (con espacios o minúsculas).
  static String normalizeCode(String value) =>
      value.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');

  static StaffFieldError? code(String value) {
    final v = normalizeCode(value);
    if (v.isEmpty) return StaffFieldError.codeEmpty;
    if (!_code.hasMatch(v)) return StaffFieldError.codeInvalid;
    return null;
  }

  static StaffFieldError? announcement(String value) {
    final v = value.trim();
    if (v.isEmpty) return StaffFieldError.messageEmpty;
    if (v.length > maxAnnouncement) return StaffFieldError.messageTooLong;
    return null;
  }
}
