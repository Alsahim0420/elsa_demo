import '../../../goals/domain/entities/goal.dart';
import '../../domain/entities/integration_provider.dart';
import '../models/integration_models.dart';

/// Datos de salud del sistema (Apple Health en iOS). La real usará el
/// paquete `health` (HealthKit; Health Connect en Android cuando haya
/// diseño); por ahora es simulada.
abstract interface class HealthDataSource {
  /// Si la plataforma lo ofrece.
  bool get isAvailable;

  /// Pide el permiso de lectura; `false` si se niega.
  Future<bool> requestPermission();

  /// Entrenos desde [since] («los últimos 30 días» la primera vez).
  Future<List<SyncedActivityModel>> readWorkouts(DateTime since);

  Future<void> openSettings();
}

/// Salud simulada. Con [granted] en `false` se niega el permiso; abrir los
/// ajustes lo concede si [grantOnSettings].
class FakeHealthDataSource implements HealthDataSource {
  FakeHealthDataSource({
    this.latency = const Duration(milliseconds: 400),
    this.available = true,
    this.granted = true,
    this.grantOnSettings = true,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration latency;
  final bool available;
  bool granted;
  bool grantOnSettings;
  final DateTime Function() _now;
  var _read = false;

  @override
  bool get isAvailable => available;

  Future<void> _wait() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
  }

  @override
  Future<bool> requestPermission() async {
    await _wait();
    return granted;
  }

  @override
  Future<List<SyncedActivityModel>> readWorkouts(DateTime since) async {
    await _wait();
    if (_read) return const [];
    _read = true;
    final n = _now();
    final today = DateTime(n.year, n.month, n.day);
    return [
      SyncedActivityModel(
        id: 'salud-1',
        provider: IntegrationProvider.appleHealth,
        sport: GoalSport.cycling,
        startedAt: today.add(const Duration(hours: 6)),
        minutes: 64,
        distanceKm: 28.1,
      ),
    ];
  }

  @override
  Future<void> openSettings() async {
    if (grantOnSettings) granted = true;
  }
}
