import '../../../../core/domain/person_ref.dart';
import '../entities/club_change.dart';
import '../repositories/clubs_repository.dart';

/// Cambios de los clubes, y quién soy.
class WatchClubs {
  const WatchClubs(this._repository);
  final ClubsRepository _repository;

  Stream<ClubChange> call() => _repository.changes;

  PersonRef? get me => _repository.me;
}
