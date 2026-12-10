import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class ConfirmPasswordResetParams {
  const ConfirmPasswordResetParams({
    required this.email,
    required this.code,
    required this.newPassword,
  });
  final String email;
  final String code;
  final String newPassword;
}

class ConfirmPasswordReset extends UseCase<void, ConfirmPasswordResetParams> {
  const ConfirmPasswordReset(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<void>> call(ConfirmPasswordResetParams params) =>
      _repository.confirmPasswordReset(
        email: params.email.trim(),
        code: params.code.trim(),
        newPassword: params.newPassword,
      );
}
