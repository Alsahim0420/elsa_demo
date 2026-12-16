import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/event_models.dart';

/// Lo que debe verse sin señal, guardado en el teléfono por persona: mis
/// entradas (EVT-024) y las listas de la puerta (EVT-026).
abstract interface class EventsLocalDataSource {
  Future<EventsCacheModel?> read(String userId);
  Future<void> write(String userId, EventsCacheModel cache);
}

/// Con `flutter_secure_storage`, como lo pendiente de retos.
class SecureEventsLocalDataSource implements EventsLocalDataSource {
  SecureEventsLocalDataSource({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String _key(String userId) => 'events_cache_$userId';

  @override
  Future<EventsCacheModel?> read(String userId) async {
    final raw = await _storage.read(key: _key(userId));
    if (raw == null) return null;
    try {
      return EventsCacheModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await _storage.delete(key: _key(userId)); // Dañado: se descarta.
      return null;
    }
  }

  @override
  Future<void> write(String userId, EventsCacheModel cache) =>
      _storage.write(key: _key(userId), value: jsonEncode(cache.toJson()));
}

/// En memoria (tests). Guarda el JSON, como el real.
class InMemoryEventsLocalDataSource implements EventsLocalDataSource {
  final Map<String, String> saved = {};

  @override
  Future<EventsCacheModel?> read(String userId) async {
    final raw = saved[userId];
    return raw == null
        ? null
        : EventsCacheModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> write(String userId, EventsCacheModel cache) async {
    saved[userId] = jsonEncode(cache.toJson());
  }
}
