import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Lo que se recuerda en el teléfono por persona: que la hoja «Activar
/// notificaciones» ya salió (no se insiste).
abstract interface class NotificationsLocalDataSource {
  Future<bool> permissionOffered(String userId);
  Future<void> markPermissionOffered(String userId);
}

class SecureNotificationsLocalDataSource
    implements NotificationsLocalDataSource {
  SecureNotificationsLocalDataSource({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String _key(String userId) => 'push_offered_$userId';

  @override
  Future<bool> permissionOffered(String userId) async =>
      await _storage.read(key: _key(userId)) == '1';

  @override
  Future<void> markPermissionOffered(String userId) =>
      _storage.write(key: _key(userId), value: '1');
}

/// En memoria (pruebas).
class InMemoryNotificationsLocalDataSource
    implements NotificationsLocalDataSource {
  final Set<String> offered = {};

  @override
  Future<bool> permissionOffered(String userId) async =>
      offered.contains(userId);

  @override
  Future<void> markPermissionOffered(String userId) async =>
      offered.add(userId);
}
