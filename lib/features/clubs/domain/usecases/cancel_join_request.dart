import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/clubs_repository.dart';

/// Cancela mi solicitud de entrada.
class CancelJoinRequest extends UseCase<void, String> {
  const CancelJoinRequest(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<void>> call(String params) => _repository.cancelRequest(params);
}
