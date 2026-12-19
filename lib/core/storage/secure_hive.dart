import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Almacenamiento local para trabajar sin conexión (offline first).
///
/// Cada caja de Hive se abre cifrada con AES-256; la llave vive en el
/// Keychain (iOS) o el almacenamiento cifrado (Android), nunca en disco.
/// Las cajas guardan texto (el JSON de los modelos), así no hacen falta
/// adaptadores ni generadores de Hive.
class SecureHive {
  SecureHive({FlutterSecureStorage? keyStorage})
    : _keys = keyStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _keys;
  final Map<String, Future<Box<String>>> _boxes = {};
  Future<List<int>>? _key;

  static const _keyName = 'hive_cipher_key';

  /// Prepara Hive en la carpeta de la app. Se llama una vez en `main`.
  static Future<void> init() => Hive.initFlutter();

  /// La caja [name], abierta una sola vez.
  Future<Box<String>> box(String name) async {
    try {
      return await (_boxes[name] ??= _open(name));
    } catch (_) {
      _boxes.remove(name); // El próximo intento vuelve a probar.
      rethrow;
    }
  }

  Future<Box<String>> _open(String name) async {
    final cipher = HiveAesCipher(await (_key ??= _readKey()));
    try {
      return await Hive.openBox<String>(name, encryptionCipher: cipher);
    } catch (_) {
      // Dañada o cifrada con otra llave: es una caché, se empieza de cero.
      await Hive.deleteBoxFromDisk(name);
      return Hive.openBox<String>(name, encryptionCipher: cipher);
    }
  }

  Future<List<int>> _readKey() async {
    final saved = await _keys.read(key: _keyName);
    if (saved != null) {
      try {
        final key = base64Url.decode(saved);
        if (key.length == 32) return key;
      } on FormatException {
        // Llave dañada: se crea otra.
      }
    }
    final key = Hive.generateSecureKey();
    await _keys.write(key: _keyName, value: base64UrlEncode(key));
    return key;
  }
}
