import '../../domain/entities/social_provider.dart';
import '../models/auth_session_model.dart';
import '../models/auth_user_model.dart';
import 'social_auth_data_source.dart';

/// Proveedores simulados: entran como Laura sin abrir ningún navegador.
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
  Future<AuthSessionModel> signIn(SocialProvider provider) async {
    if (latency != Duration.zero) await Future<void>.delayed(latency);
    return AuthSessionModel(
      status: AuthStatusModel.authenticated,
      user: AuthUserModel(
        id: 'u-${provider.name}',
        email: 'laura.gomez@ejemplo.co',
        name: 'Laura Gómez',
      ),
    );
  }

  @override
  Future<AuthSessionModel?> restoreSession() async => null;

  @override
  Future<void> signOut() async {}
}
