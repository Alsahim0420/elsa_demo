import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/session.dart';
import '../repositories/goals_repository.dart';

class SendSessionParams {
  const SendSessionParams(this.sessionId, this.mode);
  final String sessionId;
  final SessionMode mode;
}

/// «Enviar al dispositivo» en el modo elegido.
class SendSessionToDevice extends UseCase<void, SendSessionParams> {
  const SendSessionToDevice(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<void>> call(SendSessionParams params) =>
      _repository.sendSessionToDevice(params.sessionId, params.mode);
}
