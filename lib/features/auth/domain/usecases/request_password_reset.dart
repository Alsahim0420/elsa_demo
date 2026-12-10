import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class RequestPasswordReset extends UseCase<void, String> {
  const RequestPasswordReset(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<void>> call(String params) =>
      _repository.requestPasswordReset(email: params.trim());
}
