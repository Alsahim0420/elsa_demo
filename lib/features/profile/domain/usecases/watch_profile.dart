import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

/// El perfil cada vez que cambia, y el último cargado ([current]).
class WatchProfile {
  const WatchProfile(this._repository);
  final ProfileRepository _repository;

  Stream<Profile> call() => _repository.profileChanges;

  Profile? get current => _repository.current;
}
