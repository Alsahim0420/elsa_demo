import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/events_repository.dart';

/// «Rechazar» la invitación a un evento (NOT-005, desde la bandeja).
class DeclineEventInvite extends UseCase<void, String> {
  const DeclineEventInvite(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<void>> call(String eventId) =>
      _repository.declineInvite(eventId);
}
