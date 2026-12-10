import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// Devuelve cuánto hay que esperar para el siguiente reenvío.
class ResendVerificationCode extends UseCase<Duration, NoParams> {
  const ResendVerificationCode(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<Duration>> call(NoParams params) =>
      _repository.resendVerificationCode();
}
