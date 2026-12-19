import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';

import '../../models/cognito_tokens_model.dart';

/// Dónde se guardan los tokens de Cognito entre sesiones.
abstract interface class CognitoTokenStorage {
  Future<CognitoTokensModel?> read();
  Future<void> write(CognitoTokensModel tokens);
  Future<void> clear();
}

/// Keychain (iOS) / almacenamiento cifrado (Android).
class SecureCognitoTokenStorage implements CognitoTokenStorage {
  SecureCognitoTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _key = 'cognito_tokens';

  @override
  Future<CognitoTokensModel?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return CognitoTokensModel.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      await clear(); // Formato viejo o dañado: se descarta.
      return null;
    }
  }

  @override
  Future<void> write(CognitoTokensModel tokens) =>
      _storage.write(key: _key, value: jsonEncode(tokens.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// En la caja cifrada de auth en Hive (`SecureHive`), junto a la sesión.
///
/// La primera vez trae los tokens que hubiera en [legacy] (versiones
/// anteriores los guardaban en `SecureCognitoTokenStorage`) y los borra de
/// allí.
class HiveCognitoTokenStorage implements CognitoTokenStorage {
  HiveCognitoTokenStorage(this._box, {this._legacy});

  final Future<Box<String>> Function() _box;
  CognitoTokenStorage? _legacy;

  static const _key = 'tokens';

  @override
  Future<CognitoTokensModel?> read() async {
    final box = await _box();
    final raw = box.get(_key);
    if (raw == null) return _migrate();
    try {
      return CognitoTokensModel.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      await box.delete(_key); // Dañado: se descarta.
      return null;
    }
  }

  Future<CognitoTokensModel?> _migrate() async {
    final legacy = _legacy;
    if (legacy == null) return null;
    _legacy = null;
    try {
      final tokens = await legacy.read();
      if (tokens == null) return null;
      await write(tokens);
      await legacy.clear();
      return tokens;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(CognitoTokensModel tokens) async =>
      (await _box()).put(_key, jsonEncode(tokens.toJson()));

  @override
  Future<void> clear() async {
    _legacy = null;
    await (await _box()).delete(_key);
  }
}

/// En memoria (tests).
class InMemoryCognitoTokenStorage implements CognitoTokenStorage {
  CognitoTokensModel? tokens;

  @override
  Future<CognitoTokensModel?> read() async => tokens;

  @override
  Future<void> write(CognitoTokensModel tokens) async => this.tokens = tokens;

  @override
  Future<void> clear() async => tokens = null;
}
