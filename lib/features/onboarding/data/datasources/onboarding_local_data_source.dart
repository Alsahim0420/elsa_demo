import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/onboarding_progress_model.dart';

/// Progreso guardado en el equipo, por persona: permite retomar el
/// onboarding y el asistente tras cerrar la app.
abstract interface class OnboardingLocalDataSource {
  Future<OnboardingProgressModel?> read(String userId);
  Future<void> write(String userId, OnboardingProgressModel progress);
}

/// Con `flutter_secure_storage` (ya instalado para los tokens): Keychain en
/// iOS y almacenamiento cifrado en Android. Si se agrega
/// `shared_preferences`, basta otra implementación de esta interfaz.
class SecureOnboardingLocalDataSource implements OnboardingLocalDataSource {
  SecureOnboardingLocalDataSource({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String _key(String userId) => 'onboarding_progress_$userId';

  @override
  Future<OnboardingProgressModel?> read(String userId) async {
    final raw = await _storage.read(key: _key(userId));
    if (raw == null) return null;
    try {
      return OnboardingProgressModel.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      await _storage.delete(key: _key(userId)); // Dañado: se descarta.
      return null;
    }
  }

  @override
  Future<void> write(String userId, OnboardingProgressModel progress) =>
      _storage.write(key: _key(userId), value: jsonEncode(progress.toJson()));
}

/// En memoria (tests). Guarda el JSON, como el real, para probar que el
/// progreso sobrevive a «cerrar la app».
class InMemoryOnboardingLocalDataSource implements OnboardingLocalDataSource {
  final Map<String, String> saved = {};

  @override
  Future<OnboardingProgressModel?> read(String userId) async {
    final raw = saved[userId];
    if (raw == null) return null;
    return OnboardingProgressModel.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> write(String userId, OnboardingProgressModel progress) async =>
      saved[userId] = jsonEncode(progress.toJson());
}
