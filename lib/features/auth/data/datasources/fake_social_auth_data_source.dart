import '../../domain/entities/social_provider.dart';
import '../models/social_credential_model.dart';
import 'social_auth_data_source.dart';

/// Proveedores simulados: devuelven un token falso sin abrir ningún SDK.
class FakeSocialAuthDataSource implements SocialAuthDataSource {
  const FakeSocialAuthDataSource({
    this.availableProviders = SocialProvider.values,
    this.latency = const Duration(milliseconds: 600),
  });

  /// Sin Apple se ve el estado «Parcial» del diseño (solo Google).
  @override
  final List<SocialProvider> availableProviders;
  final Duration latency;

  @override
  Future<SocialCredentialModel> authenticate(SocialProvider provider) async {
    if (latency != Duration.zero) await Future<void>.delayed(latency);
    return SocialCredentialModel(
      provider: provider,
      idToken: 'fake-${provider.name}-token',
    );
  }
}
