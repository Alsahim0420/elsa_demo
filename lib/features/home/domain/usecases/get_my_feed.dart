import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/usecases/get_week_sessions.dart';
import '../entities/feed.dart';

/// «MI FEED» con las sesiones de la semana (de objetivos). [today] es el
/// día que se muestra.
class GetMyFeed extends UseCase<MyFeed, DateTime> {
  const GetMyFeed(this._getWeekSessions);
  final GetWeekSessions _getWeekSessions;

  @override
  Future<Result<MyFeed>> call(DateTime today) async =>
      switch (await _getWeekSessions(const NoParams())) {
        Ok(:final value) => Ok(MyFeed.fromWeek(value, today)),
        Err(:final failure) => Err(failure),
      };
}
