import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../entities/profile_failure.dart';
import '../repositories/profile_repository.dart';
import '../services/zone_calculator.dart';
import '../validators/profile_validators.dart';

class SaveZonesParams {
  const SaveZonesParams({
    required this.sport,
    required this.metric,
    required this.threshold,
    this.zones,
  });

  final ProfileSport sport;
  final ZoneMetric metric;
  final int threshold;

  /// Zonas ajustadas a mano; sin ellas se calculan desde el umbral.
  final List<ZoneRange>? zones;
}

/// Guarda zonas propias: con el umbral (se recalculan) o ajustadas a mano.
/// Antes valida el umbral y que las zonas sigan en orden y contiguas.
class SaveZones extends UseCase<ZoneSet, SaveZonesParams> {
  SaveZones(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final ProfileRepository _repository;
  final DateTime Function() _now;

  static const _invalid = Err<ZoneSet>(
    ProfileFailure(ProfileFailureType.saveFailed),
  );

  @override
  Future<Result<ZoneSet>> call(SaveZonesParams p) async {
    final current = _repository.current;
    final existing = current?.zones.of(p.sport, p.metric);
    if (current == null || existing == null) {
      return const Err(ProfileFailure(ProfileFailureType.notLoaded));
    }
    if (ProfileValidators.threshold('${p.threshold}', p.metric) != null) {
      return _invalid;
    }
    final zones = p.zones ?? ZoneCalculator.calculate(p.metric, p.threshold);
    if (ProfileValidators.zones(zones) != null) return _invalid;
    final set = existing.copyWith(
      threshold: p.threshold,
      zones: zones,
      source: ZoneSource.custom,
      updatedAt: _now(),
    );
    final saved = await _repository.save(
      current.copyWith(zones: current.zones.put(set)),
    );
    return switch (saved) {
      Ok(:final value) => Ok(value.zones.of(p.sport, p.metric)!),
      Err(:final failure) => Err(failure),
    };
  }
}
