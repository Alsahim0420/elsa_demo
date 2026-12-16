import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/event.dart';
import '../repositories/events_repository.dart';

class GetEvent extends UseCase<Event, String> {
  const GetEvent(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<Event>> call(String params) => _repository.getEvent(params);
}
