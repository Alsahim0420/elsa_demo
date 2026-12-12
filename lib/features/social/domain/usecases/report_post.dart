import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/report_reason.dart';
import '../repositories/social_repository.dart';

class ReportParams {
  const ReportParams(this.postId, this.reason);
  final String postId;
  final ReportReason reason;
}

/// Reporta una publicación.
class ReportPost extends UseCase<void, ReportParams> {
  const ReportPost(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<void>> call(ReportParams p) =>
      _repository.reportPost(p.postId, p.reason);
}
