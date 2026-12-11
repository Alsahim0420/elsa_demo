import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// «Desactivar cuenta»: la redirección lleva a «Cuenta desactivada».
class DeactivateAccount extends UseCase<AuthSession, NoParams> {
  const DeactivateAccount(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AuthSession>> call(NoParams params) =>
      _repository.deactivateAccount();
}
