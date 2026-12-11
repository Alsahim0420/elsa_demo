import '../../../../core/error/failure.dart';

enum TrackingFailureType {
  /// Ya hay otro seguimiento activo («Ya tienes un seguimiento activo»).
  alreadyActive,

  /// Falta el permiso de ubicación en segundo plano.
  locationPermissionMissing,
  loadFailed,
  startFailed,
  stopFailed,
}

class TrackingFailure extends Failure {
  const TrackingFailure(this.type);

  final TrackingFailureType type;

  @override
  bool operator ==(Object other) =>
      other is TrackingFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'TrackingFailure($type)';
}
