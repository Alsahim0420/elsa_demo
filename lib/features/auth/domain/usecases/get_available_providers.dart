import '../entities/social_provider.dart';
import '../repositories/auth_repository.dart';

/// Síncrono: los proveedores dependen de la plataforma, no de la red.
class GetAvailableProviders {
  const GetAvailableProviders(this._repository);
  final AuthRepository _repository;

  List<SocialProvider> call() => _repository.availableProviders;
}
