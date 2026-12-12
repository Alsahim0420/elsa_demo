import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

class AttendanceParams {
  const AttendanceParams(this.event, this.value);
  final ClubEvent event;
  final ClubAttendance value;
}

/// «Voy» o «No voy» a un evento.
class SetAttendance extends UseCase<void, AttendanceParams> {
  const SetAttendance(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<void>> call(AttendanceParams params) =>
      _repository.setAttendance(params.event, params.value);
}
