import '../../../../core/domain/person_ref.dart';
import '../entities/social_change.dart';
import '../repositories/social_repository.dart';

/// Cambios del feed, para que todas las pantallas coincidan.
class WatchSocial {
  const WatchSocial(this._repository);
  final SocialRepository _repository;

  Stream<SocialChange> call() => _repository.changes;

  /// Yo: para saber qué es mío y firmar lo que escribo.
  PersonRef? get me => _repository.me;
}
