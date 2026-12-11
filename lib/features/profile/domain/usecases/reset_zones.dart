import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../entities/profile_failure.dart';
import '../repositories/profile_repository.dart';
import '../services/zone_calculator.dart';

class ZoneKey {
  const ZoneKey(this.sport, this.metric);
  final ProfileSport sport;
  final ZoneMetric metric;
}

/// «Restablecer»: vuelve a las zonas estimadas por ELSA.
class ResetZones extends UseCase<ZoneSet, ZoneKey> {
  ResetZones(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final ProfileRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<ZoneSet>> call(ZoneKey key) async {
    final current = _repository.current;
    final existing = current?.zones.of(key.sport, key.metric);
    if (current == null || existing == null) {
      return const Err(ProfileFailure(ProfileFailureType.notLoaded));
    }
    final set = existing.copyWith(
      threshold: existing.estimatedThreshold,
      zones: ZoneCalculator.calculate(key.metric, existing.estimatedThreshold),
      source: ZoneSource.estimated,
      updatedAt: _now(),
    );
    final saved = await _repository.save(
      current.copyWith(zones: current.zones.put(set)),
    );
    return switch (saved) {
      Ok(:final value) => Ok(value.zones.of(key.sport, key.metric)!),
      Err(:final failure) => Err(failure),
    };
  }
}
