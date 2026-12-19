import 'dart:convert';

import 'package:hive/hive.dart';

import '../models/auth_session_model.dart';

/// La última sesión conocida, guardada en el teléfono para abrir la app sin
/// conexión (offline first). Los tokens van aparte (`CognitoTokenStorage`).
abstract interface class AuthLocalDataSource {
  Future<AuthSessionModel?> readSession();
  Future<void> writeSession(AuthSessionModel session);
  Future<void> clear();
}

/// En una caja cifrada de Hive (`SecureHive`).
class HiveAuthLocalDataSource implements AuthLocalDataSource {
  HiveAuthLocalDataSource(this._box);

  final Future<Box<String>> Function() _box;

  static const _key = 'session';

  @override
  Future<AuthSessionModel?> readSession() async {
    final box = await _box();
    final raw = box.get(_key);
    if (raw == null) return null;
    try {
      return AuthSessionModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await box.delete(_key); // Formato viejo o dañado: se descarta.
      return null;
    }
  }

  @override
  Future<void> writeSession(AuthSessionModel session) async =>
      (await _box()).put(_key, jsonEncode(session.toJson()));

  @override
  Future<void> clear() async => (await _box()).delete(_key);
}

/// En memoria (tests y ambiente local con el servidor simulado). Guarda el
/// JSON, como la real.
class InMemoryAuthLocalDataSource implements AuthLocalDataSource {
  String? saved;

  @override
  Future<AuthSessionModel?> readSession() async {
    final raw = saved;
    return raw == null
        ? null
        : AuthSessionModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> writeSession(AuthSessionModel session) async =>
      saved = jsonEncode(session.toJson());

  @override
  Future<void> clear() async => saved = null;
}
