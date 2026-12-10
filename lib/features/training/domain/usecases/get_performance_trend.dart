import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/performance.dart';
import '../repositories/training_repository.dart';
import 'training_context.dart';

class TrendQuery {
  const TrendQuery({required this.range, required this.today});
  final TrendRange range;
  final DateTime today;
}

/// «Gestión del rendimiento»: los últimos 15, 30 o 90 días hasta hoy.
class GetPerformanceTrend extends UseCase<List<PerformancePoint>, TrendQuery> {
  const GetPerformanceTrend(this._repository);
  final TrainingRepository _repository;

  @override
  Future<Result<List<PerformancePoint>>> call(TrendQuery q) {
    final to = dateOnly(q.today);
    final from = DateTime(to.year, to.month, to.day - (q.range.days - 1));
    return _repository.getPerformanceSeries(from, to);
  }
}
