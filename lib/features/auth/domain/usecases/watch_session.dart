import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// Flujo de cambios de sesión (para la redirección).
class WatchSession {
  const WatchSession(this._repository);
  final AuthRepository _repository;

  Stream<AuthSession> call() => _repository.sessionChanges;

  /// Último valor publicado (para quien se suscribe tarde).
  AuthSession get current => _repository.currentSession;
}
