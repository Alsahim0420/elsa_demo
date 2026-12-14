import '../../../../core/error/failure.dart';
import '../../../clubs/domain/entities/club_failure.dart';

enum ChallengeFailureType {
  offline,
  loadFailed,
  saveFailed,

  /// Ya no existe o no lo puedo ver.
  notFound,

  /// Mi rol no permite esa acción.
  forbidden,

  /// Ya no queda cupo.
  full,

  /// Terminó o lo cerraron.
  closed,

  /// Formulario no válido (no sale de la app).
  invalid,

  /// Sin perfil cargado (sin sesión).
  notLoaded,
  unknown,
}

class ChallengeFailure extends Failure {
  const ChallengeFailure(this.type);

  /// Los permisos salen del club: si el club falla, el reto también.
  factory ChallengeFailure.of(Object failure) => switch (failure) {
    ChallengeFailure() => failure,
    ClubFailure(:final type) => ChallengeFailure(switch (type) {
      ClubFailureType.offline => ChallengeFailureType.offline,
      ClubFailureType.notFound => ChallengeFailureType.notFound,
      ClubFailureType.forbidden => ChallengeFailureType.forbidden,
      ClubFailureType.notLoaded => ChallengeFailureType.notLoaded,
      ClubFailureType.loadFailed => ChallengeFailureType.loadFailed,
      _ => ChallengeFailureType.saveFailed,
    }),
    _ => const ChallengeFailure(ChallengeFailureType.unknown),
  };

  final ChallengeFailureType type;

  @override
  bool operator ==(Object other) =>
      other is ChallengeFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'ChallengeFailure($type)';
}
