import 'dart:async';

/// Recordatorios del teléfono (en producción,
/// `flutter_local_notifications`). Cada uno lleva el JSON de la
/// notificación que abre.
abstract interface class LocalRemindersDataSource {
  Future<void> schedule(String id, DateTime at, Map<String, dynamic> payload);
  Future<void> cancel(String id);
  Future<void> cancelAll();

  /// Los programados: id → hora.
  Future<Map<String, DateTime>> pending();

  /// Se tocó un recordatorio.
  Stream<Map<String, dynamic>> get tapped;
}

/// Simulado en memoria. [simulateTap] hace lo que haría el sistema.
class FakeLocalRemindersDataSource implements LocalRemindersDataSource {
  final Map<String, DateTime> scheduled = {};
  final Map<String, Map<String, dynamic>> payloads = {};
  final _tapped = StreamController<Map<String, dynamic>>.broadcast();

  void simulateTap(String id) {
    final p = payloads[id];
    if (p != null) _tapped.add(p);
  }

  @override
  Future<void> schedule(
    String id,
    DateTime at,
    Map<String, dynamic> payload,
  ) async {
    scheduled[id] = at;
    payloads[id] = payload;
  }

  @override
  Future<void> cancel(String id) async {
    scheduled.remove(id);
    payloads.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
    payloads.clear();
  }

  @override
  Future<Map<String, DateTime>> pending() async => {...scheduled};

  @override
  Stream<Map<String, dynamic>> get tapped => _tapped.stream;
}
