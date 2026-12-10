import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmailParams {
  const SignInWithEmailParams({required this.email, required this.password});
  final String email;
  final String password;
}

class SignInWithEmail extends UseCase<AuthSession, SignInWithEmailParams> {
  const SignInWithEmail(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AuthSession>> call(SignInWithEmailParams params) => _repository
      .signInWithEmail(email: params.email.trim(), password: params.password);
}
