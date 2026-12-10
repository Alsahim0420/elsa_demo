import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class SignUpParams {
  const SignUpParams({
    required this.name,
    required this.email,
    required this.password,
    this.referralCode,
  });
  final String name;
  final String email;
  final String password;
  final String? referralCode;
}

class SignUp extends UseCase<AuthSession, SignUpParams> {
  const SignUp(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AuthSession>> call(SignUpParams params) => _repository.signUp(
    name: params.name.trim(),
    email: params.email.trim(),
    password: params.password,
    referralCode: params.referralCode,
  );
}
