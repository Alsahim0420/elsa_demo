import '../../domain/entities/social_provider.dart';
import '../models/social_credential_model.dart';

/// SDK de Google / Apple. La implementación real envolverá los paquetes de
/// cada proveedor; por ahora hay una simulada.
abstract interface class SocialAuthDataSource {
  /// Proveedores disponibles en esta plataforma.
  List<SocialProvider> get availableProviders;

  /// Abre el flujo del proveedor. Lanza `AuthException(cancelled)` si la
  /// persona lo cierra.
  Future<SocialCredentialModel> authenticate(SocialProvider provider);
}
