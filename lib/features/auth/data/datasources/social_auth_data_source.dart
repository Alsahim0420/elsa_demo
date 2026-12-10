import '../../domain/entities/social_provider.dart';
import '../models/auth_session_model.dart';

/// Acceso con Google / Apple. La implementación real va por la Hosted UI de
/// Cognito; la simulada se usa en local y en tests.
abstract interface class SocialAuthDataSource {
  /// Proveedores disponibles en esta plataforma.
  List<SocialProvider> get availableProviders;

  /// Abre el flujo del proveedor y devuelve la sesión. Lanza
  /// `AuthException(cancelled)` si la persona lo cierra.
  Future<AuthSessionModel> signIn(SocialProvider provider);

  /// Sesión guardada de un acceso anterior, o `null` si no hay.
  Future<AuthSessionModel?> restoreSession();

  Future<void> signOut();
}
