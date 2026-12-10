import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class VerifyEmail extends UseCase<AuthSession, String> {
  const VerifyEmail(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AuthSession>> call(String params) =>
      _repository.verifyEmail(code: params.trim());
}
