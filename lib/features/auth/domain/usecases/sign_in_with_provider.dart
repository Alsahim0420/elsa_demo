import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/auth_session.dart';
import '../entities/social_provider.dart';
import '../repositories/auth_repository.dart';

class SignInWithProvider extends UseCase<AuthSession, SocialProvider> {
  const SignInWithProvider(this._repository);
  final AuthRepository _repository;

  @override
  Future<Result<AuthSession>> call(SocialProvider params) =>
      _repository.signInWithProvider(params);
}
