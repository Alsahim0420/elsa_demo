import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/challenge_models.dart';

/// Lo que falta por enviar al servidor de retos, guardado en el equipo por
/// persona: no se pierde al cerrar la app sin conexión.
abstract interface class ChallengesLocalDataSource {
  Future<ChallengeOutboxModel?> read(String userId);
  Future<void> write(String userId, ChallengeOutboxModel outbox);
}

/// Con `flutter_secure_storage`, como el progreso del onboarding.
class SecureChallengesLocalDataSource implements ChallengesLocalDataSource {
  SecureChallengesLocalDataSource({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String _key(String userId) => 'challenges_outbox_$userId';

  @override
  Future<ChallengeOutboxModel?> read(String userId) async {
    final raw = await _storage.read(key: _key(userId));
    if (raw == null) return null;
    try {
      return ChallengeOutboxModel.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      await _storage.delete(key: _key(userId)); // Dañado: se descarta.
      return null;
    }
  }

  @override
  Future<void> write(String userId, ChallengeOutboxModel outbox) =>
      outbox.isEmpty
      ? _storage.delete(key: _key(userId))
      : _storage.write(key: _key(userId), value: jsonEncode(outbox.toJson()));
}

/// En memoria (tests). Guarda el JSON, como el real.
class InMemoryChallengesLocalDataSource implements ChallengesLocalDataSource {
  final Map<String, String> saved = {};

  /// El almacenamiento del equipo falla.
  bool broken = false;

  @override
  Future<ChallengeOutboxModel?> read(String userId) async {
    if (broken) throw StateError('almacenamiento');
    final raw = saved[userId];
    return raw == null
        ? null
        : ChallengeOutboxModel.fromJson(
            jsonDecode(raw) as Map<String, dynamic>,
          );
  }

  @override
  Future<void> write(String userId, ChallengeOutboxModel outbox) async {
    if (broken) throw StateError('almacenamiento');
    if (outbox.isEmpty) {
      saved.remove(userId);
    } else {
      saved[userId] = jsonEncode(outbox.toJson());
    }
  }
}
