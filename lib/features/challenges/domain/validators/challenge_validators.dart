import '../../../clubs/domain/validators/club_validators.dart';
import '../entities/challenge.dart';
import '../services/challenge_period.dart';
import '../services/challenge_permissions.dart';

enum ChallengeFieldError {
  empty,
  tooLong,
  invalidDate,
  pastDate,
  endBeforeStart,
  invalidNumber,

  /// Ya empezó: el inicio no se mueve.
  startLocked,

  /// Ya empezó: el final solo se alarga.
  endShortened,
}

/// Reglas del formulario de un reto (CLUB-031). Las de fecha y número son
/// las de clubes.
abstract final class ChallengeValidators {
  static const maxDescription = ClubValidators.maxDescription;

  static ChallengeFieldError? _of(ClubFieldError? e) => switch (e) {
    null => null,
    ClubFieldError.empty => ChallengeFieldError.empty,
    ClubFieldError.tooLong => ChallengeFieldError.tooLong,
    ClubFieldError.pastDate => ChallengeFieldError.pastDate,
    ClubFieldError.endBeforeStart => ChallengeFieldError.endBeforeStart,
    ClubFieldError.invalidNumber => ChallengeFieldError.invalidNumber,
    _ => ChallengeFieldError.invalidDate,
  };

  static ChallengeFieldError? description(String v) =>
      _of(ClubValidators.description(v));
  static ChallengeFieldError? goal(String v) => _of(ClubValidators.goal(v));

  /// [editing]: el reto que se edita.
  static ChallengeFieldError? range(
    String v,
    DateTime now, {
    Challenge? editing,
  }) {
    final e = _of(ClubValidators.range(v, now));
    if (e != null ||
        editing == null ||
        ChallengePermissions.canEditGoal(editing, now)) {
      return e;
    }
    final (start, end) = parseRange(v)!;
    if (start != ChallengePeriod.day(editing.start)) {
      return ChallengeFieldError.startLocked;
    }
    return end.isBefore(ChallengePeriod.day(editing.end))
        ? ChallengeFieldError.endShortened
        : null;
  }

  static (DateTime, DateTime)? parseRange(String v) =>
      ClubValidators.parseRange(v);
  static int? parseGoal(String v) => ClubValidators.parseGoal(v);
}
