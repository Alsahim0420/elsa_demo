import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
