part of 'notification_permission_bloc.dart';

final class NotificationPermissionState {
  const NotificationPermissionState({
    this.permission = PushPermission.notDetermined,
    this.requesting = false,
    this.failed = false,
    this.resultId = 0,
  });

  final PushPermission permission;
  final bool requesting;

  /// El último pedido no lo activó (NOT-001 · Error al activar).
  final bool failed;

  /// Cambia con cada respuesta del sistema.
  final int resultId;

  bool get granted => permission == PushPermission.granted;
  bool get denied => permission == PushPermission.denied;

  NotificationPermissionState copyWith({
    PushPermission? permission,
    bool? requesting,
    bool? failed,
    int? resultId,
  }) => NotificationPermissionState(
    permission: permission ?? this.permission,
    requesting: requesting ?? this.requesting,
    failed: failed ?? this.failed,
    resultId: resultId ?? this.resultId,
  );
}
