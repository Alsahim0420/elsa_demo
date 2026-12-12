import '../../../../core/domain/cursor_page.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../repositories/clubs_repository.dart';

class ClubQuery {
  const ClubQuery({this.text = '', this.sport, this.cursor});
  final String text;

  /// `null`: todos.
  final ClubSport? sport;
  final String? cursor;
}

/// Busca clubes por nombre o ciudad, con filtro de deporte (propuesto).
class SearchClubs extends UseCase<CursorPage<Club>, ClubQuery> {
  const SearchClubs(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<CursorPage<Club>>> call(ClubQuery params) =>
      _repository.searchClubs(
        params.text.trim(),
        sport: params.sport,
        cursor: params.cursor,
      );
}
