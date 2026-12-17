import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// Mi código de referido (el de `LookupReferral`): lo usa Club ELSA.
class GetMyReferralCode extends UseCase<String, NoParams> {
  const GetMyReferralCode(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<String>> call(NoParams params) => _repository.myReferralCode();
}
