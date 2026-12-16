import 'dart:async';

import '../../domain/entities/push_permission.dart';

/// Push del sistema (en producción, Firebase Cloud Messaging). Los mensajes
/// llegan como el JSON de una notificación (`NotificationModel`).
abstract interface class PushNotificationsDataSource {
  Future<PushPermission> permission();

  /// Muestra el permiso del sistema (solo la primera vez; después devuelve
  /// lo que la persona eligió).
  Future<PushPermission> requestPermission();

  /// Token del teléfono para el servidor (`null` sin permiso).
  Future<String?> deviceToken();

  /// Llegó con la app abierta.
  Stream<Map<String, dynamic>> get received;

  /// Se tocó en la bandeja del teléfono (con la app abierta o en segundo
  /// plano).
  Stream<Map<String, dynamic>> get tapped;

  /// La app se abrió tocando una notificación (estaba cerrada).
  Future<Map<String, dynamic>?> initialTap();
}

/// Simulado: concede el permiso salvo con [grant] en `false`. Para probar,
/// [simulateArrival] y [simulateTap] hacen lo que haría el sistema.
class FakePushNotificationsDataSource implements PushNotificationsDataSource {
  FakePushNotificationsDataSource({
    this.status = PushPermission.notDetermined,
    this.grant = true,
    this.launchPayload,
  });

  PushPermission status;

  /// Lo que elige la persona en el permiso del sistema.
  bool grant;

  /// Con qué notificación se abre la app (cerrada).
  Map<String, dynamic>? launchPayload;

  int requests = 0;
  final _received = StreamController<Map<String, dynamic>>.broadcast();
  final _tapped = StreamController<Map<String, dynamic>>.broadcast();

  void simulateArrival(Map<String, dynamic> payload) => _received.add(payload);
  void simulateTap(Map<String, dynamic> payload) => _tapped.add(payload);

  @override
  Future<PushPermission> permission() async => status;

  @override
  Future<PushPermission> requestPermission() async {
    requests++;
    if (status == PushPermission.notDetermined) {
      status = grant ? PushPermission.granted : PushPermission.denied;
    }
    return status;
  }

  @override
  Future<String?> deviceToken() async =>
      status == PushPermission.granted ? 'token-simulado' : null;

  @override
  Stream<Map<String, dynamic>> get received => _received.stream;

  @override
  Stream<Map<String, dynamic>> get tapped => _tapped.stream;

  @override
  Future<Map<String, dynamic>?> initialTap() async {
    final p = launchPayload;
    launchPayload = null;
    return p;
  }
}
