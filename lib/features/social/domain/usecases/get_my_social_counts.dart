import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/athlete.dart';
import '../repositories/social_repository.dart';

/// A cuántos sigo y cuántos me siguen.
class GetMySocialCounts extends UseCase<SocialCounts, NoParams> {
  const GetMySocialCounts(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<SocialCounts>> call(NoParams _) => _repository.getMyCounts();
}
