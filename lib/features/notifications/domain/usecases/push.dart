import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/notification_destination.dart';
import '../entities/push_permission.dart';
import '../repositories/notifications_repository.dart';

class GetPushPermission extends UseCase<PushPermission, NoParams> {
  const GetPushPermission(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Result<PushPermission>> call(NoParams params) =>
      _repository.getPermission();
}

/// «Activar notificaciones» (NOT-001): pide el permiso del sistema y, si
/// se concede, registra el teléfono.
class RequestPushPermission extends UseCase<PushPermission, NoParams> {
  const RequestPushPermission(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Result<PushPermission>> call(NoParams params) async {
    final r = await _repository.requestPermission();
    if (r case Ok(value: PushPermission.granted)) {
      await _repository.registerDevice();
    }
    return r;
  }
}

/// Envía el token del teléfono (al abrir la app con el permiso dado).
class RegisterDevice extends UseCase<void, NoParams> {
  const RegisterDevice(this._repository);
  final NotificationsRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.registerDevice();
}

/// El destino tocado sin sesión: guardarlo y tomarlo (una sola vez)
/// después de entrar.
class PendingDestination {
  const PendingDestination(this._repository);
  final NotificationsRepository _repository;

  void save(NotificationDestination d) => _repository.savePendingDestination(d);
  NotificationDestination? take() => _repository.takePendingDestination();
}

/// La hoja «Activar notificaciones» sale una sola vez, con la primera
/// actividad, si el permiso aún no se pidió.
class PermissionOffer {
  const PermissionOffer(this._repository);
  final NotificationsRepository _repository;

  Future<bool> shouldOffer() async {
    if (await _repository.wasPermissionOffered()) return false;
    return switch (await _repository.getPermission()) {
      Ok(value: PushPermission.notDetermined) => true,
      _ => false,
    };
  }

  Future<void> markOffered() => _repository.markPermissionOffered();
}

/// Si la app se abrió tocando una notificación, la publica para abrirla.
class CheckInitialOpen {
  const CheckInitialOpen(this._repository);
  final NotificationsRepository _repository;

  Future<void> call() => _repository.checkInitialOpen();
}
