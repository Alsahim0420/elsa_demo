import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile_summary.dart';
import '../repositories/profile_repository.dart';

class SummaryQuery {
  const SummaryQuery({
    this.period = StatsPeriod.days30,
    this.sport = StatsSport.all,
  });
  final StatsPeriod period;
  final StatsSport sport;
}

/// Racha, contadores, estadísticas del periodo y deporte, actividad
/// reciente y clubes (Mi Perfil).
class GetProfileSummary extends UseCase<ProfileSummary, SummaryQuery> {
  const GetProfileSummary(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<ProfileSummary>> call(SummaryQuery q) =>
      _repository.getSummary(q.period, q.sport);
}
