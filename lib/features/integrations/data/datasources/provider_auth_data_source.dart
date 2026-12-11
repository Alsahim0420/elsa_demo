import '../../domain/entities/integration_provider.dart';
import 'integration_exception.dart';

/// Autorización OAuth en el navegador del sistema (Garmin, Strava, Polar,
/// Wahoo, Hammerhead). La real usará `flutter_web_auth_2` (ya está en el
/// proyecto) con la vuelta a la app; por ahora es simulada.
abstract interface class ProviderAuthDataSource {
  /// Devuelve el código de autorización. Lanza `cancelled` si la persona
  /// cierra el navegador.
  Future<String> authorize(IntegrationProvider provider);
}

/// Autorización simulada: concede al instante salvo los proveedores de
/// [cancelFor].
class FakeProviderAuthDataSource implements ProviderAuthDataSource {
  FakeProviderAuthDataSource({
    this.latency = const Duration(milliseconds: 400),
    Set<IntegrationProvider>? cancelFor,
  }) : cancelFor = cancelFor ?? {};

  final Duration latency;
  final Set<IntegrationProvider> cancelFor;

  @override
  Future<String> authorize(IntegrationProvider provider) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (cancelFor.contains(provider)) {
      throw const IntegrationException(IntegrationException.cancelled);
    }
    return 'code-${provider.name}';
  }
}
