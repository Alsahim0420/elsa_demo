import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/referral.dart';
import '../repositories/auth_repository.dart';

class LookupReferral extends UseCase<Referral, String> {
  const LookupReferral(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<Referral>> call(String params) =>
      _repository.lookupReferral(params.trim().toUpperCase());
}
