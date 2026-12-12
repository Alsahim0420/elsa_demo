import '../../../../core/domain/cursor_page.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_member.dart';
import '../repositories/clubs_repository.dart';

class MembersQuery {
  const MembersQuery(this.clubId, {this.text = '', this.cursor});
  final String clubId;
  final String text;
  final String? cursor;
}

/// Miembros del club, con búsqueda y por páginas.
class GetClubMembers extends UseCase<CursorPage<ClubMember>, MembersQuery> {
  const GetClubMembers(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<CursorPage<ClubMember>>> call(MembersQuery params) =>
      _repository.getMembers(
        params.clubId,
        text: params.text.trim(),
        cursor: params.cursor,
      );
}
