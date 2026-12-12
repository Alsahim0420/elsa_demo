import '../../../../core/domain/cursor_page.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

class HighlightsQuery {
  const HighlightsQuery(this.clubId, {this.cursor});
  final String clubId;
  final String? cursor;
}

/// «Destacados» del club, por páginas.
class GetClubHighlights
    extends UseCase<CursorPage<ClubHighlight>, HighlightsQuery> {
  const GetClubHighlights(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<CursorPage<ClubHighlight>>> call(HighlightsQuery params) =>
      _repository.getHighlights(params.clubId, cursor: params.cursor);
}
